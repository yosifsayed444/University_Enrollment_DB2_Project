-- 1) V_Enrollments_DETAILS
CREATE OR REPLACE VIEW V_Enrollments_DETAILS AS
SELECT e.EnrollID,
       e.CourseID,
       e.StudentID,
       s.Name       AS StudentName,
       c.Title      AS CourseTitle,
       c.Department,
       c.Credits,
       e.EnrollDate,
       e.Grade,
       e.Status
FROM Enrollments e
JOIN Students s ON e.StudentID = s.StudentID
JOIN Courses c  ON e.CourseID  = c.CourseID;

-- 2) V_Enrollments_SUMMARY
CREATE OR REPLACE VIEW V_Enrollments_SUMMARY AS
SELECT c.Department,
       COUNT(e.EnrollID) AS TotalEnrollments,
       ROUND(AVG(CASE WHEN e.Status <> 'DROPPED' THEN e.Grade END), 2) AS AverageGrade
FROM Courses c
LEFT JOIN Enrollments e ON c.CourseID = e.CourseID
GROUP BY c.Department;

-- Verify Views
SELECT * FROM V_Enrollments_DETAILS ORDER BY EnrollID;
SELECT * FROM V_Enrollments_SUMMARY ORDER BY Department;