@app.put("/scholarships/{scholarship_id}")
def update_scholarship(scholarship_id: int, scholarship: Scholarship):
    try:
        params = scholarship_params(scholarship)
        params["id"] = scholarship_id
        with engine.connect() as connection:
            exists = connection.execute(
                text("SELECT 1 FROM SCHOLARSHIP WHERE scholarship_ID = :id"),
                {"id": scholarship_id}
            ).fetchone()
            if exists is None:
                raise HTTPException(status_code=404, detail="Scholarship not found.")

            connection.execute(
                text("""
                    UPDATE SCHOLARSHIP
                    SET sponsor_ID = :sponsor_ID,
                        fund_amount = :fund_amount,
                        eligibility_criteria = :eligibility,
                        scholarship_requirements = :requirements,
                        min_cgpa = :min_cgpa,
                        max_household_income = :max_income,
                        weight_academic = :w_acad,
                        weight_skills = :w_skills,
                        weight_extracurricular = :w_extra,
                        weight_experience = :w_exp
                    WHERE scholarship_ID = :id
                """),
                params
            )
            connection.commit()
            return {"status": "Success", "message": "Scholarship updated successfully!"}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))