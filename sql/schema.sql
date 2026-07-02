-- ============================================================
-- Student Management System - Normalized Database Schema
-- 3NF normalized design
-- ============================================================

CREATE DATABASE IF NOT EXISTS student_mgmt;
USE student_mgmt;

-- Departments
CREATE TABLE departments (
    dept_id     INT PRIMARY KEY AUTO_INCREMENT,
    dept_name   VARCHAR(100) NOT NULL UNIQUE,
    hod_name    VARCHAR(100),
    building    VARCHAR(50)
);

-- Courses
CREATE TABLE courses (
    course_id   VARCHAR(10) PRIMARY KEY,
    course_name VARCHAR(120) NOT NULL,
    credits     INT,
    dept_id     INT REFERENCES departments(dept_id),
    semester    INT
);

-- Faculty
CREATE TABLE faculty (
    faculty_id  INT PRIMARY KEY AUTO_INCREMENT,
    name        VARCHAR(100) NOT NULL,
    email       VARCHAR(150) UNIQUE,
    dept_id     INT REFERENCES departments(dept_id),
    designation VARCHAR(80)
);

-- Students (normalized - no transient dependencies)
CREATE TABLE students (
    student_id  VARCHAR(12) PRIMARY KEY,
    first_name  VARCHAR(60) NOT NULL,
    last_name   VARCHAR(60) NOT NULL,
    dob         DATE,
    gender      ENUM('Male','Female','Other'),
    email       VARCHAR(150) UNIQUE,
    phone       VARCHAR(15),
    dept_id     INT REFERENCES departments(dept_id),
    year        INT,
    section     CHAR(1),
    gpa         DECIMAL(4,2),
    enrolled_on DATE
);

-- Addresses (separate table, 2NF)
CREATE TABLE student_addresses (
    student_id  VARCHAR(12) PRIMARY KEY REFERENCES students(student_id),
    street      VARCHAR(150),
    city        VARCHAR(80),
    state       VARCHAR(60),
    pincode     VARCHAR(10)
);

-- Enrollments
CREATE TABLE enrollments (
    enrollment_id   INT PRIMARY KEY AUTO_INCREMENT,
    student_id      VARCHAR(12) REFERENCES students(student_id),
    course_id       VARCHAR(10) REFERENCES courses(course_id),
    faculty_id      INT REFERENCES faculty(faculty_id),
    semester        VARCHAR(10),    -- e.g. '2024-S1'
    enrolled_at     DATE,
    UNIQUE (student_id, course_id, semester)
);

-- Grades
CREATE TABLE grades (
    grade_id        INT PRIMARY KEY AUTO_INCREMENT,
    enrollment_id   INT REFERENCES enrollments(enrollment_id),
    internal_marks  DECIMAL(5,2),
    external_marks  DECIMAL(5,2),
    total_marks     DECIMAL(5,2) GENERATED ALWAYS AS (internal_marks + external_marks) STORED,
    grade_letter    VARCHAR(2),
    grade_points    DECIMAL(3,1)
);

-- Attendance
CREATE TABLE attendance (
    attendance_id   INT PRIMARY KEY AUTO_INCREMENT,
    student_id      VARCHAR(12) REFERENCES students(student_id),
    course_id       VARCHAR(10) REFERENCES courses(course_id),
    class_date      DATE,
    status          ENUM('Present','Absent','Late') DEFAULT 'Present'
);
