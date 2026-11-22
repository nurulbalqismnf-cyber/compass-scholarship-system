# FastAPI builds the web API; HTTPException is used to handle errors in the API.
from fastapi import FastAPI, HTTPException

# CORSMiddleware allows your frontend app to safely talk to the backend
from fastapi.middleware.cors import CORSMiddleware

# create_engine and text are used to connect to the database and execute SQL queries.
from sqlalchemy import create_engine, text

# TfidfVectorizer converts text into numbers the AI can understand
from sklearn.feature_extraction.text import TfidfVectorizer

# cosine_similarity measures how close two sets of numbers are
from sklearn.metrics.pairwise import cosine_similarity

# __________DATABASE & APP SETUP___________
DATABASE_URL = "mysql+pymysql://root:@localhost:3306/compass_db"
# Create a database engine to connect to the MySQL database
engine = create_engine(DATABASE_URL)
# Create a FastAPI app instance
app = FastAPI(title="Compass AI Matchmaking API")
# enable CORS so frontend isn't blocked by the browser when it tries to talk to the backend
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, specify the exact origins
    allow_credentials=True,  # allow cookies to be sent with requests
    allow_methods=["*"],  # allow all HTTP methods (GET, POST, PUT, DELETE)
    allow_headers=["*"],  # allow all headers
)

# __________TEST ROUTES___________
@app.get("/")
def test_db_connection():
    try:
        with engine.connect() as connection:  # open temporary connection to MySQL
            # run a simple query to test the connection
            connection.execute(text("SELECT 1"))
            return {"status": "Success", "message": "Connected to Compass DB!"}
    except Exception as e:
        # if MySQL connection fails, return an error message
        return {"status": "Failed", "message": str(e)}

# __________AI MATCHING ENDPOINT___________
@app.post("/matchmaking/{student_id}")
def run_ai_matchmaking(student_id: int):
    try:
        with engine.connect() as connection:
            # STEP 1: Fetch the student's data from the database
            student_row = connection.execute(
                text("SELECT student_name, academic_record, financial_information FROM STUDENT WHERE student_ID = :sid"),
                {"sid": student_id}
            ).fetchone()  # fetchone() retrieves a single row from the result set

            # if no student is found, return an error
            if student_row is None:
                raise HTTPException(status_code=404, detail="Student not found")

            # Combine academic_record and financial_information into a single string for AI processing
            # 'or ""' prevents crashes if a database field is NULL
            student_text = f"{student_row[1] or ''} {student_row[2] or ''}"

            # STEP 2: Fetch all available scholarship data from the database
            scholarship_rows = connection.execute(
                text("SELECT scholarship_ID, eligibility_criteria, scholarship_requirements FROM SCHOLARSHIP")
            ).fetchall()  # fetchall() retrieves all rows from the result set

            # if no scholarships are found, return an error
            if not scholarship_rows:
                raise HTTPException(status_code=404, detail="No scholarships found")

            # STEP 3: Build the text list for AI model
            # index 0: student, index 1 to N: scholarships
            corpus = [student_text]
            scholarship_ids = []  # to keep track of scholarship IDs for later reference
            for sch in scholarship_rows:
                scholarship_ids.append(sch[0])  # store scholarship ID
                # Combine eligibility_criteria and scholarship_requirements into a single string
                corpus.append(f"{sch[1] or ''} {sch[2] or ''}")

            # STEP 4: Convert text data into numerical vectors using TF-IDF & compute cosine similarity
            vectorizer = TfidfVectorizer(stop_words='english')  # ignore common English words
            tfidf_matrix = vectorizer.fit_transform(corpus)  # convert text to TF-IDF vectors

            # compare the student's vector (first row) with all scholarship vectors (subsequent rows)
            similarity_scores = cosine_similarity(tfidf_matrix[0:1], tfidf_matrix[1:]).flatten()  # flatten to 1D array

            # STEP 5: Pair scholarship IDs with their similarity scores and sort them in descending order
            ranked_results = sorted(
                zip(scholarship_ids, similarity_scores),  # pair id, score together
                key=lambda x: x[1],  # sort by score
                reverse=True  # highest score first
            )

            # STEP 6: Delete old matchmaking results for this student to avoid duplicates
            connection.execute(
                text("DELETE FROM MATCHMAKING WHERE student_ID = :sid"),
                {"sid": student_id}
            )

            # STEP 7: Save the new matchmaking results into the database & build JSON response
            response_data = []
            # enumerate() gives us both the rank and the value of each item in ranked_results
            for rank, (scholarship_id, score) in enumerate(ranked_results, start=1):
                # convert numpy float to native Python float for JSON serialization
                clean_score = round(float(score), 4)  # round to 4 decimal places
                # insert the matchmaking result into the database
                connection.execute(
                    text("""
                        INSERT INTO MATCHMAKING (student_ID, scholarship_ID, TF_IDF_score, ranked_position)
                        VALUES (:sid, :sch_id, :score, :rank)
                    """),
                    {
                        "sid": student_id,
                        "sch_id": scholarship_id,
                        "score": clean_score,
                        "rank": rank
                    }
                )

                # add the result to the response data (indented inside the loop)
                response_data.append({
                    "ranked_position": rank,
                    "scholarship_ID": scholarship_id,
                    "TF_IDF_score": clean_score,
                    "match_percentage": f"{round(clean_score * 100, 1)}%"
                })

            # permanently save (commit) the DELETE and INSERT changes to MySQL
            connection.commit()

            # return the final matchmaking results as JSON
            return {
                "student_ID": student_id,
                "student_name": student_row[0],
                "matches": response_data
            }

    except HTTPException:
        # re-raise 404 errors without turning them into 500 errors
        raise
    except Exception as e:
        # catch any other unexpected errors and return a 500 error with the message
        raise HTTPException(status_code=500, detail=str(e))
