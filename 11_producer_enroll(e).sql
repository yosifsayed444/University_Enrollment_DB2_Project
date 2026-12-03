CREATE OR REPLACE PROCEDURE ENROLL_STUDENT (
    p_course_id  IN Courses.CourseID%TYPE,
    p_student_id IN Students.StudentID%TYPE
)
IS
    v_capacity       Courses.Capacity%TYPE;
    v_enrolled_count NUMBER;
    v_existing_count NUMBER;
BEGIN
    -- Get course capacity
    SELECT Capacity
    INTO v_capacity
    FROM Courses
    WHERE CourseID = p_course_id;

    -- Rule 1 (-20001): count only 'ENROLLED' rows against Capacity
    SELECT COUNT(*)
    INTO v_enrolled_count
    FROM Enrollments
    WHERE CourseID = p_course_id
      AND Status = 'ENROLLED';

    IF v_enrolled_count >= v_capacity THEN
        RAISE_APPLICATION_ERROR(-20001, 'Course capacity reached (full).');
    END IF;

    -- Rule 2 (-20002): check for any non-dropped enrollment for this student in the course
    SELECT COUNT(*)
    INTO v_existing_count
    FROM Enrollments
    WHERE CourseID = p_course_id
      AND StudentID = p_student_id
      AND Status <> 'DROPPED';

    IF v_existing_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Student already has a non-dropped enrollment in this course.');
    END IF;

    -- Insert new enrollment
    INSERT INTO Enrollments (EnrollID, CourseID, StudentID, EnrollDate, Grade, Status)
    VALUES (SEQ_ENROLLMENTS.NEXTVAL, p_course_id, p_student_id, SYSDATE, NULL, 'ENROLLED');

    COMMIT;
END;
/

-- Tests (شغّلي بـ F5 عشان يظهر SERVEROUTPUT)
SET SERVEROUTPUT ON;

BEGIN
    -- 1) Successful call: Course 5 (Web Development), Student 1 (Ahmed)
    ENROLL_STUDENT(5, 1);
    DBMS_OUTPUT.PUT_LINE('Test 1 PASSED: Student 1 enrolled in Course 5.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Test 1 Error: ' || SQLERRM);
END;
/

BEGIN
    -- 2) Failing call for -20001: Course 1 capacity=1 and already has 1 ENROLLED row
    ENROLL_STUDENT(1, 5);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Test 2 Expected -20001: ' || SQLERRM);
END;
/

BEGIN
    -- 3) Failing call for -20002: Course 3 has capacity available, Student 1 already COMPLETED it
    ENROLL_STUDENT(3, 1);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Test 3 Expected -20002: ' || SQLERRM);
END;
/