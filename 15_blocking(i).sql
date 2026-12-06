-- ============================================================
-- Part (i) | Blocking demo on Enrollments
-- Three separate sessions: USER1, USER2, SYS
-- Do NOT commit during the demo.
-- ============================================================

-- ---- Session 1: USER1 ----
-- Step 1: update a row and do NOT commit
UPDATE Enrollments SET Grade = 85 WHERE EnrollID = 2;

-- ---- Session 2: USER2 ----
-- Step 2: update the SAME row -> the statement hangs (waiting for USER1)
UPDATE USER1.Enrollments SET Grade = 70 WHERE EnrollID = 2;

-- ---- Session 3: SYS ----
-- Step 3a: sessions of both users
SELECT SID, SERIAL#, USERNAME, STATUS, BLOCKING_SESSION, EVENT, SECONDS_IN_WAIT
FROM SYS.V_$SESSION
WHERE USERNAME IN ('USER1', 'USER2');

-- Step 3b: blocker vs waiting session (by SID and SERIAL#)
SELECT b.USERNAME AS BLOCKER, b.SID AS BLOCKER_SID, b.SERIAL# AS BLOCKER_SERIAL,
       w.USERNAME AS WAITING, w.SID AS WAITING_SID, w.SERIAL# AS WAITING_SERIAL,
       w.EVENT
FROM SYS.V_$SESSION w
JOIN SYS.V_$SESSION b ON w.BLOCKING_SESSION = b.SID
WHERE w.BLOCKING_SESSION IS NOT NULL;

-- ---- Cleanup ----
-- Session 1 (USER1):
ROLLBACK;
-- Session 2 (USER2): its UPDATE completes, then:
ROLLBACK;
