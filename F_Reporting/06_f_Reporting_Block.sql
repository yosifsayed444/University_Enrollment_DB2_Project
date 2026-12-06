SET SERVEROUTPUT ON;

DECLARE
    CURSOR c_enroll_report IS
        SELECT s.Name       AS StudentName,
               c.Title      AS CourseTitle,
               c.Department AS Department,
               e.EnrollDate AS EnrollDate,
               e.Grade      AS Grade,
               e.Status     AS Status
        FROM Enrollments e
        JOIN Students s ON e.StudentID = s.StudentID
        JOIN Courses c  ON e.CourseID  = c.CourseID
        ORDER BY e.EnrollID;

    v_status_label VARCHAR2(40);
    v_grade_display VARCHAR2(20);
BEGIN
    FOR rec IN c_enroll_report LOOP
        IF rec.Status = 'ENROLLED' THEN
            v_status_label := 'Currently Enrolled';
        ELSIF rec.Status = 'COMPLETED' THEN
            v_status_label := 'Course Completed';
        ELSIF rec.Status = 'DROPPED' THEN
            v_status_label := 'Dropped';
        ELSE
            v_status_label := rec.Status;
        END IF;

        IF rec.Grade IS NULL THEN
            v_grade_display := 'Not graded';
        ELSE
            v_grade_display := TO_CHAR(rec.Grade);
        END IF;

        DBMS_OUTPUT.PUT_LINE(
            'Student: '     || rec.StudentName ||
            ' | Course: '   || rec.CourseTitle ||
            ' | Dept: '     || rec.Department ||
            ' | Date: '     || TO_CHAR(rec.EnrollDate, 'YYYY-MM-DD') ||
            ' | Grade: '    || v_grade_display ||
            ' | Status: '   || rec.Status || ' (' || v_status_label || ')'
        );
    END LOOP;
END;
/