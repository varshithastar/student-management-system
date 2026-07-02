# Student Management System

**Tech Stack:** Python · Flask · MySQL · SQL

A full-stack web application to manage student records, course enrollments, grades, and attendance.

## Features
- Add / view / update student records
- Department-wise GPA reports
- Enrollment and grades tracking
- Attendance percentage with low-attendance alerts
- Top students per department (SQL window functions)
- Normalized database (3NF)

## Project Structure
```
student-management/
├── sql/
│   ├── schema.sql        # Fully normalized MySQL schema
│   └── queries.sql       # Analysis and reporting queries
├── app/
│   ├── app.py            # Flask web application
│   └── templates/        # HTML templates
├── requirements.txt
└── README.md
```

## Database Design (3NF)
Tables: `students`, `departments`, `courses`, `faculty`, `enrollments`, `grades`, `attendance`, `student_addresses`

Normalization applied:
- 1NF: Atomic values, no repeating groups
- 2NF: No partial dependencies
- 3NF: No transient dependencies (addresses separated from students)

## Setup

```bash
# 1. Set up the database
mysql -u root -p < sql/schema.sql

# 2. Install Python dependencies
pip install flask mysql-connector-python

# 3. Run the web app
cd app
python app.py
```

Open http://localhost:5001

## Key SQL Concepts Used
- JOINs across 8 normalized tables
- Window functions (RANK, PARTITION BY) for top students
- Aggregate functions for GPA and attendance statistics
- Generated columns for total marks
- Subqueries for low-attendance alerts
