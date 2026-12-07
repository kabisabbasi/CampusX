/* ============================================================
   University Academic and Student Management System (UASMS)
   Script 3: sample data (small set of records)
   DBMS: Microsoft SQL Server (T-SQL), run in SSMS
   Authors: Kabis Jamil (01-134251-028), Fahad Ahmed (01-134251-019)

   HOW TO RUN: run the database script first (it creates the empty
   tables), then run this script ONCE. Run it on empty tables: IDs
   are numbered automatically and the INSERT statements below rely
   on that order. If tables already contain rows, drop the database
   and recreate it first.
   ============================================================ */

USE uasms;
GO

CREATE DATABASE UASMS;
GO
USE UASMS;
GO
 
CREATE TABLE RegulatoryBody (
    body_id        INT IDENTITY(1,1) PRIMARY KEY,
    body_name      VARCHAR(100) NOT NULL UNIQUE,
    abbreviation   VARCHAR(20) NOT NULL,
    body_type      VARCHAR(30) NOT NULL
);
 
CREATE TABLE University (
    university_id          INT IDENTITY(1,1) PRIMARY KEY,
    university_name        VARCHAR(100) NOT NULL UNIQUE,
    sector                 VARCHAR(10) NOT NULL CHECK (sector IN ('Public','Private')),
    charter_reference      VARCHAR(100) NULL,
    charter_year           INT NULL,
    hec_category           VARCHAR(10) NULL,
    hec_recognition_status VARCHAR(20) NOT NULL CHECK (hec_recognition_status IN ('Recognized','Pending','Not Recognized')),
    hec_noc_status         VARCHAR(20) NOT NULL CHECK (hec_noc_status IN ('Granted','Pending','Not Required')),
    body_id                INT NOT NULL FOREIGN KEY REFERENCES RegulatoryBody(body_id)
);
 
CREATE TABLE Department (
    dept_id          INT IDENTITY(1,1) PRIMARY KEY,
    dept_name        VARCHAR(100) NOT NULL UNIQUE,
    office_location  VARCHAR(100) NULL,
    head_since       DATE NULL,
    head_faculty_id  INT NULL,             
    university_id    INT NOT NULL FOREIGN KEY REFERENCES University(university_id)
);
 
CREATE TABLE Program (
    program_id                INT IDENTITY(1,1) PRIMARY KEY,
    program_name              VARCHAR(100) NOT NULL UNIQUE,
    program_level             VARCHAR(10) NOT NULL CHECK (program_level IN ('BS','MS','PhD')),
    duration_years            INT NOT NULL CHECK (duration_years > 0),
    min_credit_hours          INT NOT NULL CHECK (min_credit_hours > 0),
    fyp_required              BIT NOT NULL DEFAULT 0,
    thesis_required           BIT NOT NULL DEFAULT 0,
    thesis_credits            INT NULL CHECK (thesis_credits >= 0),
    accreditation_status      VARCHAR(20) NOT NULL CHECK (accreditation_status IN ('Accredited','Provisional','Not Accredited')),
    accreditation_expiry_date DATE NULL,
    dept_id                   INT NOT NULL FOREIGN KEY REFERENCES Department(dept_id),
    body_id                   INT NOT NULL FOREIGN KEY REFERENCES RegulatoryBody(body_id)
);
 
CREATE TABLE Faculty (
    faculty_id                 INT IDENTITY(1,1) PRIMARY KEY,
    first_name                 VARCHAR(50) NOT NULL,
    last_name                  VARCHAR(50) NOT NULL,
    email                      VARCHAR(100) NOT NULL UNIQUE,
    phone                      VARCHAR(20) NULL,
    cnic                       VARCHAR(15) NOT NULL UNIQUE,
    hire_date                  DATE NULL,
    hec_supervisor_ref_no      VARCHAR(30) NULL,
    hec_supervisor_valid_until DATE NULL,
    hec_supervisor_discipline  VARCHAR(100) NULL,
    orcid_id                   VARCHAR(19) NULL,
    dept_id                    INT NOT NULL FOREIGN KEY REFERENCES Department(dept_id)
);
 
CREATE TABLE FullTimeFaculty (
    faculty_id      INT NOT NULL,
    monthly_salary  DECIMAL(10,2) NOT NULL CHECK (monthly_salary > 0),
    designation     VARCHAR(50) NOT NULL,
    PRIMARY KEY (faculty_id),
    FOREIGN KEY (faculty_id) REFERENCES Faculty(faculty_id)
);
 
CREATE TABLE VisitingFaculty (
    faculty_id           INT NOT NULL,
    contract_start_date  DATE NOT NULL,
    contract_end_date    DATE NOT NULL,
    hourly_rate          DECIMAL(8,2) NOT NULL CHECK (hourly_rate > 0),
    PRIMARY KEY (faculty_id),
    FOREIGN KEY (faculty_id) REFERENCES Faculty(faculty_id),
    CHECK (contract_end_date >= contract_start_date)
);
 
CREATE TABLE Course (
    course_id                INT IDENTITY(1,1) PRIMARY KEY,
    course_code              VARCHAR(10) NOT NULL UNIQUE,
    course_title             VARCHAR(100) NOT NULL,
    credit_hours             INT NOT NULL CHECK (credit_hours BETWEEN 1 AND 4),
    course_level             VARCHAR(15) NOT NULL CHECK (course_level IN ('Undergraduate','Postgraduate')),
    description              VARCHAR(255) NULL,
    hec_core_course          BIT NOT NULL DEFAULT 0,
    curriculum_revision_year INT NULL,
    body_id                  INT NULL FOREIGN KEY REFERENCES RegulatoryBody(body_id)   -- body that prescribes the course (optional)
);
 
CREATE TABLE ProgramCourse (
    program_id            INT NOT NULL,
    course_id             INT NOT NULL,
    recommended_semester  INT NOT NULL CHECK (recommended_semester BETWEEN 1 AND 8),
    PRIMARY KEY (program_id, course_id),
    FOREIGN KEY (program_id) REFERENCES Program(program_id),
    FOREIGN KEY (course_id)  REFERENCES Course(course_id)
);
 
CREATE TABLE CoursePrerequisite (
    course_id         INT NOT NULL,
    prereq_course_id  INT NOT NULL,
    relation_type     VARCHAR(15) NOT NULL CHECK (relation_type IN ('Prerequisite','Corequisite')),
    min_grade         VARCHAR(2) NULL,
    PRIMARY KEY (course_id, prereq_course_id),
    FOREIGN KEY (course_id)        REFERENCES Course(course_id),
    FOREIGN KEY (prereq_course_id) REFERENCES Course(course_id),
    CHECK (course_id <> prereq_course_id)
);
 
CREATE TABLE Semester (
    semester_id       INT IDENTITY(1,1) PRIMARY KEY,
    semester_name     VARCHAR(30) NOT NULL UNIQUE,
    academic_year     VARCHAR(9) NOT NULL,
    start_date        DATE NOT NULL,
    end_date          DATE NOT NULL,
    max_credit_hours  INT NOT NULL CHECK (max_credit_hours > 0),
    CHECK (end_date >= start_date)
);
 
CREATE TABLE Venue (
    venue_id     INT IDENTITY(1,1) PRIMARY KEY,
    building     VARCHAR(50) NOT NULL,
    room_number  VARCHAR(10) NOT NULL,
    venue_type   VARCHAR(20) NOT NULL CHECK (venue_type IN ('Classroom','Lab','Seminar Hall','Auditorium','Ground')),
    capacity     INT NOT NULL CHECK (capacity > 0),
    UNIQUE (building, room_number)
);
 
CREATE TABLE CourseOffering (
    offering_id  INT IDENTITY(1,1) PRIMARY KEY,
    course_id    INT NOT NULL FOREIGN KEY REFERENCES Course(course_id),
    faculty_id   INT NOT NULL FOREIGN KEY REFERENCES Faculty(faculty_id),
    semester_id  INT NOT NULL FOREIGN KEY REFERENCES Semester(semester_id),
    section      CHAR(1) NOT NULL,
    capacity     INT NOT NULL CHECK (capacity > 0),
    UNIQUE (course_id, semester_id, section)
);
 
CREATE TABLE ClassSchedule (
    offering_id  INT NOT NULL,
    day_of_week  VARCHAR(3) NOT NULL CHECK (day_of_week IN ('Mon','Tue','Wed','Thu','Fri','Sat')),
    start_time   TIME NOT NULL,
    end_time     TIME NOT NULL,
    venue_id     INT NOT NULL,
    PRIMARY KEY (offering_id, day_of_week, start_time),
    FOREIGN KEY (offering_id) REFERENCES CourseOffering(offering_id) ON DELETE CASCADE,
    FOREIGN KEY (venue_id) REFERENCES Venue(venue_id),
    CHECK (end_time > start_time),
    UNIQUE (venue_id, day_of_week, start_time)       
);
 
CREATE TABLE GradeScale (
    grade_id            INT IDENTITY(1,1) PRIMARY KEY,
    grade_letter        VARCHAR(2) NOT NULL,
    minimum_percentage  DECIMAL(5,2) NOT NULL CHECK (minimum_percentage >= 0),
    maximum_percentage  DECIMAL(5,2) NOT NULL CHECK (maximum_percentage <= 100),
    grade_points        DECIMAL(3,2) NOT NULL CHECK (grade_points BETWEEN 0 AND 4),
    effective_from      DATE NOT NULL,
    effective_to        DATE NULL,
    CHECK (minimum_percentage <= maximum_percentage),
    UNIQUE (grade_letter, effective_from)
);
 
CREATE TABLE Student (
    student_id                 INT IDENTITY(1,1) PRIMARY KEY,
    first_name                 VARCHAR(50) NOT NULL,
    last_name                  VARCHAR(50) NOT NULL,
    email                      VARCHAR(100) NOT NULL UNIQUE,
    date_of_birth              DATE NOT NULL,
    gender                     CHAR(1) NULL CHECK (gender IN ('M','F')),
    cnic                       VARCHAR(15) NOT NULL UNIQUE,
    admission_date             DATE NOT NULL,
    status                     VARCHAR(15) NOT NULL DEFAULT 'Active' CHECK (status IN ('Active','Graduated','Suspended','Withdrawn')),
    hec_attestation_ticket_no  VARCHAR(30) NULL,
    program_id                 INT NOT NULL FOREIGN KEY REFERENCES Program(program_id)
);
 
CREATE TABLE StudentPhone (
    student_id    INT NOT NULL,
    phone_number  VARCHAR(20) NOT NULL,
    PRIMARY KEY (student_id, phone_number),
    FOREIGN KEY (student_id) REFERENCES Student(student_id) ON DELETE CASCADE
);
 
CREATE TABLE FinalYearProject (
    project_id      INT IDENTITY(1,1) PRIMARY KEY,
    title           VARCHAR(150) NOT NULL,
    start_date      DATE NOT NULL,
    project_status  VARCHAR(15) NOT NULL CHECK (project_status IN ('Proposed','In Progress','Completed')),
    supervisor_id   INT NOT NULL FOREIGN KEY REFERENCES Faculty(faculty_id)
);
 
CREATE TABLE UndergraduateStudent (
    student_id        INT NOT NULL,
    entry_test_score  DECIMAL(5,2) NULL CHECK (entry_test_score BETWEEN 0 AND 100),
    merit_aggregate   DECIMAL(5,2) NULL CHECK (merit_aggregate BETWEEN 0 AND 100),
    admission_quota   VARCHAR(20) NOT NULL CHECK (admission_quota IN ('Open Merit','Self-Finance','Reserved')),
    advisor_id        INT NOT NULL FOREIGN KEY REFERENCES Faculty(faculty_id),
    project_id        INT NULL FOREIGN KEY REFERENCES FinalYearProject(project_id),
    PRIMARY KEY (student_id),
    FOREIGN KEY (student_id) REFERENCES Student(student_id)
);
 
CREATE TABLE PostgraduateStudent (
    student_id            INT NOT NULL,
    previous_degree       VARCHAR(100) NULL,
    previous_institution  VARCHAR(100) NULL,
    research_area         VARCHAR(100) NULL,
    degree_track          VARCHAR(15) NOT NULL CHECK (degree_track IN ('Thesis','Coursework')),
    supervisor_id         INT NOT NULL FOREIGN KEY REFERENCES Faculty(faculty_id),
    PRIMARY KEY (student_id),
    FOREIGN KEY (student_id) REFERENCES Student(student_id)
);
 
CREATE TABLE Enrollment (
    enrollment_id      INT IDENTITY(1,1) PRIMARY KEY,
    student_id         INT NOT NULL FOREIGN KEY REFERENCES Student(student_id),
    offering_id        INT NOT NULL FOREIGN KEY REFERENCES CourseOffering(offering_id),
    grade_id           INT NULL FOREIGN KEY REFERENCES GradeScale(grade_id),      -- final grade, empty until assigned
    enrollment_date    DATE NOT NULL DEFAULT GETDATE(),
    enrollment_status  VARCHAR(10) NOT NULL DEFAULT 'Enrolled'
                       CHECK (enrollment_status IN ('Enrolled','Dropped','Completed')),
    attempt_no         INT NOT NULL DEFAULT 1 CHECK (attempt_no >= 1),
    enrollment_type    VARCHAR(15) NOT NULL DEFAULT 'Regular' CHECK (enrollment_type IN ('Regular','Repeat','Improvement')),
    UNIQUE (student_id, offering_id)                    
);
 
CREATE TABLE Assessment (
    assessment_id    INT IDENTITY(1,1) PRIMARY KEY,
    offering_id      INT NOT NULL FOREIGN KEY REFERENCES CourseOffering(offering_id),
    assessment_name  VARCHAR(50) NOT NULL,
    assessment_type  VARCHAR(20) NOT NULL CHECK (assessment_type IN ('Assignment','Quiz','Midterm','Final','Project')),
    total_marks      DECIMAL(5,2) NOT NULL CHECK (total_marks > 0),
    weightage        DECIMAL(5,2) NOT NULL CHECK (weightage BETWEEN 0 AND 100)
);
 
CREATE TABLE AssessmentResult (
    result_id       INT IDENTITY(1,1) PRIMARY KEY,
    enrollment_id   INT NOT NULL FOREIGN KEY REFERENCES Enrollment(enrollment_id),
    assessment_id   INT NOT NULL FOREIGN KEY REFERENCES Assessment(assessment_id),
    obtained_marks  DECIMAL(5,2) NOT NULL CHECK (obtained_marks >= 0),
    remarks         VARCHAR(100) NULL,
    UNIQUE (enrollment_id, assessment_id)
);
 
CREATE TABLE AssessmentResultLog (
    log_id      INT IDENTITY(1,1) PRIMARY KEY,
    result_id   INT NOT NULL FOREIGN KEY REFERENCES AssessmentResult(result_id),
    old_marks   DECIMAL(5,2) NOT NULL,
    new_marks   DECIMAL(5,2) NOT NULL,
    changed_on  DATETIME NOT NULL DEFAULT GETDATE(),
    changed_by  VARCHAR(50) NOT NULL
);
 
CREATE TABLE Thesis (
    thesis_id              INT IDENTITY(1,1) PRIMARY KEY,
    student_id             INT NOT NULL UNIQUE FOREIGN KEY REFERENCES PostgraduateStudent(student_id),
    title                  VARCHAR(200) NOT NULL,
    similarity_percent     DECIMAL(5,2) NULL CHECK (similarity_percent BETWEEN 0 AND 100),
    thesis_status          VARCHAR(15) NOT NULL CHECK (thesis_status IN ('Proposal','In Progress','Submitted','Defended')),
    defense_date           DATE NULL,
    internal_examiner_id   INT NULL FOREIGN KEY REFERENCES Faculty(faculty_id),
    external_examiner_name VARCHAR(100) NULL
);
 
CREATE TABLE Society (
    society_id      INT IDENTITY(1,1) PRIMARY KEY,
    society_name    VARCHAR(100) NOT NULL UNIQUE,
    category        VARCHAR(30) NOT NULL,
    founded_date    DATE NULL,
    society_status  VARCHAR(10) NOT NULL DEFAULT 'Active' CHECK (society_status IN ('Active','Inactive')),
    advisor_id      INT NOT NULL FOREIGN KEY REFERENCES Faculty(faculty_id)
);
 
CREATE TABLE Event (
    event_id        INT IDENTITY(1,1) PRIMARY KEY,
    title           VARCHAR(150) NOT NULL,
    event_type      VARCHAR(30) NOT NULL,
    start_datetime  DATETIME NOT NULL,
    end_datetime    DATETIME NOT NULL,
    budget          DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (budget >= 0),
    society_id      INT NOT NULL FOREIGN KEY REFERENCES Society(society_id),
    venue_id        INT NOT NULL FOREIGN KEY REFERENCES Venue(venue_id),
    CHECK (end_datetime >= start_datetime)
);
 
CREATE TABLE SocietyMembership (
    society_id   INT NOT NULL,
    student_id   INT NOT NULL,
    member_role  VARCHAR(20) NOT NULL DEFAULT 'Member'
                 CHECK (member_role IN ('Member','President','Vice President','Secretary','Treasurer')),
    join_date    DATE NOT NULL,
    PRIMARY KEY (society_id, student_id),
    FOREIGN KEY (society_id) REFERENCES Society(society_id),
    FOREIGN KEY (student_id) REFERENCES Student(student_id)
);
 
CREATE TABLE Scholarship (
    scholarship_id    INT IDENTITY(1,1) PRIMARY KEY,
    scholarship_name  VARCHAR(100) NOT NULL UNIQUE,
    funding_source    VARCHAR(100) NOT NULL,
    coverage_percent  DECIMAL(5,2) NOT NULL CHECK (coverage_percent BETWEEN 0 AND 100),
    criteria          VARCHAR(255) NULL,
    body_id           INT NOT NULL FOREIGN KEY REFERENCES RegulatoryBody(body_id)
);
 
CREATE TABLE ScholarshipAward (
    student_id      INT NOT NULL,
    scholarship_id  INT NOT NULL,
    semester_id     INT NOT NULL,
    amount          DECIMAL(10,2) NOT NULL CHECK (amount >= 0),
    award_status    VARCHAR(15) NOT NULL CHECK (award_status IN ('Awarded','Withdrawn','Completed')),
    PRIMARY KEY (student_id, scholarship_id, semester_id),
    FOREIGN KEY (student_id)     REFERENCES Student(student_id),
    FOREIGN KEY (scholarship_id) REFERENCES Scholarship(scholarship_id),
    FOREIGN KEY (semester_id)    REFERENCES Semester(semester_id)
);
 
ALTER TABLE Department
    ADD FOREIGN KEY (head_faculty_id) REFERENCES Faculty(faculty_id);
GO


INSERT INTO RegulatoryBody (body_name, abbreviation, body_type) VALUES
('Higher Education Commission',                         'HEC',   'Regulator'),
('National Computing Education Accreditation Council',  'NCEAC', 'Accreditation Council'),
('Pakistan Engineering Council',                        'PEC',   'Accreditation Council');

INSERT INTO University (university_name, sector, charter_reference, charter_year, hec_category, hec_recognition_status, hec_noc_status, body_id) VALUES
('Bahria University', 'Public', 'Federal Charter', 2000, 'W4', 'Recognized', 'Granted', 1);

INSERT INTO Department (dept_name, office_location, university_id) VALUES
('Computer Science',       'Block A, Floor 2', 1),
('Software Engineering',   'Block A, Floor 3', 1),
('Electrical Engineering', 'Block C, Floor 1', 1);

-- (name, level, years, min credit hours, fyp, thesis, thesis credits, accreditation, expiry, dept, body)
INSERT INTO Program (program_name, program_level, duration_years, min_credit_hours, fyp_required, thesis_required, thesis_credits, accreditation_status, accreditation_expiry_date, dept_id, body_id) VALUES
('BS Computer Science',       'BS', 4, 133, 1, 0, NULL, 'Accredited',  '2028-06-30', 1, 2),
('MS Computer Science',       'MS', 2,  30, 0, 1, 6,    'Accredited',  '2028-06-30', 1, 1),
('BS Software Engineering',   'BS', 4, 133, 1, 0, NULL, 'Accredited',  '2027-12-31', 2, 2),
('BS Electrical Engineering', 'BS', 4, 136, 1, 0, NULL, 'Provisional', '2027-06-30', 3, 3);

INSERT INTO Faculty (first_name, last_name, email, phone, cnic, hire_date, hec_supervisor_ref_no, hec_supervisor_valid_until, hec_supervisor_discipline, orcid_id, dept_id) VALUES
('Ahmed',  'Raza',     'ahmed.raza@bahria.edu.pk',    '0300-1111111', '42101-1234567-1', '2015-08-15', 'HEC-SUP-2019-0412', '2027-12-31', 'Computer Science',      '0000-0002-1825-0097', 1),
('Sana',   'Malik',    'sana.malik@bahria.edu.pk',    '0301-2222222', '42101-2345678-2', '2012-02-01', 'HEC-SUP-2018-0231', '2026-06-30', 'Data Science',          '0000-0001-5109-3700', 1),
('Bilal',  'Hussain',  'bilal.hussain@bahria.edu.pk', '0302-3333333', '42201-3456789-3', '2018-09-10', 'HEC-SUP-2021-0877', '2028-12-31', 'Software Engineering',  NULL,                  2),
('Hira',   'Farooq',   'hira.farooq@bahria.edu.pk',   '0303-4444444', '42301-4567890-4', '2020-01-20', NULL,                NULL,         NULL,                    NULL,                  3),
('Usman',  'Tariq',    'usman.tariq@mail.com',        '0304-5555555', '35202-5678901-5', '2025-09-01', NULL,                NULL,         NULL,                    NULL,                  1),
('Ayesha', 'Siddiqui', 'ayesha.siddiqui@mail.com',    '0305-6666666', '35202-6789012-6', '2026-02-01', NULL,                NULL,         NULL,                    NULL,                  2);

INSERT INTO FullTimeFaculty (faculty_id, monthly_salary, designation) VALUES
(1, 220000.00, 'Associate Professor'),
(2, 300000.00, 'Professor'),
(3, 180000.00, 'Assistant Professor'),
(4, 120000.00, 'Lecturer');

INSERT INTO VisitingFaculty (faculty_id, contract_start_date, contract_end_date, hourly_rate) VALUES
(5, '2025-09-01', '2026-12-31', 3500.00),
(6, '2026-02-01', '2026-12-31', 3000.00);

-- Department heads (now that faculty exist)
UPDATE Department SET head_faculty_id = 2, head_since = '2022-01-01' WHERE dept_id = 1;
UPDATE Department SET head_faculty_id = 3, head_since = '2023-08-01' WHERE dept_id = 2;
UPDATE Department SET head_faculty_id = 4, head_since = '2024-01-01' WHERE dept_id = 3;

-- (code, title, credits, level, description, hec core, revision year, body)
INSERT INTO Course (course_code, course_title, credit_hours, course_level, description, hec_core_course, curriculum_revision_year, body_id) VALUES
('CS101', 'Programming Fundamentals',         4, 'Undergraduate', 'Introduction to programming using C++',            1, 2023, 2),
('CS102', 'Object Oriented Programming',      3, 'Undergraduate', 'Classes, objects, inheritance and polymorphism',   0, 2023, 2),
('CS201', 'Data Structures',                  3, 'Undergraduate', 'Lists, stacks, queues, trees and graphs',          0, 2023, 2),
('CS301', 'Database Management Systems',      3, 'Undergraduate', 'Relational model, SQL, design and transactions',   0, 2023, 2),
('SE301', 'Software Engineering',             3, 'Undergraduate', 'Software processes, requirements and design',      0, 2022, 2),
('MT101', 'Calculus and Analytical Geometry', 3, 'Undergraduate', 'Limits, derivatives and integrals',                1, 2021, 1),
('EE101', 'Circuit Analysis',                 3, 'Undergraduate', 'Basic electrical circuits and laws',               0, 2022, 3),
('CS220', 'Discrete Structures',              3, 'Undergraduate', 'Logic, sets, relations and graphs',                0, 2023, 2);

INSERT INTO ProgramCourse (program_id, course_id, recommended_semester) VALUES
(1,1,1),(1,6,1),(1,2,2),(1,8,3),(1,3,3),(1,4,5),
(2,4,1),
(3,1,1),(3,2,2),(3,5,5),
(4,6,1),(4,7,1);

INSERT INTO CoursePrerequisite (course_id, prereq_course_id, relation_type, min_grade) VALUES
(2,1,'Prerequisite','D'),(3,2,'Prerequisite','C'),(4,3,'Prerequisite','C'),
(5,2,'Prerequisite','C'),(8,1,'Prerequisite','D');

INSERT INTO Semester (semester_name, academic_year, start_date, end_date, max_credit_hours) VALUES
('Fall 2025',   '2025-2026', '2025-09-01', '2025-12-20', 18),
('Spring 2026', '2025-2026', '2026-02-02', '2026-06-12', 18),
('Fall 2026',   '2026-2027', '2026-09-07', '2026-12-25', 18);

INSERT INTO Venue (building, room_number, venue_type, capacity) VALUES
('Block A',   'A-101', 'Classroom',    60),
('Block A',   'A-102', 'Classroom',    40),
('Block B',   'B-201', 'Classroom',    50),
('Lab Block', 'L-01',  'Lab',          30),
('Main Hall', 'AUD-1', 'Auditorium',  400),
('Block C',   'SH-1',  'Seminar Hall',120);

-- (course, faculty, semester, section, capacity)
INSERT INTO CourseOffering (course_id, faculty_id, semester_id, section, capacity) VALUES
(1, 1, 1, 'A', 40),   -- offering 1: CS101, Fall 2025
(6, 5, 1, 'A', 40),   -- offering 2: MT101, Fall 2025
(7, 4, 1, 'A', 30),   -- offering 3: EE101, Fall 2025
(2, 2, 2, 'A', 40),   -- offering 4: CS102, Spring 2026
(3, 1, 3, 'A', 35),   -- offering 5: CS201, Fall 2026
(5, 3, 3, 'A', 35),   -- offering 6: SE301, Fall 2026
(4, 2, 3, 'A', 30);   -- offering 7: CS301, Fall 2026

INSERT INTO ClassSchedule (offering_id, day_of_week, start_time, end_time, venue_id) VALUES
(1,'Mon','09:00','10:30',1),(1,'Wed','09:00','10:30',1),
(2,'Tue','11:00','12:30',2),
(3,'Thu','09:00','10:30',3),
(4,'Mon','11:00','12:30',2),(4,'Wed','11:00','12:30',2),
(5,'Tue','09:00','10:30',1),
(6,'Thu','11:00','12:30',3),
(7,'Fri','09:00','10:30',3);

-- Grade scale (grade_id 1 to 9 in this order)
INSERT INTO GradeScale (grade_letter, minimum_percentage, maximum_percentage, grade_points, effective_from, effective_to) VALUES
('A',  85.00,100.00,4.00,'2020-01-01',NULL),('A-', 80.00, 84.99,3.67,'2020-01-01',NULL),
('B+', 75.00, 79.99,3.33,'2020-01-01',NULL),('B',  70.00, 74.99,3.00,'2020-01-01',NULL),
('B-', 65.00, 69.99,2.67,'2020-01-01',NULL),('C+', 60.00, 64.99,2.33,'2020-01-01',NULL),
('C',  55.00, 59.99,2.00,'2020-01-01',NULL),('D',  50.00, 54.99,1.00,'2020-01-01',NULL),
('F',   0.00, 49.99,0.00,'2020-01-01',NULL);

-- Student columns match the actual Student table (domicile is not a column in the schema).
INSERT INTO Student (first_name, last_name, email, date_of_birth, gender, cnic, admission_date, status, hec_attestation_ticket_no, program_id) VALUES
('Ali',     'Khan',    'ali.khan@student.bahria.edu.pk',      '2005-03-14', 'M', '42101-1100001-1', '2025-09-01', 'Active', NULL, 1),
('Fatima',  'Noor',    'fatima.noor@student.bahria.edu.pk',   '2005-07-22', 'F', '42101-1100002-2', '2025-09-01', 'Active', NULL, 1),
('Hassan',  'Ahmed',   'hassan.ahmed@student.bahria.edu.pk',  '2004-11-05', 'M', '42101-1100003-3', '2025-09-01', 'Active', NULL, 1),
('Zainab',  'Ali',     'zainab.ali@student.bahria.edu.pk',    '2005-01-30', 'F', '42101-1100004-4', '2025-09-01', 'Active', NULL, 1),
('Omar',    'Farooq',  'omar.farooq@student.bahria.edu.pk',   '1999-06-18', 'M', '35202-1100005-5', '2025-09-01', 'Active', NULL, 2),
('Maryam',  'Shah',    'maryam.shah@student.bahria.edu.pk',   '2005-09-09', 'F', '42101-1100006-6', '2025-09-01', 'Active', NULL, 3),
('Daniyal', 'Sheikh',  'daniyal.sheikh@student.bahria.edu.pk','2005-04-17', 'M', '35202-1100007-7', '2025-09-01', 'Active', NULL, 3),
('Hamza',   'Iqbal',   'hamza.iqbal@student.bahria.edu.pk',   '2004-12-25', 'M', '42101-1100008-8', '2025-09-01', 'Active', NULL, 3),
('Sara',    'Javed',   'sara.javed@student.bahria.edu.pk',    '2005-02-11', 'F', '61101-1100009-9', '2025-09-01', 'Active', NULL, 4),
('Taha',    'Qureshi', 'taha.qureshi@student.bahria.edu.pk',  '2005-08-03', 'M', '42101-1100010-0', '2025-09-01', 'Active', NULL, 4),
('Imran',   'Saeed',   'imran.saeed@student.bahria.edu.pk',   '2003-05-20', 'M', '42101-1100011-1', '2022-09-01', 'Active', NULL, 1),
('Noor',    'Fatima',  'noor.fatima@student.bahria.edu.pk',   '2003-10-02', 'F', '42101-1100012-2', '2022-09-01', 'Active', NULL, 1),
('Rayyan',  'Malik',   'rayyan.malik@student.bahria.edu.pk',  '2003-02-14', 'M', '35202-1100013-3', '2022-09-01', 'Active', NULL, 3);

INSERT INTO StudentPhone (student_id, phone_number) VALUES
(1,'0311-1000001'),(1,'0321-1000002'),(2,'0312-1000003'),(3,'0313-1000004'),
(4,'0314-1000005'),(5,'0315-1000006'),(5,'0345-1000007'),(6,'0316-1000008'),
(7,'0317-1000009'),(8,'0318-1000010'),(9,'0319-1000011'),(10,'0322-1000012'),
(11,'0323-1000013'),(12,'0324-1000014'),(13,'0325-1000015');

INSERT INTO FinalYearProject (title, start_date, project_status, supervisor_id) VALUES
('Smart Campus Attendance System', '2025-09-15', 'In Progress', 1),
('Automated Code Review Tool',     '2025-09-15', 'In Progress', 3);

-- (student, entry test, merit aggregate, quota, advisor, project)
INSERT INTO UndergraduateStudent (student_id, entry_test_score, merit_aggregate, admission_quota, advisor_id, project_id) VALUES
(1,  82.50, 84.10, 'Open Merit',   1, NULL),
(2,  90.00, 91.25, 'Open Merit',   2, NULL),
(3,  74.00, 76.50, 'Self-Finance', 1, NULL),
(4,  79.50, 81.00, 'Open Merit',   2, NULL),
(6,  85.00, 86.40, 'Open Merit',   3, NULL),
(7,  70.00, 72.30, 'Self-Finance', 3, NULL),
(8,  77.50, 79.80, 'Open Merit',   3, NULL),
(9,  88.00, 89.10, 'Open Merit',   4, NULL),
(10, 75.00, 77.20, 'Reserved',     4, NULL),
(11, 81.00, 83.00, 'Open Merit',   1, 1),
(12, 89.00, 90.50, 'Open Merit',   2, 1),
(13, 84.00, 85.50, 'Open Merit',   3, 2);

INSERT INTO PostgraduateStudent (student_id, previous_degree, previous_institution, research_area, degree_track, supervisor_id) VALUES
(5, 'BS Computer Science', 'University of Karachi', 'Machine Learning', 'Thesis', 1);

-- Enrollment IDs are numbered 1..29 in the order below.
-- grade_id: 1=A, 3=B+, 4=B, 5=B-, 6=C+, 8=D. It is filled only where marks exist (offerings 1 and 4).
INSERT INTO Enrollment (student_id, offering_id, enrollment_date, enrollment_status, grade_id) VALUES
-- offering 1 (CS101): enrollment_id 1-7
(1,1,'2025-09-03','Completed',1),(2,1,'2025-09-03','Completed',1),(3,1,'2025-09-03','Completed',5),
(4,1,'2025-09-03','Completed',3),(6,1,'2025-09-03','Completed',6),(7,1,'2025-09-03','Completed',8),
(8,1,'2025-09-03','Completed',4),
-- offering 2 (MT101): enrollment_id 8-13 (marks to be added in the final report)
(1,2,'2025-09-03','Completed',NULL),(2,2,'2025-09-03','Completed',NULL),(3,2,'2025-09-03','Completed',NULL),
(4,2,'2025-09-03','Completed',NULL),(9,2,'2025-09-03','Completed',NULL),(10,2,'2025-09-03','Completed',NULL),
-- offering 3 (EE101): enrollment_id 14-15 (marks to be added in the final report)
(9,3,'2025-09-03','Completed',NULL),(10,3,'2025-09-03','Completed',NULL),
-- offering 4 (CS102): enrollment_id 16-22 (student 4 dropped)
(1,4,'2026-02-04','Completed',1),(2,4,'2026-02-04','Completed',1),(3,4,'2026-02-04','Completed',4),
(4,4,'2026-02-04','Dropped',NULL),(6,4,'2026-02-04','Completed',5),(7,4,'2026-02-04','Completed',8),
(8,4,'2026-02-04','Completed',3),
-- offering 5 (CS201): enrollment_id 23-25
(1,5,'2026-09-09','Enrolled',NULL),(2,5,'2026-09-09','Enrolled',NULL),(3,5,'2026-09-09','Enrolled',NULL),
-- offering 6 (SE301): enrollment_id 26-28
(6,6,'2026-09-09','Enrolled',NULL),(7,6,'2026-09-09','Enrolled',NULL),(8,6,'2026-09-09','Enrolled',NULL),
-- offering 7 (CS301): enrollment_id 29
(5,7,'2026-09-09','Enrolled',NULL);

-- Assessments for CS101 (offering 1) and CS102 (offering 4). Marks add up to 100.
INSERT INTO Assessment (offering_id, assessment_name, assessment_type, total_marks, weightage) VALUES
(1,'Assignment 1','Assignment',20,20),   -- assessment 1
(1,'Midterm Exam','Midterm',   30,30),   -- assessment 2
(1,'Final Exam',  'Final',     50,50),   -- assessment 3
(4,'Assignment 1','Assignment',20,20),   -- assessment 4
(4,'Midterm Exam','Midterm',   30,30),   -- assessment 5
(4,'Final Exam',  'Final',     50,50);   -- assessment 6

-- (enrollment_id, assessment_id, obtained_marks, remarks)
INSERT INTO AssessmentResult (enrollment_id, assessment_id, obtained_marks, remarks) VALUES
-- CS101 results
(1,1,18,NULL),(1,2,26,NULL),(1,3,44,NULL),
(2,1,19,NULL),(2,2,28,NULL),(2,3,46,NULL),
(3,1,14,NULL),(3,2,20,NULL),(3,3,35,NULL),
(4,1,16,NULL),(4,2,23,NULL),(4,3,40,NULL),
(5,1,12,NULL),(5,2,18,NULL),(5,3,30,NULL),
(6,1,10,'Submitted late'),(6,2,14,NULL),(6,3,28,NULL),
(7,1,15,NULL),(7,2,21,NULL),(7,3,37,NULL),
-- CS102 results (enrollment 19 dropped, so it has no marks)
(16,4,17,NULL),(16,5,25,NULL),(16,6,43,NULL),
(17,4,19,NULL),(17,5,27,NULL),(17,6,47,NULL),
(18,4,15,NULL),(18,5,22,NULL),(18,6,36,NULL),
(20,4,13,NULL),(20,5,19,NULL),(20,6,33,NULL),
(21,4,10,NULL),(21,5,14,NULL),(21,6,27,NULL),
(22,4,16,NULL),(22,5,22,NULL),(22,6,39,NULL);

INSERT INTO Thesis (student_id, title, similarity_percent, thesis_status, defense_date, internal_examiner_id, external_examiner_name) VALUES
(5, 'Deep Learning for Urdu Text Classification', 12.50, 'In Progress', NULL, 2, 'Dr. Kamran Ali');

INSERT INTO Society (society_name, category, founded_date, society_status, advisor_id) VALUES
('Computer Society', 'Technical', '2015-09-01', 'Active', 1),
('Debating Society', 'Literary',  '2012-02-15', 'Active', 3),
('Sports Society',   'Sports',    '2010-08-20', 'Active', 4);

INSERT INTO Event (title, event_type, start_datetime, end_datetime, budget, society_id, venue_id) VALUES
('Annual Hackathon',        'Competition', '2026-10-10T09:00:00', '2026-10-11T18:00:00', 150000.00, 1, 5),
('Introduction to Cloud',   'Workshop',    '2026-09-25T10:00:00', '2026-09-25T13:00:00',  20000.00, 1, 6),
('Inter-Department Debate', 'Competition', '2026-11-05T14:00:00', '2026-11-05T17:00:00',  30000.00, 2, 6),
('Sports Gala',             'Festival',    '2026-11-20T09:00:00', '2026-11-20T17:00:00', 100000.00, 3, 5);

INSERT INTO SocietyMembership (society_id, student_id, member_role, join_date) VALUES
(1,1,'Member','2025-10-01'),(1,2,'Member','2025-10-01'),
(1,11,'President','2024-09-15'),(1,12,'Vice President','2024-09-15'),
(2,2,'Member','2026-02-10'),(2,3,'Member','2025-10-05'),(2,6,'Secretary','2026-02-10'),
(3,9,'Member','2025-10-01'),(3,10,'Treasurer','2026-02-10');

INSERT INTO Scholarship (scholarship_name, funding_source, coverage_percent, criteria, body_id) VALUES
('HEC Need-Based Scholarship',            'Higher Education Commission', 100.00, 'Low family income and admission on merit',    1),
('HEC Merit Scholarship',                 'Higher Education Commission',  50.00, 'Top position in the entry test',             1),
('PEC Engineering Excellence Scholarship','Pakistan Engineering Council', 25.00, 'High CGPA in an engineering program',        3);

INSERT INTO ScholarshipAward (student_id, scholarship_id, semester_id, amount, award_status) VALUES
(1,2,1,45000.00,'Completed'),(1,2,2,45000.00,'Completed'),
(2,1,1,90000.00,'Completed'),(2,1,2,90000.00,'Completed'),(2,1,3,90000.00,'Awarded'),
(9,3,3,22500.00,'Awarded'),(10,3,3,22500.00,'Awarded');
GO
