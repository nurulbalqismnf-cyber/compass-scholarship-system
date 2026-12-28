from __future__ import annotations

import hashlib
import secrets
import hmac
import os

from typing import Optional
from datetime import date

from matching import recommend_for_student

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware

from sqlalchemy import create_engine, text

from dotenv import load_dotenv

from pydantic import BaseModel, Field


# =====================================================
# SCHOLARSHIP MANAGEMENT MODEL
# =====================================================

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


class ApplicationStatusUpdate(BaseModel):
    tracking_status: str


class ApplicationCreate(BaseModel):
    student_ID: int
    scholarship_ID: int
    document_checklist_status: str = "Submitted"


def scholarship_params(s: Scholarship) -> dict:
    total = (
        s.weight_academic
        + s.weight_skills
        + s.weight_extracurricular
        + s.weight_experience
    )

    if abs(total - 1.0) > 0.01:
        raise HTTPException(
            status_code=400,
            detail="Weights must add up to 1.0 (100%)"
        )

    return {
        "sponsor_ID": s.sponsor_ID,
        "title": s.title,
        "fund_amount": s.fund_amount,
        "eligibility": s.eligibility_criteria,
        "requirements": s.scholarship_requirements,
        "deadline": s.deadline,
        "min_cgpa": s.min_cgpa,
        "max_income": s.max_household_income,
        "w_acad": s.weight_academic,
        "w_skills": s.weight_skills,
        "w_extra": s.weight_extracurricular,
        "w_exp": s.weight_experience,
    }


# =====================================================
# STUDENT MODELS
# =====================================================

class StudentRegistration(BaseModel):
    student_name: str = Field(min_length=1, max_length=255)
    student_number: str = Field(min_length=1, max_length=50)
    university: str = Field(min_length=1, max_length=255)
    email: str = Field(min_length=1, max_length=255)
    password: str = Field(min_length=8)


class StudentLogin(BaseModel):
    email: str = Field(min_length=1, max_length=255)
    password: str = Field(min_length=1)


class StudentProfile(BaseModel):
    student_name: Optional[str] = None
    academic_record: Optional[str] = None
    financial_information: Optional[str] = None
    cgpa: Optional[float] = Field(default=None, ge=0, le=4)
    household_income: Optional[float] = Field(default=None, ge=0)
    skills: Optional[str] = None
    extracurricular: Optional[str] = None
    experience: Optional[str] = None


# =====================================================
# SPONSOR MODELS
# =====================================================

class SponsorRegistration(BaseModel):
    company_name: str = Field(min_length=1, max_length=255)
    contact_info: str = Field(min_length=1, max_length=255)
    email: str = Field(min_length=1, max_length=255)
    password: str = Field(min_length=8)


class SponsorLogin(BaseModel):
    email: str = Field(min_length=1, max_length=255)
    password: str = Field(min_length=1)


class SponsorProfile(BaseModel):
    company_name: Optional[str] = None
    contact_info: Optional[str] = None
    sponsor_activity: Optional[str] = None
    logo_url: Optional[str] = None


# =====================================================
# DATABASE AND APP SETUP
# =====================================================

load_dotenv(
    dotenv_path=os.path.join(os.path.dirname(__file__), ".env"),
    override=True
)

DATABASE_URL = os.getenv("DATABASE_URL")

if not DATABASE_URL:
    raise RuntimeError("DATABASE_URL is missing from the .env file")

engine = create_engine(DATABASE_URL)

app = FastAPI(title="Compass AI Matchmaking API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# =====================================================
# TEST DATABASE CONNECTION
# =====================================================

@app.get("/")
def test_db_connection():
    try:
        with engine.connect() as connection:
            connection.execute(text("SELECT 1"))

        return {
            "status": "Success",
            "message": "Connected to Compass DB!"
        }

    except Exception as e:
        return {
            "status": "Failed",
            "message": str(e)
        }


# =====================================================
# PASSWORD FUNCTIONS
# =====================================================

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


def _f(x):
    return float(x) if x is not None else None


# =====================================================
# STUDENT REGISTRATION
# =====================================================

@app.post("/register/student")
def register_student(student: StudentRegistration):

    try:
        name = student.student_name.strip()
        student_number = student.student_number.strip()
        university = student.university.strip()
        email = student.email.strip().lower()

        if not name or not student_number or not university or not email:
            raise HTTPException(
                status_code=400,
                detail="All registration fields are required."
            )

        hashed_password = hash_password(student.password)

        with engine.begin() as connection:

            #rejecting duplicate email addresses during student registration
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
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# STUDENT LOGIN
# =====================================================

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
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# SPONSOR REGISTRATION
# =====================================================

@app.post("/register/sponsor")
def register_sponsor(sponsor: SponsorRegistration):

    try:
        company_name = sponsor.company_name.strip()
        contact_info = sponsor.contact_info.strip()
        email = sponsor.email.strip().lower()

        if not company_name or not contact_info or not email:
            raise HTTPException(
                status_code=400,
                detail="All registration fields are required."
            )

        hashed_password = hash_password(sponsor.password)

        with engine.begin() as connection:

            existing = connection.execute(
                text("""
                    SELECT sponsor_ID
                    FROM SPONSORS
                    WHERE email = :email
                """),
                {"email": email}
            ).first()

            if existing:
                raise HTTPException(
                    status_code=409,
                    detail="Email address is already registered."
                )

            result = connection.execute(
                text("""
                    INSERT INTO SPONSORS
                    (
                        company_name,
                        contact_info,
                        email,
                        password_hash
                    )
                    VALUES
                    (
                        :company_name,
                        :contact_info,
                        :email,
                        :password_hash
                    )
                """),
                {
                    "company_name": company_name,
                    "contact_info": contact_info,
                    "email": email,
                    "password_hash": hashed_password
                }
            )

            new_sponsor_id = result.lastrowid

        return {
            "status": "Success",
            "message": "Sponsor registered successfully.",
            "sponsor_ID": new_sponsor_id,
            "company_name": company_name
        }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# SPONSOR LOGIN
# =====================================================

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
                {"email": email}
            ).mappings().first()

            if result is None or not result["password_hash"]:
                raise HTTPException(
                    status_code=401,
                    detail="Invalid email or password."
                )

            if not verify_password(
                sponsor.password,
                result["password_hash"]
            ):
                raise HTTPException(
                    status_code=401,
                    detail="Invalid email or password."
                )

            return {
                "status": "Success",
                "message": "Login successful.",
                "sponsor_ID": result["sponsor_ID"],
                "company_name": result["company_name"]
            }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# SPONSOR PROFILE
# =====================================================

@app.get("/sponsors/{sponsor_id}")
def get_sponsor(sponsor_id: int):

    try:
        with engine.connect() as connection:

            s = connection.execute(text("""
                SELECT
                    sponsor_ID,
                    company_name,
                    contact_info,
                    sponsor_activity,
                    email,
                    logo_url
                FROM SPONSORS
                WHERE sponsor_ID = :sid
            """), {"sid": sponsor_id}).mappings().first()

            if s is None:
                raise HTTPException(
                    status_code=404,
                    detail="Sponsor not found"
                )

            return dict(s)

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.put("/sponsors/{sponsor_id}")
def update_sponsor(sponsor_id: int, profile: SponsorProfile):

    try:
        data = profile.model_dump(exclude_unset=True)

        if not data:
            raise HTTPException(
                status_code=400,
                detail="Nothing to update"
            )

        if (
            "company_name" in data
            and not (data["company_name"] or "").strip()
        ):
            raise HTTPException(
                status_code=400,
                detail="Company name cannot be empty"
            )

        set_sql = ", ".join(
            f"{k} = :{k}"
            for k in data
        )

        with engine.begin() as connection:

            exists = connection.execute(
                text("""
                    SELECT 1
                    FROM SPONSORS
                    WHERE sponsor_ID = :sid
                """),
                {"sid": sponsor_id}
            ).fetchone()

            if exists is None:
                raise HTTPException(
                    status_code=404,
                    detail="Sponsor not found"
                )

            connection.execute(
                text(f"""
                    UPDATE SPONSORS
                    SET {set_sql}
                    WHERE sponsor_ID = :sid
                """),
                {
                    **data,
                    "sid": sponsor_id
                }
            )

        return {
            "status": "Success",
            "message": "Sponsor profile updated"
        }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# AI MATCHMAKING
# =====================================================

@app.post("/matchmaking/{student_id}")
def run_ai_matchmaking(student_id: int):

    try:
        with engine.begin() as connection:

            s = connection.execute(text("""
                SELECT
                    student_name,
                    academic_record,
                    cgpa,
                    household_income,
                    skills,
                    extracurricular,
                    experience
                FROM STUDENT
                WHERE student_ID = :sid
            """), {"sid": student_id}).mappings().first()

            if s is None:
                raise HTTPException(
                    status_code=404,
                    detail="Student not found"
                )

            student = {
                "id": student_id,
                "cgpa": _f(s["cgpa"]),
                "household_income": _f(s["household_income"]),
                "academic_text": s["academic_record"] or "",
                "skills_text": s["skills"] or "",
                "extracurricular_text": s["extracurricular"] or "",
                "experience_text": s["experience"] or ""
            }

            rows = connection.execute(text("""
                SELECT
                    sc.scholarship_ID,
                    sc.title,
                    sc.fund_amount,
                    sc.deadline,
                    sc.eligibility_criteria,
                    sc.scholarship_requirements,
                    sc.min_cgpa,
                    sc.max_household_income,
                    sc.weight_academic,
                    sc.weight_skills,
                    sc.weight_extracurricular,
                    sc.weight_experience,
                    sp.company_name,
                    sp.logo_url
                FROM SCHOLARSHIP sc
                LEFT JOIN SPONSORS sp
                    ON sp.sponsor_ID = sc.sponsor_ID
                WHERE sc.deadline IS NULL
                    OR sc.deadline >= CURDATE()
            """)).mappings().all()

            if not rows:
                raise HTTPException(
                    status_code=404,
                    detail="No active scholarships found"
                )

            info = {
                r["scholarship_ID"]: r
                for r in rows
            }

            scholarships = [{
                "id": r["scholarship_ID"],
                "deadline": r["deadline"],
                "min_cgpa": _f(r["min_cgpa"]),
                "max_household_income": _f(r["max_household_income"]),
                "description": (
                    f"{r['eligibility_criteria'] or ''} "
                    f"{r['scholarship_requirements'] or ''}"
                ),
                "weights": {
                    "academic": (
                        _f(r["weight_academic"])
                        if r["weight_academic"] is not None
                        else 0.25
                    ),
                    "skills": (
                        _f(r["weight_skills"])
                        if r["weight_skills"] is not None
                        else 0.25
                    ),
                    "extracurricular": (
                        _f(r["weight_extracurricular"])
                        if r["weight_extracurricular"] is not None
                        else 0.25
                    ),
                    "experience": (
                        _f(r["weight_experience"])
                        if r["weight_experience"] is not None
                        else 0.25
                    )
                }
            } for r in rows]

            results = recommend_for_student(student, scholarships)

            connection.execute(
                text("""
                    DELETE FROM MATCHMAKING
                    WHERE student_ID = :sid
                """),
                {"sid": student_id}
            )

            for r in results:
                connection.execute(text("""
                    INSERT INTO MATCHMAKING
                    (
                        student_ID,
                        scholarship_ID,
                        TF_IDF_score,
                        ranked_position
                    )
                    VALUES
                    (
                        :sid,
                        :sch,
                        :score,
                        :rank
                    )
                """), {
                    "sid": student_id,
                    "sch": r["scholarship_id"],
                    "score": round(
                        r["match_percentage"] / 100,
                        4
                    ),
                    "rank": r["ranked_position"]
                })

            matches = []

            for r in results:
                d = info[r["scholarship_id"]]

                matches.append({
                    "ranked_position": r["ranked_position"],
                    "scholarship_ID": r["scholarship_id"],
                    "title": d["title"],
                    "company_name": d["company_name"],
                    "logo_url": d["logo_url"],
                    "fund_amount": _f(d["fund_amount"]),
                    "deadline": (
                        str(d["deadline"])
                        if d["deadline"]
                        else None
                    ),
                    "match_percentage": r["match_percentage"],
                    "breakdown": r["breakdown"],
                    "matched_keywords": r["matched_keywords"]
                })

            return {
                "student_ID": student_id,
                "student_name": s["student_name"],
                "matches": matches
            }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# STUDENT PROFILE
# =====================================================

@app.get("/students/{student_id}")
def get_student(student_id: int):

    try:
        with engine.connect() as connection:

            s = connection.execute(text("""
                SELECT
                    student_ID,
                    student_name,
                    student_number,
                    email,
                    academic_record,
                    financial_information,
                    cgpa,
                    household_income,
                    skills,
                    extracurricular,
                    experience
                FROM STUDENT
                WHERE student_ID = :sid
            """), {"sid": student_id}).mappings().first()

            if s is None:
                raise HTTPException(
                    status_code=404,
                    detail="Student not found"
                )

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
        data = profile.model_dump(exclude_unset=True)

        if not data:
            raise HTTPException(
                status_code=400,
                detail="Nothing to update"
            )

        if (
            "student_name" in data
            and not (data["student_name"] or "").strip()
        ):
            raise HTTPException(
                status_code=400,
                detail="Name cannot be empty"
            )

        set_sql = ", ".join(
            f"{k} = :{k}"
            for k in data
        )

        with engine.begin() as connection:

            exists = connection.execute(
                text("""
                    SELECT 1
                    FROM STUDENT
                    WHERE student_ID = :sid
                """),
                {"sid": student_id}
            ).fetchone()

            if exists is None:
                raise HTTPException(
                    status_code=404,
                    detail="Student not found"
                )

            connection.execute(
                text(f"""
                    UPDATE STUDENT
                    SET {set_sql}
                    WHERE student_ID = :sid
                """),
                {
                    **data,
                    "sid": student_id
                }
            )

        return {
            "status": "Success",
            "message": "Profile updated"
        }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/students/{student_id}/applications")
def get_student_applications(student_id: int):

    try:
        with engine.connect() as connection:

            rows = connection.execute(text("""
                SELECT
                    a.application_ID,
                    a.scholarship_ID,
                    COALESCE(
                        s.title,
                        CONCAT('Scholarship ', a.scholarship_ID)
                    ) AS title,
                    COALESCE(sp.company_name, 'Sponsor') AS organization,
                    COALESCE(
                        a.tracking_status,
                        'Submitted'
                    ) AS tracking_status,
                    a.submission_date,
                    a.document_checklist_status
                FROM APPLICATION a
                JOIN SCHOLARSHIP s
                    ON s.scholarship_ID = a.scholarship_ID
                LEFT JOIN SPONSORS sp
                    ON sp.sponsor_ID = s.sponsor_ID
                WHERE a.student_ID = :sid
                ORDER BY
                    a.submission_date DESC,
                    a.application_ID DESC
            """), {"sid": student_id}).mappings().all()

            applications = []

            for r in rows:
                d = dict(r)

                if d["submission_date"] is not None:
                    d["submission_date"] = (
                        d["submission_date"].strftime("%d %B %Y")
                    )
                else:
                    d["submission_date"] = "Not available"

                applications.append(d)

            return {
                "status": "Success",
                "applications": applications
            }

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/students")
def create_student(profile: StudentProfile):

    try:
        name = (profile.student_name or "").strip()

        if not name:
            raise HTTPException(
                status_code=400,
                detail="Name cannot be empty"
            )

        with engine.begin() as connection:

            result = connection.execute(
                text("""
                    INSERT INTO STUDENT (student_name)
                    VALUES (:name)
                """),
                {"name": name}
            )

            return {
                "status": "Success",
                "student_ID": result.lastrowid
            }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# SCHOLARSHIP MANAGEMENT
# =====================================================

@app.get("/scholarships")
def get_scholarships(sponsor_id: Optional[int] = None):

    try:
        with engine.connect() as connection:

            if sponsor_id is not None:
                result = connection.execute(
                    text("""
                        SELECT *
                        FROM SCHOLARSHIP
                        WHERE sponsor_ID = :sponsor_id
                    """),
                    {"sponsor_id": sponsor_id}
                )
            else:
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


@app.get("/scholarships/{scholarship_id}")
def get_scholarship(scholarship_id: int):

    try:
        with engine.connect() as connection:

            result = connection.execute(
                text("""
                    SELECT
                        sc.*,
                        sp.company_name,
                        sp.logo_url
                    FROM SCHOLARSHIP sc
                    LEFT JOIN SPONSORS sp
                        ON sp.sponsor_ID = sc.sponsor_ID
                    WHERE sc.scholarship_ID = :id
                """),
                {"id": scholarship_id}
            )

            scholarship = result.mappings().first()

            if scholarship is None:
                raise HTTPException(
                    status_code=404,
                    detail="Scholarship not found."
                )

            return {
                "status": "Success",
                "scholarship": dict(scholarship)
            }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/scholarships")
def create_scholarship(scholarship: Scholarship):

    try:
        params = scholarship_params(scholarship)

        with engine.begin() as connection:

            sponsor = connection.execute(
                text("""
                    SELECT sponsor_ID
                    FROM SPONSORS
                    WHERE sponsor_ID = :sponsor_id
                """),
                {"sponsor_id": scholarship.sponsor_ID}
            ).first()

            if sponsor is None:
                raise HTTPException(
                    status_code=404,
                    detail="Sponsor not found."
                )

            result = connection.execute(text("""
                INSERT INTO SCHOLARSHIP
                (
                    sponsor_ID,
                    title,
                    fund_amount,
                    eligibility_criteria,
                    scholarship_requirements,
                    deadline,
                    min_cgpa,
                    max_household_income,
                    weight_academic,
                    weight_skills,
                    weight_extracurricular,
                    weight_experience
                )
                VALUES
                (
                    :sponsor_ID,
                    :title,
                    :fund_amount,
                    :eligibility,
                    :requirements,
                    :deadline,
                    :min_cgpa,
                    :max_income,
                    :w_acad,
                    :w_skills,
                    :w_extra,
                    :w_exp
                )
            """), params)

            return {
                "status": "Success",
                "message": "Scholarship created successfully.",
                "scholarship_ID": result.lastrowid
            }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.put("/scholarships/{scholarship_id}")
def update_scholarship(
    scholarship_id: int,
    scholarship: Scholarship,
    sponsor_id: int
):

    try:
        params = scholarship_params(scholarship)

        params["id"] = scholarship_id
        params["sponsor_id"] = sponsor_id

        if scholarship.sponsor_ID != sponsor_id:
            raise HTTPException(
                status_code=403,
                detail="You cannot transfer scholarship ownership."
            )

        with engine.begin() as connection:

            exists = connection.execute(
                text("""
                    SELECT scholarship_ID
                    FROM SCHOLARSHIP
                    WHERE scholarship_ID = :id
                    AND sponsor_ID = :sponsor_id
                """),
                params
            ).first()

            if exists is None:
                raise HTTPException(
                    status_code=404,
                    detail="Scholarship not found or you do not own it."
                )

            connection.execute(text("""
                UPDATE SCHOLARSHIP
                SET
                    title = :title,
                    fund_amount = :fund_amount,
                    eligibility_criteria = :eligibility,
                    scholarship_requirements = :requirements,
                    deadline = :deadline,
                    min_cgpa = :min_cgpa,
                    max_household_income = :max_income,
                    weight_academic = :w_acad,
                    weight_skills = :w_skills,
                    weight_extracurricular = :w_extra,
                    weight_experience = :w_exp
                WHERE scholarship_ID = :id
                AND sponsor_ID = :sponsor_id
            """), params)

            return {
                "status": "Success",
                "message": "Scholarship updated successfully!"
            }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.delete("/scholarships/{scholarship_id}")
def delete_scholarship(
    scholarship_id: int,
    sponsor_id: int
):

    try:
        with engine.begin() as connection:

            exists = connection.execute(
                text("""
                    SELECT scholarship_ID
                    FROM SCHOLARSHIP
                    WHERE scholarship_ID = :id
                    AND sponsor_ID = :sponsor_id
                """),
                {
                    "id": scholarship_id,
                    "sponsor_id": sponsor_id
                }
            ).first()

            if exists is None:
                raise HTTPException(
                    status_code=404,
                    detail="Scholarship not found or you do not own it."
                )

            connection.execute(
                text("""
                    DELETE FROM SCHOLARSHIP
                    WHERE scholarship_ID = :id
                    AND sponsor_ID = :sponsor_id
                """),
                {
                    "id": scholarship_id,
                    "sponsor_id": sponsor_id
                }
            )

            return {
                "status": "Success",
                "message": "Scholarship deleted successfully!"
            }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# SPONSOR: RANKED APPLICANTS
# =====================================================

@app.get("/scholarships/{scholarship_id}/ranked-applicants")
def get_ranked_applicants(
    scholarship_id: int,
    sponsor_id: int
):
    try:
        with engine.connect() as connection:

            scholarship = connection.execute(
                text("""
                    SELECT scholarship_ID
                    FROM SCHOLARSHIP
                    WHERE scholarship_ID = :id
                    AND sponsor_ID = :sponsor_id
                """),
                {
                    "id": scholarship_id,
                    "sponsor_id": sponsor_id
                }
            ).first()

            if scholarship is None:
                raise HTTPException(
                    status_code=404,
                    detail="Scholarship not found or access denied."
                )

            rows = connection.execute(text("""
                SELECT
                    a.application_ID,
                    a.student_ID,
                    s.student_name,
                    m.TF_IDF_score,
                    a.tracking_status
                FROM APPLICATION a
                JOIN MATCHMAKING m
                    ON m.student_ID = a.student_ID
                    AND m.scholarship_ID = a.scholarship_ID
                JOIN STUDENT s
                    ON s.student_ID = a.student_ID
                WHERE a.scholarship_ID = :id
                ORDER BY m.TF_IDF_score DESC
            """), {
                "id": scholarship_id
            }).mappings().all()

            return {
                "status": "Success",
                "applicants": [
                    {
                        **dict(r),
                        "match_percentage": round(
                            float(r["TF_IDF_score"]) * 100,
                            1
                        )
                    }
                    for r in rows
                ]
            }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=str(e)
        )


# =====================================================
# UPDATE APPLICATION STATUS
# =====================================================

@app.patch("/applications/{application_id}/status")
def update_application_status(
    application_id: int,
    sponsor_id: int,
    update: ApplicationStatusUpdate
):
    allowed_statuses = [
        "Shortlisted",
        "In Review",
        "Approved",
        "Rejected"
    ]

    new_status = update.tracking_status.strip()

    if new_status not in allowed_statuses:
        raise HTTPException(
            status_code=400,
            detail="Invalid application status."
        )

    connection.execute(
    text("""
        UPDATE APPLICATION
        SET tracking_status = :status
        WHERE application_ID = :application_id
    """),
    {"status": new_status, "application_id": application_id}
    )

    try:
        with engine.begin() as connection:

            application = connection.execute(
                text("""
                    SELECT a.application_ID
                    FROM APPLICATION a
                    JOIN SCHOLARSHIP s
                        ON s.scholarship_ID = a.scholarship_ID
                    WHERE a.application_ID = :application_id
                    AND s.sponsor_ID = :sponsor_id
                """),
                {
                    "application_id": application_id,
                    "sponsor_id": sponsor_id
                }
            ).first()

            if application is None:
                raise HTTPException(
                    status_code=404,
                    detail="Application not found or access denied."
                )

            connection.execute(
                text("""
                    UPDATE APPLICATION
                    SET tracking_status = :status
                    WHERE application_ID = :application_id
                """),
                {
                    "status": new_status,
                    "application_id": application_id
                }
            )

            return {
                "status": "Success",
                "message": "Application status updated successfully.",
                "application_ID": application_id,
                "tracking_status": new_status
            }

    except HTTPException:
        raise

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=str(e)
        )


# =====================================================
# STUDENT: SUBMIT APPLICATION
# =====================================================

@app.post("/applications")
def create_application(application: ApplicationCreate):
    try:
        with engine.begin() as connection:
            student = connection.execute(
                text("SELECT student_ID FROM STUDENT WHERE student_ID = :sid"),
                {"sid": application.student_ID},
            ).first()
            if student is None:
                raise HTTPException(status_code=404, detail="Student not found.")

            scholarship = connection.execute(
                text("SELECT scholarship_ID FROM SCHOLARSHIP WHERE scholarship_ID = :sch"),
                {"sch": application.scholarship_ID},
            ).first()
            if scholarship is None:
                raise HTTPException(status_code=404, detail="Scholarship not found.")

            existing = connection.execute(
                text("""
                    SELECT application_ID
                    FROM APPLICATION
                    WHERE student_ID = :sid AND scholarship_ID = :sch
                """),
                {"sid": application.student_ID, "sch": application.scholarship_ID},
            ).first()
            if existing:
                raise HTTPException(
                    status_code=409,
                    detail="You have already applied for this scholarship.",
                )

            result = connection.execute(
                text("""
                    INSERT INTO APPLICATION
                    (
                        student_ID,
                        scholarship_ID,
                        submission_date,
                        document_checklist_status,
                        tracking_status
                    )
                    VALUES
                    (
                        :sid,
                        :sch,
                        NOW(),
                        :doc_status,
                        'Submitted'
                    )
                """),
                {
                    "sid": application.student_ID,
                    "sch": application.scholarship_ID,
                    "doc_status": application.document_checklist_status,
                },
            )

            return {
                "status": "Success",
                "message": "Application submitted successfully!",
                "application_ID": result.lastrowid,
            }

    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))