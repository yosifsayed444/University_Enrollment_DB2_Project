-- Part (g): Additional SQL query joining Courses and Enrollments
-- Shows each department's enrollment counts and average grade (highest average grade first)
SELECT c.Department,
       COUNT(e.EnrollID) AS TotalEnrollments,
       COUNT(CASE WHEN e.Status = 'ENROLLED' THEN 1 END) AS ActiveEnrollments,
       COUNT(CASE WHEN e.Status = 'COMPLETED' THEN 1 END) AS CompletedEnrollments,
       ROUND(AVG(CASE WHEN e.Status <> 'DROPPED' THEN e.Grade END), 2) AS AverageGrade
FROM Courses c
LEFT JOIN Enrollments e
       ON c.CourseID = e.CourseID
GROUP BY c.Department
ORDER BY AverageGrade DESC NULLS LAST,
         TotalEnrollments DESC;
