-- Read procedures for the per-admission records: companions, diagnoses and the discharge record.

CREATE PROCEDURE dbo.usp_tblCompanions_GetByAdmission
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CompanionID, AdmissionID, PatientID, FullName, Relation, RelationOther, ContactNumber, CreatedAt
    FROM   dbo.tblCompanions
    WHERE  AdmissionID = @AdmissionID
    ORDER BY CompanionID;
END
GO

CREATE PROCEDURE dbo.usp_tblDiagnoses_GetByAdmission
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DiagnosisID, AdmissionID, PatientID, DiagnosisCode, Description, IsPrimary,
           DiagnosedByUserID, DiagnosedBy, DiagnosedAt
    FROM   dbo.tblDiagnoses
    WHERE  AdmissionID = @AdmissionID
    ORDER BY IsPrimary DESC, DiagnosisID;
END
GO

-- All diagnoses of a patient across every stay, newest first (kept after discharge).
CREATE PROCEDURE dbo.usp_tblDiagnoses_GetByPatient
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT d.DiagnosisID, d.AdmissionID, a.AdmissionNo, d.PatientID, d.DiagnosisCode, d.Description,
           d.IsPrimary, d.DiagnosedBy, d.DiagnosedAt
    FROM   dbo.tblDiagnoses d
    JOIN   dbo.tblAdmissions a ON a.AdmissionID = d.AdmissionID
    WHERE  d.PatientID = @PatientID
    ORDER BY d.DiagnosedAt DESC, d.DiagnosisID DESC;
END
GO

CREATE PROCEDURE dbo.usp_tblDischargeRecords_GetByAdmission
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DischargeRecordID, AdmissionID, PatientID, DischargeDate, DischargeSummary,
           BillID, AgreementID, SettledInFull, DischargedBy, CreatedAt
    FROM   dbo.tblDischargeRecords
    WHERE  AdmissionID = @AdmissionID;
END
GO
