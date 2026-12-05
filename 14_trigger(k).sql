CREATE OR REPLACE TRIGGER TRG_ENROLLMENTS_LOG
AFTER INSERT OR UPDATE ON Enrollments
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        INSERT INTO Enrollments_LOG (LogID, EnrollID, ActionType)
        VALUES (SEQ_ENROLLMENTS_LOG.NEXTVAL, :NEW.EnrollID, 'INSERT');
    ELSIF UPDATING THEN
        INSERT INTO Enrollments_LOG (LogID, EnrollID, ActionType)
        VALUES (SEQ_ENROLLMENTS_LOG.NEXTVAL, :NEW.EnrollID, 'UPDATE');
    END IF;
END;
/

-- Demonstration: one INSERT and one UPDATE
INSERT INTO Enrollments (EnrollID, CourseID, StudentID, EnrollDate, Grade, Status)
VALUES (SEQ_ENROLLMENTS.NEXTVAL, 5, 2, SYSDATE, NULL, 'ENROLLED');

UPDATE Enrollments
SET    Grade = 75, Status = 'COMPLETED'
WHERE  EnrollID = 4;

COMMIT;

SELECT * FROM Enrollments_LOG ORDER BY LogID;