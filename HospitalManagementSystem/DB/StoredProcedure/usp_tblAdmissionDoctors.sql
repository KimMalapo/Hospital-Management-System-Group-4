CREATE PROCEDURE dbo.usp_tblAdmissionDoctors_Add
    @AdmissionID  INT,
    @DoctorUserID INT,
    @DoctorName   NVARCHAR(200),
    @Specialty    NVARCHAR(100) = NULL,
    @Reason       NVARCHAR(300) = NULL,
    @AssignedBy   NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        DECLARE @Status NVARCHAR(20), @Attending INT;
        SELECT @Status = Status, @Attending = DoctorUserID FROM dbo.tblAdmissions WHERE AdmissionID = @AdmissionID;

        IF @Status IS NULL RAISERROR(N'The admission was not found.', 16, 1);
        IF @Status <> N'Admitted' RAISERROR(N'Doctors can only be added to an active admission.', 16, 1);
        IF @Attending = @DoctorUserID RAISERROR(N'This doctor is already the attending doctor.', 16, 1);
        IF EXISTS (SELECT 1 FROM dbo.tblAdmissionDoctors
                   WHERE AdmissionID = @AdmissionID AND DoctorUserID = @DoctorUserID AND RemovedAt IS NULL)
            RAISERROR(N'This doctor is already on the admission.', 16, 1);

        INSERT INTO dbo.tblAdmissionDoctors (AdmissionID, DoctorUserID, DoctorName, Specialty, Reason, AssignedBy)
        VALUES (@AdmissionID, @DoctorUserID, @DoctorName, @Specialty, @Reason, @AssignedBy);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS AdmissionDoctorID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblAdmissionDoctors_Remove
    @AdmissionDoctorID INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblAdmissionDoctors SET RemovedAt = SYSUTCDATETIME()
    WHERE  AdmissionDoctorID = @AdmissionDoctorID AND RemovedAt IS NULL;

    IF @@ROWCOUNT = 0 THROW 50000, N'The doctor was not found on the admission.', 1;
END
GO

-- The attending doctor (from the admission) first, then the specialists added later.
CREATE PROCEDURE dbo.usp_tblAdmissionDoctors_GetByAdmission
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 0 AS AdmissionDoctorID, a.AdmissionID, a.DoctorUserID, a.AttendingPhysician AS DoctorName,
           a.DoctorSpecialty AS Specialty, CAST(N'Attending' AS NVARCHAR(20)) AS DoctorRole,
           CAST(NULL AS NVARCHAR(300)) AS Reason, a.AdmitDate AS AssignedAt
    FROM   dbo.tblAdmissions a
    WHERE  a.AdmissionID = @AdmissionID AND a.DoctorUserID IS NOT NULL
    UNION ALL
    SELECT d.AdmissionDoctorID, d.AdmissionID, d.DoctorUserID, d.DoctorName, d.Specialty,
           N'Specialist', d.Reason, d.AssignedAt
    FROM   dbo.tblAdmissionDoctors d
    WHERE  d.AdmissionID = @AdmissionID AND d.RemovedAt IS NULL
    ORDER BY AdmissionDoctorID, AssignedAt;
END
GO
