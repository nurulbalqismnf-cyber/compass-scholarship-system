from __future__ import annotations

import hashlib
import secrets
import hmac

from matching import recommend_for_student
from typing import Optional
from datetime import date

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

from pydantic import BaseModel, Field  # used for data validation and serialization

from typing import Optional

import os  # used to access environment variables

# SCHOLARSHIP MANAGEMENT MODEL

class Scholarship(BaseModel):
    sponsor_ID: int
    title: str
    fund_amount: float
    eligibility_criteria: str
    scholarship_requirements: str
    deadline: Optional[date] = None
    min_cgpa: Optional[float] = None
    max_household_income: Optional[float] = None
    weight_academic: float = 0.25
    weight_skills: float = 0.25
    weight_extracurricular: float = 0.25
    weight_experience: float = 0.25


def scholarship_params(s: Scholarship) -> dict:
    total = (s.weight_academic + s.weight_skills
            + s.weight_extracurricular + s.weight_experience)
    if abs(total - 1.0) > 0.01:
        raise HTTPException(status_code=400, detail="Weights must add up to 1.0 (100%)")
    return {
        "sponsor_ID": s.sponsor_ID, "title": s.title, "fund_amount": s.fund_amount,
        "eligibility": s.eligibility_criteria, "requirements": s.scholarship_requirements,
        "deadline": s.deadline, "min_cgpa": s.min_cgpa, "max_income": s.max_household_income,
        "w_acad": s.weight_academic, "w_skills": s.weight_skills,
        "w_extra": s.weight_extracurricular, "w_exp": s.weight_experience,
    }

# STUDENT REGISTRATION MODEL

class StudentRegistration(BaseModel):
    student_name: str = Field(min_length=1, max_length=255)
    student_number: str = Field(min_length=1, max_length=50)
    university: str = Field(min_length=1, max_length=255)
    email: str = Field(min_length=1, max_length=255)
    password: str = Field(min_length=8)

# STUDENT LOGIN MODEL

class StudentLogin(BaseModel):
    email: str = Field(min_length=1, max_length=255)
    password: str = Field(min_length=1)

# STUDENT PROFILE MODEL

class StudentProfile(BaseModel):
    student_name: Optional[str] = None
    academic_record: Optional[str] = None
    financial_information: Optional[str] = None
    cgpa: Optional[float] = Field(default=None, ge=0, le=4)
    household_income: Optional[float] = Field(default=None, ge=0)
    skills: Optional[str] = None
    extracurricular: Optional[str] = None
    experience: Optional[str] = None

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

# __________STUDENT REGISTRATION___________

@app.post("/register/student")
def register_student(student: StudentRegistration):

    try:
        # Remove unnecessary spaces
        name = student.student_name.strip()
        student_number = student.student_number.strip()
        university = student.university.strip()
        email = student.email.strip().lower()

        # Validate empty fields
        if not name or not student_number or not university or not email:
            raise HTTPException(
                status_code=400,
                detail="All registration fields are required."
            )

        # Hash the password
        hashed_password = hash_password(student.password)

        with engine.begin() as connection:

            # Check duplicate email
            existing_email = connection.execute(
                text("""
                    SELECT student_ID
                    FROM STUDENT
                    WHERE email = :email
                """),
                {"email": email}
            ).first()

            if existing_email:
                raise HTTPException(
                    status_code=409,
                    detail="Email address is already registered."
                )

            # Check duplicate student number
            existing_number = connection.execute(
                text("""
                    SELECT student_ID
                    FROM STUDENT
                    WHERE student_number = :student_number
                """),
                {"student_number": student_number}
            ).first()

            if existing_number:
                raise HTTPException(
                    status_code=409,
                    detail="Student number is already registered."
                )

            # Insert student into database
            result = connection.execute(
                text("""
                    INSERT INTO STUDENT
                    (
                        student_name,
                        student_number,
                        university,
                        email,
                        password_hash
                    )
                    VALUES
                    (
                        :name,
                        :student_number,
                        :university,
                        :email,
                        :password_hash
                    )
                """),
                {
                    "name": name,
                    "student_number": student_number,
                    "university": university,
                    "email": email,
                    "password_hash": hashed_password
                }
            )

            new_student_id = result.lastrowid

        return {
            "status": "Success",
            "message": "Student registered successfully.",
            "student_ID": new_student_id,
            "student_name": name
        }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=str(e)
        )

def _f(x):
    return float(x) if x is not None else None

# HASH PASSWORD SECURELY

def hash_password(password: str) -> str:
    salt = secrets.token_bytes(16)

    password_hash = hashlib.scrypt(
        password.encode("utf-8"),
        salt=salt,
        n=16384,
        r=8,
        p=1
    )

    return f"{salt.hex()}:{password_hash.hex()}"

# VERIFY PASSWORD

def verify_password(password: str, stored_hash: str) -> bool:
    try:
        salt_hex, original_hash = stored_hash.split(":")
        salt = bytes.fromhex(salt_hex)

        new_hash = hashlib.scrypt(
            password.encode("utf-8"),
            salt=salt,
            n=16384,
            r=8,
            p=1
        )

        return hmac.compare_digest(
            new_hash.hex(),
            original_hash
        )

    except (ValueError, TypeError):
        return False

# __________STUDENT LOGIN___________

@app.post("/login/student")
def login_student(student: StudentLogin):

    email = student.email.strip().lower()

    try:
        with engine.connect() as connection:

            result = connection.execute(
                text("""
                    SELECT student_ID, student_name, password_hash
                    FROM STUDENT
                    WHERE email = :email
                """),
                {"email": email}
            ).mappings().first()

            if result is None:
                raise HTTPException(
                    status_code=401,
                    detail="Invalid email or password."
                )

            if not verify_password(
                student.password,
                result["password_hash"]
            ):
                raise HTTPException(
                    status_code=401,
                    detail="Invalid email or password."
                )

            return {
                "status": "Success",
                "message": "Login successful.",
                "student_ID": result["student_ID"],
                "student_name": result["student_name"]
            }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=str(e)
        )

# __________SPONSOR REGISTRATION & LOGIN___________

class SponsorRegistration(BaseModel):
    company_name: str = Field(min_length=1, max_length=255)
    contact_info: str = Field(min_length=1, max_length=255)
    email: str = Field(min_length=1, max_length=255)
    password: str = Field(min_length=8)


class SponsorLogin(BaseModel):
    email: str = Field(min_length=1, max_length=255)
    password: str = Field(min_length=1)


@app.post("/register/sponsor")
def register_sponsor(sponsor: SponsorRegistration):
    try:
        company_name = sponsor.company_name.strip()
        contact_info = sponsor.contact_info.strip()
        email = sponsor.email.strip().lower()

        if not company_name or not contact_info or not email:
            raise HTTPException(status_code=400, detail="All registration fields are required.")

        hashed_password = hash_password(sponsor.password)

        with engine.begin() as connection:
            existing = connection.execute(
                text("SELECT sponsor_ID FROM SPONSORS WHERE email = :email"),
                {"email": email},
            ).first()
            if existing:
                raise HTTPException(status_code=409, detail="Email address is already registered.")

            result = connection.execute(
                text("""
                    INSERT INTO SPONSORS (company_name, contact_info, email, password_hash)
                    VALUES (:company_name, :contact_info, :email, :password_hash)
                """),
                {
                    "company_name": company_name,
                    "contact_info": contact_info,
                    "email": email,
                    "password_hash": hashed_password,
                },
            )
            new_sponsor_id = result.lastrowid

        return {
            "status": "Success",
            "message": "Sponsor registered successfully.",
            "sponsor_ID": new_sponsor_id,
            "company_name": company_name,
        }
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/login/sponsor")
def login_sponsor(sponsor: SponsorLogin):
    email = sponsor.email.strip().lower()
    try:
        with engine.connect() as connection:
            result = connection.execute(
                text("""
                    SELECT sponsor_ID, company_name, password_hash
                    FROM SPONSORS
                    WHERE email = :email
                """),
                {"email": email},
            ).mappings().first()

            if result is None or not result["password_hash"]:
                raise HTTPException(status_code=401, detail="Invalid email or password.")

            if not verify_password(sponsor.password, result["password_hash"]):
                raise HTTPException(status_code=401, detail="Invalid email or password.")

            return {
                "status": "Success",
                "message": "Login successful.",
                "sponsor_ID": result["sponsor_ID"],
                "company_name": result["company_name"],
            }
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# __________AI MATCHING ENDPOINT___________
@app.post("/matchmaking/{student_id}")
@app.post("/matchmaking/{student_id}")
def run_ai_matchmaking(student_id: int):
    try:
        # engine.begin() commits automatically and rolls back if anything fails
        with engine.begin() as connection:
            s = connection.execute(text("""
                SELECT student_name, academic_record, cgpa, household_income,
                    skills, extracurricular, experience
                FROM STUDENT WHERE student_ID = :sid
            """), {"sid": student_id}).mappings().first()

            if s is None:
                raise HTTPException(status_code=404, detail="Student not found")

            student = {
                "id": student_id,
                "cgpa": _f(s["cgpa"]),
                "household_income": _f(s["household_income"]),
                "academic_text": s["academic_record"] or "",
                "skills_text": s["skills"] or "",
                "extracurricular_text": s["extracurricular"] or "",
                "experience_text": s["experience"] or "",
            }

            rows = connection.execute(text("""
                SELECT scholarship_ID, title, fund_amount, deadline,
                    eligibility_criteria, scholarship_requirements,
                    min_cgpa, max_household_income, weight_academic, weight_skills,
                    weight_extracurricular, weight_experience
                FROM SCHOLARSHIP
                WHERE deadline IS NULL OR deadline >= CURDATE()
            """)).mappings().all()

            if not rows:
                raise HTTPException(status_code=404, detail="No active scholarships found")

            # look up each scholarship's display details by ID
            info = {r["scholarship_ID"]: r for r in rows}

            scholarships = [{
                "id": r["scholarship_ID"],
                "deadline": r["deadline"],
                "min_cgpa": _f(r["min_cgpa"]),
                "max_household_income": _f(r["max_household_income"]),
                "description": f"{r['eligibility_criteria'] or ''} {r['scholarship_requirements'] or ''}",
                "weights": {
                    "academic": _f(r["weight_academic"]) if r["weight_academic"] is not None else 0.25,
                    "skills": _f(r["weight_skills"]) if r["weight_skills"] is not None else 0.25,
                    "extracurricular": _f(r["weight_extracurricular"]) if r["weight_extracurricular"] is not None else 0.25,
                    "experience": _f(r["weight_experience"]) if r["weight_experience"] is not None else 0.25,
                },
            } for r in rows]

            results = recommend_for_student(student, scholarships)

            connection.execute(text("DELETE FROM MATCHMAKING WHERE student_ID = :sid"),
                            {"sid": student_id})
            for r in results:
                connection.execute(text("""
                    INSERT INTO MATCHMAKING (student_ID, scholarship_ID, TF_IDF_score, ranked_position)
                    VALUES (:sid, :sch, :score, :rank)
                """), {"sid": student_id, "sch": r["scholarship_id"],
                    "score": round(r["match_percentage"] / 100, 4),
                    "rank": r["ranked_position"]})

            matches = []
            for r in results:
                d = info[r["scholarship_id"]]
                matches.append({
                    "ranked_position": r["ranked_position"],
                    "scholarship_ID": r["scholarship_id"],
                    "title": d["title"],
                    "fund_amount": _f(d["fund_amount"]),
                    "deadline": str(d["deadline"]) if d["deadline"] else None,
                    "match_percentage": r["match_percentage"],
                    "breakdown": r["breakdown"],
                    "matched_keywords": r["matched_keywords"],
                })

            return {
                "student_ID": student_id,
                "student_name": s["student_name"],
                "matches": matches,
            }
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/students/{student_id}")
def get_student(student_id: int):
    try:
        with engine.connect() as connection:
            s = connection.execute(text("""
                SELECT student_ID, student_name, student_number, email,
                    academic_record, financial_information, cgpa,
                    household_income, skills, extracurricular, experience
                FROM STUDENT WHERE student_ID = :sid
            """), {"sid": student_id}).mappings().first()

            if s is None:
                raise HTTPException(status_code=404, detail="Student not found")

            d = dict(s)
            d["cgpa"] = _f(d["cgpa"])
            d["household_income"] = _f(d["household_income"])
            return d
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.put("/students/{student_id}")
def update_student(student_id: int, profile: StudentProfile):
    try:
        # only update the fields that were actually sent
        data = profile.model_dump(exclude_unset=True)
        if not data:
            raise HTTPException(status_code=400, detail="Nothing to update")
        if "student_name" in data and not (data["student_name"] or "").strip():
            raise HTTPException(status_code=400, detail="Name cannot be empty")

        set_sql = ", ".join(f"{k} = :{k}" for k in data)  # keys come from the model, not the user
        with engine.begin() as connection:
            exists = connection.execute(
                text("SELECT 1 FROM STUDENT WHERE student_ID = :sid"),
                {"sid": student_id}).fetchone()
            if exists is None:
                raise HTTPException(status_code=404, detail="Student not found")

            connection.execute(
                text(f"UPDATE STUDENT SET {set_sql} WHERE student_ID = :sid"),
                {**data, "sid": student_id})
        return {"status": "Success", "message": "Profile updated"}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/students/{student_id}/applications")
def get_student_applications(student_id: int):
    try:
        with engine.connect() as connection:
            rows = connection.execute(text("""
                SELECT a.application_ID,
                       a.scholarship_ID,
                       COALESCE(s.title, CONCAT('Scholarship ', a.scholarship_ID)) AS title,
                       COALESCE(sp.company_name, 'Sponsor') AS organization,
                       COALESCE(a.tracking_status, 'Submitted') AS tracking_status,
                       a.submission_date,
                       a.document_checklist_status
                FROM APPLICATION a
                JOIN SCHOLARSHIP s ON s.scholarship_ID = a.scholarship_ID
                LEFT JOIN SPONSORS sp ON sp.sponsor_ID = s.sponsor_ID
                WHERE a.student_ID = :sid
                ORDER BY a.submission_date DESC, a.application_ID DESC
            """), {"sid": student_id}).mappings().all()

            applications = []
            for r in rows:
                d = dict(r)
                if d["submission_date"] is not None:
                    d["submission_date"] = d["submission_date"].strftime("%d %B %Y")
                else:
                    d["submission_date"] = "Not available"
                applications.append(d)

            return {"status": "Success", "applications": applications}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/students")
def create_student(profile: StudentProfile):
    try:
        name = (profile.student_name or "").strip()
        if not name:
            raise HTTPException(status_code=400, detail="Name cannot be empty")
        with engine.begin() as connection:
            result = connection.execute(
                text("INSERT INTO STUDENT (student_name) VALUES (:name)"),
                {"name": name},
            )
            return {"status": "Success", "student_ID": result.lastrowid}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

# __________SCHOLARSHIP MANAGEMENT___________


# GET: Retrieve scholarships
@app.get("/scholarships")
def get_scholarships(sponsor_id: Optional[int] = None):
    try:
        with engine.connect() as connection:

            if sponsor_id is not None:
                # Retrieve scholarships belonging to this sponsor only
                result = connection.execute(
                    text("""
                        SELECT *
                        FROM SCHOLARSHIP
                        WHERE sponsor_ID = :sponsor_id
                    """),
                    {"sponsor_id": sponsor_id}
                )
            else:
                # Without sponsor_id, retrieve all scholarships
                # This keeps the student Explore page working
                result = connection.execute(
                    text("SELECT * FROM SCHOLARSHIP")
                )

            scholarships = result.mappings().all()

            return {
                "status": "Success",
                "scholarships": scholarships
            }

    except Exception as e:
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
        params = scholarship_params(scholarship)
        with engine.connect() as connection:
            result = connection.execute(text("""
                INSERT INTO SCHOLARSHIP
                (sponsor_ID, title, fund_amount, eligibility_criteria, scholarship_requirements,
                deadline, min_cgpa, max_household_income,
                weight_academic, weight_skills, weight_extracurricular, weight_experience)
                VALUES
                (:sponsor_ID, :title, :fund_amount, :eligibility, :requirements,
                :deadline, :min_cgpa, :max_income,
                :w_acad, :w_skills, :w_extra, :w_exp)
            """), params)
            connection.commit()
            return {"status": "Success", "message": "Scholarship created successfully.",
                    "scholarship_ID": result.lastrowid}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.put("/scholarships/{scholarship_id}")
def update_scholarship(scholarship_id: int, scholarship: Scholarship):
    try:
        params = scholarship_params(scholarship)
        params["id"] = scholarship_id
        with engine.connect() as connection:
            exists = connection.execute(
                text("SELECT 1 FROM SCHOLARSHIP WHERE scholarship_ID = :id"),
                {"id": scholarship_id}).fetchone()
            if exists is None:
                raise HTTPException(status_code=404, detail="Scholarship not found.")
            connection.execute(text("""
                UPDATE SCHOLARSHIP
                SET sponsor_ID = :sponsor_ID, title = :title, fund_amount = :fund_amount,
                    eligibility_criteria = :eligibility, scholarship_requirements = :requirements,
                    deadline = :deadline, min_cgpa = :min_cgpa, max_household_income = :max_income,
                    weight_academic = :w_acad, weight_skills = :w_skills,
                    weight_extracurricular = :w_extra, weight_experience = :w_exp
                WHERE scholarship_ID = :id
            """), params)
            connection.commit()
            return {"status": "Success", "message": "Scholarship updated successfully!"}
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

@app.get("/scholarships/{scholarship_id}/ranked-applicants")
def get_ranked_applicants(scholarship_id: int):
    try:
        with engine.connect() as connection:
            rows = connection.execute(text("""
                SELECT a.application_ID, a.student_ID, s.student_name,
                        m.TF_IDF_score, a.tracking_status
                FROM APPLICATION a
                JOIN MATCHMAKING m ON m.student_ID = a.student_ID
                                    AND m.scholarship_ID = a.scholarship_ID
                JOIN STUDENT s ON s.student_ID = a.student_ID
                WHERE a.scholarship_ID = :id
                ORDER BY m.TF_IDF_score DESC
            """), {"id": scholarship_id}).mappings().all()
            return {"status": "Success",
                    "applicants": [{**dict(r), "match_percentage": round(float(r["TF_IDF_score"]) * 100, 1)}
                                    for r in rows]}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))