-- ============================================================
-- Student Management System - Key SQL Queries
-- ============================================================

USE student_mgmt;

-- 1. All students with department
SELECT s.student_id, CONCAT(s.first_name,' ',s.last_name) AS name,
       s.email, s.year, s.section, s.gpa, d.dept_name
FROM students s
JOIN departments d ON s.dept_id = d.dept_id
ORDER BY s.gpa DESC;

-- 2. Student's full course enrollment
SELECT s.student_id, CONCAT(s.first_name,' ',s.last_name) AS student,
       c.course_id, c.course_name, c.credits, e.semester,
       CONCAT(f.name) AS faculty
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN faculty f ON e.faculty_id = f.faculty_id
WHERE s.student_id = 'STU001';  -- Change student ID

-- 3. GPA report by department
SELECT d.dept_name,
       COUNT(s.student_id) AS total_students,
       ROUND(AVG(s.gpa), 2) AS avg_gpa,
       MAX(s.gpa) AS highest_gpa,
       MIN(s.gpa) AS lowest_gpa
FROM students s
JOIN departments d ON s.dept_id = d.dept_id
GROUP BY d.dept_name
ORDER BY avg_gpa DESC;

-- 4. Attendance percentage per student per course
SELECT s.student_id, CONCAT(s.first_name,' ',s.last_name) AS student,
       c.course_name,
       COUNT(*) AS total_classes,
       SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END) AS attended,
       ROUND(SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS attendance_pct
FROM attendance a
JOIN students s ON a.student_id = s.student_id
JOIN courses c ON a.course_id = c.course_id
GROUP BY s.student_id, c.course_id
HAVING attendance_pct < 75;   -- Low attendance alert

-- 5. Grades summary with letter grades
SELECT s.student_id, CONCAT(s.first_name,' ',s.last_name) AS student,
       c.course_name, g.internal_marks, g.external_marks,
       g.total_marks, g.grade_letter, g.grade_points
FROM grades g
JOIN enrollments e ON g.enrollment_id = e.enrollment_id
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON e.course_id = c.course_id
ORDER BY g.total_marks DESC;

-- 6. Top students per department (window function)
SELECT dept_name, student_id, name, gpa, rank_in_dept
FROM (
    SELECT d.dept_name, s.student_id,
           CONCAT(s.first_name,' ',s.last_name) AS name,
           s.gpa,
           RANK() OVER (PARTITION BY d.dept_name ORDER BY s.gpa DESC) AS rank_in_dept
    FROM students s JOIN departments d ON s.dept_id = d.dept_id
) ranked
WHERE rank_in_dept <= 3;

-- 7. Course enrollment count
SELECT c.course_id, c.course_name, c.credits, COUNT(e.student_id) AS enrolled
FROM courses c
LEFT JOIN enrollments e ON c.course_id = e.course_id
GROUP BY c.course_id
ORDER BY enrolled DESC;

-- 8. Students with low GPA (academic warning)
SELECT student_id, CONCAT(first_name,' ',last_name) AS name, gpa, email
FROM students
WHERE gpa < 5.0
ORDER BY gpa ASC;
