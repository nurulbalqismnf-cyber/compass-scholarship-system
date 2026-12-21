USE compass_db;

INSERT INTO STUDENT (student_name, academic_record, financial_information, cgpa, household_income, skills, extracurricular, experience) VALUES
('Ilviana Insyirah', 'Strong results in software engineering and database', 'B40 household', 3.85, 2800, 'Python, Java, machine learning', 'Mentor in coding club', 'Web developer intern'),
('Ayyash Izzat', 'Good grades in computer science', 'B40 household', 3.55, 4200, 'Python, SQL', 'Voluteer tutor', 'Research assistant on data analysis');

DELETE FROM APPLICATION WHERE scholarship_ID = 1;

INSERT INTO APPLICATION (student_ID, scholarship_ID, submission_date, tracking_status)
SELECT student_ID, 1, NOW(), 'Submitted' FROM STUDENT
WHERE student_name IN ('Fara Aulia', 'Ilviana Insyirah', 'Ayyash Izzat');