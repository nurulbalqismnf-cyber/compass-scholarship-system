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

# load environment variables from .env file
from dotenv import load_dotenv 

from pydantic import BaseModel  # used for data validation and serialization

from typing import Optional

import os  # used to access environment variables

# SCHOLARSHIP MANAGEMENT MODEL

class Scholarship(BaseModel):
    sponsor_ID: int
    fund_amount: float
    eligibility_criteria: str
    scholarship_requirements: str
    min_cgpa: Optional[float] = None
    max_household_income: Optional[float] = None
    weight_academic: float = 0.25
    weight_skills: float = 0.25
    weight_extracurricular: float = 0.25
    weight_experience: float = 0.25

    def scholarship_params(s: Scholarship) -> dict:
        total = (s.weight_academic + s.weight_skills + s.weight_extracurricular + s.weight_experience)
        if abs(total - 1.0) > 0.01:
            raise HTTPException(status_code = 400,
                                detail = "Weights must add up to 1.0 (100%)")

        return {
            "sponsor_ID" : s.sponsor_ID,
            "fund_amount" : s.fund_amount,
            "eligibility" : s.eligibility_criteria,
            "requirements" : s.scholarship_requirements,
            "min_cgpa" : s.min_cgpa,
            "max_income" : s.max_household_income,
            "w_acad" : s.weight_academic,
            "w_skills" : s.weight.skills,
            "w_extra" : s.weight_extracurricular,
            "w_exp" : s.weight_experience,
        }

# __________DATABASE & APP SETUP___________

# load environment variables from .env file
load_dotenv(dotenv_path=os.path.join(os.path.dirname(__file__), ".env"), override=True)
DATABASE_URL = os.getenv("DATABASE_URL")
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

# __________SCHOLARSHIP MANAGEMENT___________

# GET: Retrieve all scholarships
@app.get("/scholarships")
def get_scholarships():
    try:
        #open connection to mysql database
        with engine.connect() as connection:

            # execute sql query to retrieve all scholarship records
            result = connection.execute(text("SELECT * FROM SCHOLARSHIP"))

            # convert retrieved records into list of dictionaries
            # each dictionary represents one scholarship

            scholarships = result.mappings().all()  # use mappings() to get dict-like rows

            # return the list of scholarships as JSON
            return {
                "status": "Success",
                "scholarships": scholarships
            }

    except Exception as e:
        # if any error occurs, return a 500 error with the message
        raise HTTPException(status_code=500, detail=str(e))

# GET: Retrieve a specific scholarship by ID
@app.get("/scholarships/{scholarship_id}")
def get_scholarship(scholarship_id: int):
    try:

        # open a connection to the mysql database
        with engine.connect() as connection:

            # execute an sql query to retrieve the scholarship record by ID
            result = connection.execute(
                text("SELECT * FROM SCHOLARSHIP WHERE scholarship_ID = :id"),
                {"id": scholarship_id}
)

            # fetch the first matching scholarship from record
            scholarship = result.mappings().first() 

            #retrieve the first matching scholarship record
            if scholarship is None:
                raise HTTPException(status_code=404, detail="Scholarship not found.")

            # return the scholarship data 
            return {
                "status": "Success",
                "scholarship": dict(scholarship)
            }

    except HTTPException:
        # re-raise 404 errors without turning them into 500 errors
        raise

    except Exception as e:
        # if any other error occurs, return a 500 error with the message
        raise HTTPException(status_code=500, detail=str(e))

# POST: Add a new scholarship to the database

@app.post("/scholarships")
def create_scholarship(scholarship: Scholarship):
    try:
        with engine.connect() as connection:

            # execute an sql insert query to add a new scholarship
            result = connection.execute(
                text("""
                    INSERT INTO SCHOLARSHIP
                    (sponsor_ID, fund_amount, eligibility_criteria, scholarship_requirements)
                    VALUES
                    (:sponsor_ID, :fund_amount, :eligibility, :scholarship_requirements)
                """),
                {
                    "sponsor_ID": scholarship.sponsor_ID,
                    "fund_amount": scholarship.fund_amount,
                    "eligibility": scholarship.eligibility_criteria,
                    "scholarship_requirements": scholarship.scholarship_requirements
                }
            )

            connection.commit()

            # retrieve the automatically generated scholarship id
            new_scholarship_id = result.lastrowid

            return {
                "status": "Success",
                "message": "Scholarship created successfully.",
                "scholarship_ID": new_scholarship_id
            }

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# PUT: Update an existing scholarship in the database

@app.put("/scholarships/{scholarship_id}")
def update_scholarship(scholarship_id: int, scholarship: Scholarship):
    try:
       
        with engine.connect() as connection:

            # check whether the scholarship exists
            result = connection.execute( 
                     text("SELECT * FROM SCHOLARSHIP WHERE scholarship_ID = :id"), {"id": scholarship_id})

            # check if any rows were affected 
            if result.fetchone() is None:
                raise HTTPException(status_code=404, detail="Scholarship not found.")

            # update the scholarship information
            connection.execute(
                text("""
                    UPDATE SCHOLARSHIP
                    SET sponsor_ID = :sponsor_ID,
                        fund_amount = :fund_amount,
                        eligibility_criteria = :eligibility,
                        scholarship_requirements = :scholarship_requirements
                    WHERE scholarship_ID = :id
                """),
                {
                    "id": scholarship_id,
                    "sponsor_ID": scholarship.sponsor_ID,
                    "fund_amount": scholarship.fund_amount,
                    "eligibility": scholarship.eligibility_criteria,
                    "scholarship_requirements": scholarship.scholarship_requirements,
                }
            )

            connection.commit()

            return {
                "status": "Success",
                "message": "Scholarship updated successfully!"
            }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# DELETE: Remove an existing scholarship from the database
@app.delete("/scholarships/{scholarship_id}")
def delete_scholarship(scholarship_id: int):
    try:
        with engine.connect() as connection:

            # check whether the scholarship exists
            result = connection.execute(
                text("SELECT * FROM SCHOLARSHIP WHERE scholarship_ID = :id"),
                {"id": scholarship_id}
            )

            if result.fetchone() is None:
                raise HTTPException(status_code=404, detail="Scholarship not found.")

            # delete the scholarship
            connection.execute(
                text("DELETE FROM SCHOLARSHIP WHERE scholarship_ID = :id"),
                {"id": scholarship_id}
            )

            connection.commit()

            return {
                "status": "Success",
                "message": "Scholarship deleted successfully!"
            }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))