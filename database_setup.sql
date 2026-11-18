CREATE DATABASE compass_db;
USE compass_db;

CREATE TABLE STUDENT (
    student_ID INT AUTO_INCREMENT PRIMARY KEY,
    student_name VARCHAR(255) NOT NULL,
    academic_record TEXT,
    financial_information TEXT
);

CREATE TABLE SPONSORS (
    sponsor_ID INT AUTO_INCREMENT PRIMARY KEY,
    company_name VARCHAR(255) NOT NULL,
    contact_info VARCHAR(255),
    sponsor_activity TEXT
);

CREATE TABLE SCHOLARSHIP (
    scholarship_ID INT AUTO_INCREMENT PRIMARY KEY,
    sponsor_ID INT,
    fund_amount DECIMAL(10, 2),
    eligibility_criteria TEXT,
    scholarship_requirements TEXT,
    FOREIGN KEY (sponsor_ID) REFERENCES SPONSORS(sponsor_ID) ON DELETE CASCADE
);

CREATE TABLE APPLICATION (
    application_ID INT AUTO_INCREMENT PRIMARY KEY,
    student_ID INT,
    scholarship_ID INT,
    submission_date DATE,
    document_checklist_status VARCHAR(50),
    tracking_status VARCHAR(50),
    FOREIGN KEY (student_ID) REFERENCES STUDENT(student_ID) ON DELETE CASCADE,
    FOREIGN KEY (scholarship_ID) REFERENCES SCHOLARSHIP(scholarship_ID) ON DELETE CASCADE
);

CREATE TABLE MATCHMAKING (
    match_ID INT AUTO_INCREMENT PRIMARY KEY,
    student_ID INT,
    scholarship_ID INT,
    TF_IDF_score DECIMAL(5, 4),
    ranked_position INT,
    FOREIGN KEY (student_ID) REFERENCES STUDENT(student_ID) ON DELETE CASCADE,
    FOREIGN KEY (scholarship_ID) REFERENCES SCHOLARSHIP(scholarship_ID) ON DELETE CASCADE
);