-- 1. Average Grade for a given Department
CREATE OR REPLACE FUNCTION FN_DEPT_AVG_GRADE (
    p_department IN Courses.Department%TYPE
) RETURN NUMBER
IS
    v_avg NUMBER(5,2);
BEGIN
    SELECT ROUND(AVG(e.Grade), 2)
    INTO v_avg
    FROM Enrollments e
    JOIN Courses c ON e.CourseID = c.CourseID
    WHERE UPPER(c.Department) = UPPER(p_department)
      AND e.Status <> 'DROPPED'
      AND e.Grade IS NOT NULL;

    RETURN v_avg;
END;
/

-- 2. Total Credits enrolled in by a given Student (ENROLLED and COMPLETED)
CREATE OR REPLACE FUNCTION FN_STUDENT_TOTAL_CREDITS (
    p_student_id IN Students.StudentID%TYPE
) RETURN NUMBER
IS
    v_total NUMBER;
BEGIN
    SELECT NVL(SUM(c.Credits), 0)
    INTO v_total
    FROM Enrollments e
    JOIN Courses c ON e.CourseID = c.CourseID
    WHERE e.StudentID = p_student_id
      AND e.Status IN ('ENROLLED', 'COMPLETED');

    RETURN v_total;
END;
/

-- 3. Student with the highest average Grade (returns Name)
CREATE OR REPLACE FUNCTION FN_TOP_STUDENT_NAME
RETURN VARCHAR2
IS
    v_name Students.Name%TYPE;
BEGIN
    SELECT s.Name
    INTO v_name
    FROM Students s
    JOIN Enrollments e ON s.StudentID = e.StudentID
    WHERE e.Status <> 'DROPPED'
      AND e.Grade IS NOT NULL
    GROUP BY s.StudentID, s.Name
    ORDER BY AVG(e.Grade) DESC
    FETCH FIRST 1 ROW ONLY;

    RETURN v_name;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END;
/

-- Test the 3 functions (مع البيانات الحالية: Computer Science=90, Ahmed=6 credits, أعلى طالبة=Sara)
SELECT FN_DEPT_AVG_GRADE('Computer Science') AS CS_AVG_GRADE,
       FN_DEPT_AVG_GRADE('Networks') AS NET_AVG_GRADE,
       FN_STUDENT_TOTAL_CREDITS(1) AS AHMED_CREDITS,
       FN_TOP_STUDENT_NAME() AS TOP_STUDENT
FROM DUAL;