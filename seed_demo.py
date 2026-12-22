"""Seed demo sponsors, scholarships, students, applications, and matchmaking scores.

Safe to run multiple times (updates existing demo rows without duplicating).
Run from the repo root with (venv) active:
    python seed_demo.py
"""

from datetime import date
from sqlalchemy import text

from main import engine, hash_password
from matching import recommend_for_student

DEMO_PASSWORD = "Password123"

SPONSORS = [
    {
        "company_name": "TechFuture Foundation",
        "contact_info": "03-5555-1001",
        "sponsor_activity": "Supports computer science, engineering, and technology students.",
        "email": "techfuture@compass.my",
    },
    {
        "company_name": "Bright Minds Trust",
        "contact_info": "03-5555-2002",
        "sponsor_activity": "Supports student leaders and B40/M40 community builders.",
        "email": "brightminds@compass.my",
    },
]

SCHOLARSHIPS = [
    {
        "company_name": "TechFuture Foundation",
        "title": "TechFuture Skills Award",
        "fund_amount": 20000,
        "eligibility_criteria": "Computer science and technology students with strong programming skills",
        "scholarship_requirements": "Software projects, machine learning, Python experience, mobile apps",
        "deadline": date(2027, 6, 30),
        "min_cgpa": 3.50,
        "max_household_income": 5000,
        "weight_academic": 0.20,
        "weight_skills": 0.50,
        "weight_extracurricular": 0.10,
        "weight_experience": 0.20,
    },
    {
        "company_name": "Bright Minds Trust",
        "title": "Bright Minds Leadership Grant",
        "fund_amount": 10000,
        "eligibility_criteria": "Students with leadership potential and community involvement",
        "scholarship_requirements": "Led clubs, organised events, volunteer experience",
        "deadline": date(2027, 7, 15),
        "min_cgpa": 3.00,
        "max_household_income": 6000,
        "weight_academic": 0.10,
        "weight_skills": 0.10,
        "weight_extracurricular": 0.60,
        "weight_experience": 0.20,
    },
    {
        "company_name": "TechFuture Foundation",
        "title": "Academic Excellence Bursary",
        "fund_amount": 15000,
        "eligibility_criteria": "Open to all students with excellent academic results",
        "scholarship_requirements": "Outstanding academic achievement, dean list, research",
        "deadline": date(2027, 8, 1),
        "min_cgpa": 3.80,
        "max_household_income": None,
        "weight_academic": 0.70,
        "weight_skills": 0.10,
        "weight_extracurricular": 0.10,
        "weight_experience": 0.10,
    },
]

STUDENTS = [
    {
        "student_name": "Fara Aulia",
        "student_number": "USM230101",
        "university": "Universiti Sains Malaysia",
        "email": "fara@student.usm.my",
        "academic_record": "Dean list, strong in algorithm and data structures",
        "financial_information": "B40 household",
        "cgpa": 3.70,
        "household_income": 3000,
        "skills": "Python, machine learning, Flutter, software projects",
        "extracurricular": "Led university coding club, organised hackathon",
        "experience": "Software intern building mobile apps",
    },
    {
        "student_name": "Adam Hakim",
        "student_number": "USM230102",
        "university": "Universiti Sains Malaysia",
        "email": "adam@student.usm.my",
        "academic_record": "Good results in management and economics",
        "financial_information": "M40 household",
        "cgpa": 3.60,
        "household_income": 4000,
        "skills": "Public speaking, communication, Python basics",
        "extracurricular": "Led student clubs, organised charity events, volunteer community leader",
        "experience": "Event coordinator, volunteer experience",
    },
    {
        "student_name": "Ilviana Insyirah",
        "student_number": "USM230103",
        "university": "Universiti Sains Malaysia",
        "email": "ilviana@student.usm.my",
        "academic_record": "Outstanding academic achievement, dean list, excellent results, research",
        "financial_information": "B40 household",
        "cgpa": 3.92,
        "household_income": 3500,
        "skills": "Python, SQL, machine learning, technical writing",
        "extracurricular": "Mentor and volunteer tutor in coding club",
        "experience": "Research assistant on data analysis, web developer intern",
    },
]

APPLICATIONS = [
    ("fara@student.usm.my", "TechFuture Skills Award", "In Review"),
    ("fara@student.usm.my", "Bright Minds Leadership Grant", "Submitted"),
    ("adam@student.usm.my", "Bright Minds Leadership Grant", "Approved"),
    ("adam@student.usm.my", "TechFuture Skills Award", "Submitted"),
    ("ilviana@student.usm.my", "TechFuture Skills Award", "Submitted"),
    ("ilviana@student.usm.my", "Academic Excellence Bursary", "In Review"),
]


def main():
    pw_hash = hash_password(DEMO_PASSWORD)
    sponsor_ids = {}
    scholarship_ids = {}
    student_ids = {}

    with engine.begin() as conn:
        # 1. Sponsors
        for sp in SPONSORS:
            row = conn.execute(
                text("SELECT sponsor_ID FROM SPONSORS WHERE company_name = :n OR email = :e"),
                {"n": sp["company_name"], "e": sp["email"]},
            ).first()
            if row:
                sid = row[0]
                conn.execute(
                    text("""
                        UPDATE SPONSORS
                        SET contact_info = :c, sponsor_activity = :a,
                            email = :e, password_hash = :p
                        WHERE sponsor_ID = :id
                    """),
                    {
                        "c": sp["contact_info"],
                        "a": sp["sponsor_activity"],
                        "e": sp["email"],
                        "p": pw_hash,
                        "id": sid,
                    },
                )
            else:
                res = conn.execute(
                    text("""
                        INSERT INTO SPONSORS (company_name, contact_info, sponsor_activity, email, password_hash)
                        VALUES (:n, :c, :a, :e, :p)
                    """),
                    {
                        "n": sp["company_name"],
                        "c": sp["contact_info"],
                        "a": sp["sponsor_activity"],
                        "e": sp["email"],
                        "p": pw_hash,
                    },
                )
                sid = res.lastrowid
            sponsor_ids[sp["company_name"]] = sid

        # 2. Scholarships
        for sch in SCHOLARSHIPS:
            sp_id = sponsor_ids[sch["company_name"]]
            row = conn.execute(
                text("SELECT scholarship_ID FROM SCHOLARSHIP WHERE title = :t AND sponsor_ID = :sid"),
                {"t": sch["title"], "sid": sp_id},
            ).first()
            params = {
                "sid": sp_id,
                "title": sch["title"],
                "fund_amount": sch["fund_amount"],
                "elig": sch["eligibility_criteria"],
                "req": sch["scholarship_requirements"],
                "deadline": sch["deadline"],
                "min_cgpa": sch["min_cgpa"],
                "max_income": sch["max_household_income"],
                "w_acad": sch["weight_academic"],
                "w_skills": sch["weight_skills"],
                "w_extra": sch["weight_extracurricular"],
                "w_exp": sch["weight_experience"],
            }
            if row:
                sch_id = row[0]
                conn.execute(
                    text("""
                        UPDATE SCHOLARSHIP
                        SET fund_amount = :fund_amount, eligibility_criteria = :elig,
                            scholarship_requirements = :req, deadline = :deadline,
                            min_cgpa = :min_cgpa, max_household_income = :max_income,
                            weight_academic = :w_acad, weight_skills = :w_skills,
                            weight_extracurricular = :w_extra, weight_experience = :w_exp
                        WHERE scholarship_ID = :id
                    """),
                    {**params, "id": sch_id},
                )
            else:
                res = conn.execute(
                    text("""
                        INSERT INTO SCHOLARSHIP (
                            sponsor_ID, title, fund_amount, eligibility_criteria,
                            scholarship_requirements, deadline, min_cgpa, max_household_income,
                            weight_academic, weight_skills, weight_extracurricular, weight_experience
                        ) VALUES (
                            :sid, :title, :fund_amount, :elig, :req, :deadline,
                            :min_cgpa, :max_income, :w_acad, :w_skills, :w_extra, :w_exp
                        )
                    """),
                    params,
                )
                sch_id = res.lastrowid
            scholarship_ids[sch["title"]] = sch_id

        # 3. Students
        for st in STUDENTS:
            row = conn.execute(
                text("SELECT student_ID FROM STUDENT WHERE email = :e OR student_name = :n"),
                {"e": st["email"], "n": st["student_name"]},
            ).first()
            params = {**st, "password_hash": pw_hash}
            if row:
                st_id = row[0]
                conn.execute(
                    text("""
                        UPDATE STUDENT
                        SET student_number = :student_number, university = :university,
                            email = :email, password_hash = :password_hash,
                            academic_record = :academic_record,
                            financial_information = :financial_information,
                            cgpa = :cgpa, household_income = :household_income,
                            skills = :skills, extracurricular = :extracurricular,
                            experience = :experience
                        WHERE student_ID = :id
                    """),
                    {**params, "id": st_id},
                )
            else:
                res = conn.execute(
                    text("""
                        INSERT INTO STUDENT (
                            student_name, student_number, university, email, password_hash,
                            academic_record, financial_information, cgpa, household_income,
                            skills, extracurricular, experience
                        ) VALUES (
                            :student_name, :student_number, :university, :email, :password_hash,
                            :academic_record, :financial_information, :cgpa, :household_income,
                            :skills, :extracurricular, :experience
                        )
                    """),
                    params,
                )
                st_id = res.lastrowid
            student_ids[st["email"]] = st_id

        # 4. Run AI matchmaking & populate MATCHMAKING table
        sch_rows = conn.execute(
            text("""
                SELECT scholarship_ID, deadline, eligibility_criteria, scholarship_requirements,
                    min_cgpa, max_household_income, weight_academic, weight_skills,
                    weight_extracurricular, weight_experience
                FROM SCHOLARSHIP
                WHERE deadline IS NULL OR deadline >= CURDATE()
            """)
        ).mappings().all()

        sch_payload = [
            {
                "id": r["scholarship_ID"],
                "deadline": r["deadline"],
                "min_cgpa": float(r["min_cgpa"]) if r["min_cgpa"] is not None else None,
                "max_household_income": float(r["max_household_income"]) if r["max_household_income"] is not None else None,
                "description": f"{r['eligibility_criteria'] or ''} {r['scholarship_requirements'] or ''}",
                "weights": {
                    "academic": float(r["weight_academic"]) if r["weight_academic"] is not None else 0.25,
                    "skills": float(r["weight_skills"]) if r["weight_skills"] is not None else 0.25,
                    "extracurricular": float(r["weight_extracurricular"]) if r["weight_extracurricular"] is not None else 0.25,
                    "experience": float(r["weight_experience"]) if r["weight_experience"] is not None else 0.25,
                },
            }
            for r in sch_rows
        ]

        for st in STUDENTS:
            st_id = student_ids[st["email"]]
            student_payload = {
                "id": st_id,
                "cgpa": float(st["cgpa"]),
                "household_income": float(st["household_income"]),
                "academic_text": st["academic_record"],
                "skills_text": st["skills"],
                "extracurricular_text": st["extracurricular"],
                "experience_text": st["experience"],
            }
            results = recommend_for_student(student_payload, sch_payload)
            conn.execute(text("DELETE FROM MATCHMAKING WHERE student_ID = :sid"), {"sid": st_id})
            for r in results:
                conn.execute(
                    text("""
                        INSERT INTO MATCHMAKING (student_ID, scholarship_ID, TF_IDF_score, ranked_position)
                        VALUES (:sid, :sch, :score, :rank)
                    """),
                    {
                        "sid": st_id,
                        "sch": r["scholarship_id"],
                        "score": round(r["match_percentage"] / 100, 4),
                        "rank": r["ranked_position"],
                    },
                )

        # 5. Applications
        for email, sch_title, status in APPLICATIONS:
            st_id = student_ids[email]
            sch_id = scholarship_ids[sch_title]
            exists = conn.execute(
                text("SELECT 1 FROM APPLICATION WHERE student_ID = :sid AND scholarship_ID = :sch"),
                {"sid": st_id, "sch": sch_id},
            ).first()
            if not exists:
                conn.execute(
                    text("""
                        INSERT INTO APPLICATION (student_ID, scholarship_ID, submission_date, tracking_status)
                        VALUES (:sid, :sch, NOW(), :status)
                    """),
                    {"sid": st_id, "sch": sch_id, "status": status},
                )

    print("Demo data seeded successfully!\n")
    print(f"Password for ALL demo accounts: {DEMO_PASSWORD}\n")
    print("Sponsors (use Sponsor Portal login):")
    for sp in SPONSORS:
        print(f"  - {sp['company_name']}: {sp['email']} (sponsor_ID={sponsor_ids[sp['company_name']]})")
    print("\nStudents (use Student Sign In):")
    for st in STUDENTS:
        print(f"  - {st['student_name']}: {st['email']} (student_ID={student_ids[st['email']]})")


if __name__ == "__main__":
    main()