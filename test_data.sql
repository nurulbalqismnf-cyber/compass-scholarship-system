USE compass_db:

INSERT INTO SPONSORS (company_name, contact_info, sponsor_activity) VALUES
('TechFuture Foundation', 'info@techfuture.my', 'Supports students in technology and engineering'),
('Bright Minds Trust', 'hello@brightminds.my', 'Suppports students with low-income backgrounds');

INSERT INTO STUDENT (student_name, academic_record, financial_information, cgpa, household_income, skills, extracurricular, experience) VALUES
('Fara Aulia', 'Dean's list, strong in algorithm and data structures', 'B40 household', 3.70, 3000, 'Python, machine learning, Flutter', ''Led university coding club, organised hackathon', 'Software intern building mobile apps'),
('Uwais Danial', 'Average grades in business studies', 'M40 household', 2.90, 7500, 'Excel, public speaking', 'Treasurer of debate society', 'Part-time retail assistant');

INSERT INTO SCHOLARSHIP (sponsor_ID, fund_amount, eligibility_criteria, scholarship_requirements, min_cgpa, max_household_income, weight_academic, weight_skills, weight_extracurricular, weight_experience) VALUES
(1, 20000, 'Computer science and technology students with strong programming skills', 'Software projects, machine learning, Python experience', 3.50, 5000, 0.20, 0.50, 0.10, 0.20),
(2, 10000, 'Students with leadership potential and community involvement', 'Led clubs, organised events, volunteer experience', 3.00, 6000, 0.10, 0.10, 0.60, 0.20),
(1, 15000, 'Open to all students with excellent academic results', 'Outstanding academic achievement', 3.80, NULL, 0.70, 0.10, 0.10, 0.10);