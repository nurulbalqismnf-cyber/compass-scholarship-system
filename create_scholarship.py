@app.post("/scholarships")
def create_scholarship(scholarship: Scholarship):
    try: 
        params = scholarship_params(scholarship)
        with engine.connect() as connection:
            result = connection.execute(
                text("""
                    INSERT INTO SCHOLARSHIP
                    (sponsor_ID, fund_amount, eligibility_criteria, scholarship_requirements, min_cgpa, max_household_income,
                    weight_academic, weight_skills,  weight_extracurricular, weight_experience)
                    VALUES
                    (:sponsor_ID, :fund_amount, :eligibility, :requirements, :min_cgpa, :max_income,
                    :w_acad, :w_skills, :w_extra, :w_exp)
                """),
                params
            )
            connection.commit()
            return {
                "status" : "Success",
                "message" : "Scholarship created successfully.",
                "scholarship_ID" : result.lastrowid
            }

    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code = 500, detail = str(e))