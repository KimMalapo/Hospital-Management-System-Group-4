CREATE PROCEDURE dbo.usp_tblMedications_Add
    @AdmissionID        INT,
    @DrugName           NVARCHAR(200),
    @Dosage             NVARCHAR(100),
    @Route              NVARCHAR(50)  = NULL,
    @Frequency          NVARCHAR(100),
    @StartDate          DATE          = NULL,
    @EndDate            DATE          = NULL,
    @Instructions       NVARCHAR(500) = NULL,
    @PrescribedByUserID INT           = NULL,
    @PrescribedBy       NVARCHAR(200),
    @CreatedBy          NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        DECLARE @PatientID INT, @Status NVARCHAR(20);
        SELECT @PatientID = PatientID, @Status = Status FROM dbo.tblAdmissions WHERE AdmissionID = @AdmissionID;

        IF @PatientID IS NULL RAISERROR(N'The admission was not found.', 16, 1);
        IF @Status <> N'Admitted' RAISERROR(N'Medicines can only be added to an active admission.', 16, 1);

        INSERT INTO dbo.tblMedications
            (AdmissionID, PatientID, DrugName, Dosage, Route, Frequency, StartDate, EndDate,
             Instructions, PrescribedByUserID, PrescribedBy, CreatedBy)
        VALUES
            (@AdmissionID, @PatientID, @DrugName, @Dosage, @Route, @Frequency,
             ISNULL(@StartDate, CAST(SYSUTCDATETIME() AS DATE)), @EndDate,
             @Instructions, @PrescribedByUserID, @PrescribedBy, @CreatedBy);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS MedicationID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblMedications_GetByAdmission
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MedicationID, AdmissionID, PatientID, DrugName, Dosage, Route, Frequency, StartDate, EndDate,
           Instructions, PrescribedByUserID, PrescribedBy, Status, StoppedReason, StoppedAt, CreatedAt
    FROM   dbo.tblMedications
    WHERE  AdmissionID = @AdmissionID
    ORDER BY CASE WHEN Status = N'Active' THEN 0 ELSE 1 END, StartDate DESC, MedicationID DESC;
END
GO

CREATE PROCEDURE dbo.usp_tblMedications_GetByPatient
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MedicationID, AdmissionID, PatientID, DrugName, Dosage, Route, Frequency, StartDate, EndDate,
           Instructions, PrescribedByUserID, PrescribedBy, Status, StoppedReason, StoppedAt, CreatedAt
    FROM   dbo.tblMedications
    WHERE  PatientID = @PatientID
    ORDER BY StartDate DESC, MedicationID DESC;
END
GO

CREATE PROCEDURE dbo.usp_tblMedications_Stop
    @MedicationID INT,
    @Reason       NVARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Status NVARCHAR(20);
        SELECT @Status = Status FROM dbo.tblMedications WHERE MedicationID = @MedicationID;

        IF @Status IS NULL RAISERROR(N'The medicine was not found.', 16, 1);
        IF @Status = N'Stopped' RAISERROR(N'This medicine is already stopped.', 16, 1);

        UPDATE dbo.tblMedications
        SET    Status = N'Stopped', StoppedReason = @Reason, StoppedAt = SYSUTCDATETIME()
        WHERE  MedicationID = @MedicationID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO
