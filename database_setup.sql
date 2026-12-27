CREATE DATABASE IF NOT EXISTS compass_db;
USE compass_db;

CREATE TABLE STUDENT (
    student_ID INT AUTO_INCREMENT PRIMARY KEY,
    student_name VARCHAR(255) NOT NULL,
    student_number VARCHAR(50) NULL UNIQUE,
    university VARCHAR(255),
    email VARCHAR(255) NULL UNIQUE,
    password_hash VARCHAR(255),
    academic_record TEXT,
    financial_information TEXT,
    cgpa DECIMAL(3, 2),
    household_income DECIMAL(10, 2),
    skills TEXT,
    extracurricular TEXT,
    experience TEXT
);

CREATE TABLE SPONSORS (
    sponsor_ID INT AUTO_INCREMENT PRIMARY KEY,
    company_name VARCHAR(255) NOT NULL,
    contact_info VARCHAR(255),
    sponsor_activity TEXT,
    email VARCHAR(255) NULL UNIQUE,
    password_hash VARCHAR(255),
    logo_url VARCHAR(500) NULL
);

CREATE TABLE SCHOLARSHIP (
    scholarship_ID INT AUTO_INCREMENT PRIMARY KEY,
    sponsor_ID INT,
    fund_amount DECIMAL(10, 2),
    eligibility_criteria TEXT,
    scholarship_requirements TEXT,
    title VARCHAR(255),
    deadline DATE NULL,
    min_cgpa DECIMAL(3, 2) NULL,
    max_household_income DECIMAL(10, 2) NULL,
    weight_academic DECIMAL(3, 2) DEFAULT 0.25,
    weight_skills DECIMAL(3, 2) DEFAULT 0.25,
    weight_extracurricular DECIMAL(3, 2) DEFAULT 0.25,
    weight_experience DECIMAL(3, 2) DEFAULT 0.25,
    FOREIGN KEY (sponsor_ID) REFERENCES SPONSORS(sponsor_ID) ON DELETE CASCADE
);

CREATE TABLE MATCHMAKING (
    match_ID INT AUTO_INCREMENT PRIMARY KEY,
    student_ID INT NOT NULL,
    scholarship_ID INT NOT NULL,
    TF_IDF_score DECIMAL(5, 4),
    ranked_position INT,
    UNIQUE (student_ID, scholarship_ID),
    FOREIGN KEY (student_ID) REFERENCES STUDENT(student_ID) ON DELETE CASCADE,
    FOREIGN KEY (scholarship_ID) REFERENCES SCHOLARSHIP(scholarship_ID) ON DELETE CASCADE
);

CREATE TABLE APPLICATION (
    application_ID INT AUTO_INCREMENT PRIMARY KEY,
    student_ID INT NOT NULL,
    scholarship_ID INT NOT NULL,
    submission_date DATETIME,
    document_checklist_status VARCHAR(50),
    tracking_status VARCHAR(50) DEFAULT 'Pending',
    FOREIGN KEY (student_ID) REFERENCES STUDENT(student_ID) ON DELETE CASCADE,
    FOREIGN KEY (scholarship_ID) REFERENCES SCHOLARSHIP(scholarship_ID) ON DELETE CASCADE
);