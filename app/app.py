"""
Student Management System - Flask Web Application
Run: python app.py
Requires MySQL running with student_mgmt database set up via sql/schema.sql
"""

from flask import Flask, render_template, request, redirect, url_for, flash
import mysql.connector
import os

app = Flask(__name__)
app.secret_key = "sms_secret_key"

DB_CONFIG = {
    "host": os.getenv("DB_HOST", "localhost"),
    "user": os.getenv("DB_USER", "root"),
    "password": os.getenv("DB_PASSWORD", ""),
    "database": "student_mgmt",
}


def get_db():
    return mysql.connector.connect(**DB_CONFIG)


@app.route("/")
def index():
    try:
        db = get_db()
        cursor = db.cursor(dictionary=True)
        cursor.execute("""
            SELECT s.student_id, CONCAT(s.first_name,' ',s.last_name) AS name,
                   s.email, s.year, s.section, s.gpa, d.dept_name
            FROM students s JOIN departments d ON s.dept_id = d.dept_id
            ORDER BY s.gpa DESC LIMIT 50
        """)
        students = cursor.fetchall()
        cursor.execute("SELECT COUNT(*) AS total FROM students")
        total = cursor.fetchone()["total"]
        cursor.execute("SELECT ROUND(AVG(gpa),2) AS avg FROM students")
        avg_gpa = cursor.fetchone()["avg"]
        db.close()
        return render_template("index.html", students=students, total=total, avg_gpa=avg_gpa)
    except Exception as e:
        return render_template("index.html", students=[], total=0, avg_gpa=0, error=str(e))


@app.route("/student/<student_id>")
def student_detail(student_id):
    try:
        db = get_db()
        cursor = db.cursor(dictionary=True)
        cursor.execute("SELECT * FROM students WHERE student_id = %s", (student_id,))
        student = cursor.fetchone()
        cursor.execute("""
            SELECT c.course_name, e.semester, f.name AS faculty,
                   g.total_marks, g.grade_letter
            FROM enrollments e
            JOIN courses c ON e.course_id = c.course_id
            JOIN faculty f ON e.faculty_id = f.faculty_id
            LEFT JOIN grades g ON g.enrollment_id = e.enrollment_id
            WHERE e.student_id = %s
        """, (student_id,))
        courses = cursor.fetchall()
        db.close()
        return render_template("student.html", student=student, courses=courses)
    except Exception as e:
        return f"Error: {e}"


@app.route("/add-student", methods=["GET", "POST"])
def add_student():
    if request.method == "POST":
        data = request.form
        try:
            db = get_db()
            cursor = db.cursor()
            cursor.execute("""
                INSERT INTO students (student_id, first_name, last_name, email,
                                      gender, dept_id, year, section, gpa, enrolled_on)
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,CURDATE())
            """, (data["student_id"], data["first_name"], data["last_name"],
                  data["email"], data["gender"], data["dept_id"],
                  data["year"], data["section"], data["gpa"]))
            db.commit()
            db.close()
            flash("Student added successfully!", "success")
            return redirect(url_for("index"))
        except Exception as e:
            flash(f"Error: {e}", "error")
    try:
        db = get_db()
        cursor = db.cursor(dictionary=True)
        cursor.execute("SELECT dept_id, dept_name FROM departments")
        departments = cursor.fetchall()
        db.close()
    except Exception:
        departments = []
    return render_template("add_student.html", departments=departments)


if __name__ == "__main__":
    app.run(debug=True, port=5001)
