CREATE OR REPLACE PROCEDURE ENROLL_STUDENT (
    p_course_id  IN Courses.CourseID%TYPE,
    p_student_id IN Students.StudentID%TYPE
)
IS
    v_capacity       Courses.Capacity%TYPE;
    v_enrolled_count NUMBER;
    v_existing_count NUMBER;
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM Courses WHERE CourseID = p_course_id;
    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Course does not exist.');
    END IF;

    SELECT COUNT(*) INTO v_count FROM Students WHERE StudentID = p_student_id;
    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20004, 'Student does not exist.');
    END IF;

    SELECT Capacity INTO v_capacity
    FROM Courses
    WHERE CourseID = p_course_id;

    -- Rule 1 
    SELECT COUNT(*)
    INTO v_enrolled_count
    FROM Enrollments
    WHERE CourseID = p_course_id
      AND Status = 'ENROLLED';

    IF v_enrolled_count >= v_capacity THEN
        RAISE_APPLICATION_ERROR(-20001, 'Course capacity reached (full).');
    END IF;

    -- Rule 2 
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

END;
/

GRANT EXECUTE ON ENROLL_STUDENT TO USER2;



SET SERVEROUTPUT ON;

BEGIN
    -- 1) Test 1 PASSED: Student 1 enrolled in Course 5.
    ENROLL_STUDENT(5, 1);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Test 1 PASSED: Student 1 enrolled in Course 5.');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Test 1 Error: ' || SQLERRM);
END;
/

BEGIN
    -- 2) Test 2 Expected -20001: ORA-20001: Course capacity reached (full).
    ENROLL_STUDENT(1, 5);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Test 2 Expected -20001: ' || SQLERRM);
END;
/

BEGIN
    -- 3) Test 3 Expected -20002: ORA-20002: Student already has a non-dropped enrollment in this course.
    ENROLL_STUDENT(3, 1);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Test 3 Expected -20002: ' || SQLERRM);
END;
/