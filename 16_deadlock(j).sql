-- ============================================================
-- Part (j) | Deadlock between Enrollments and Courses
-- Two sessions: USER1 and USER2. Run the steps IN ORDER.
-- Do NOT commit during the demo.
-- ============================================================

-- Step 1 | Session 1 (USER1): lock a row in Enrollments
UPDATE Enrollments SET Grade = Grade WHERE EnrollID = 2;

-- Step 2 | Session 2 (USER2): lock a row in Courses
UPDATE USER1.Courses SET Credits = Credits WHERE CourseID = 1;

-- Step 3 | Session 1 (USER1): try to lock the Courses row -> WAITS
UPDATE Courses SET Credits = Credits WHERE CourseID = 1;

-- Step 4 | Session 2 (USER2): try to lock the Enrollments row -> DEADLOCK
UPDATE USER1.Enrollments SET Grade = Grade WHERE EnrollID = 2;

-- After a few seconds Oracle raises, in ONE of the two sessions:
--   ORA-00060: deadlock detected while waiting for resource
-- (only the statement is rolled back, not the whole transaction)

-- ---- Cleanup ----
-- In the session that received ORA-00060:
ROLLBACK;
-- The other session's waiting UPDATE then completes, then:
ROLLBACK;
