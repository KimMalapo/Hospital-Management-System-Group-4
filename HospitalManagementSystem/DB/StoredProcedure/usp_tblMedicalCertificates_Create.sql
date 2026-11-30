CREATE PROCEDURE dbo.usp_tblMedicalCertificates_Create
    @AdmissionID     INT,
    @PatientID       INT,
    @Diagnosis       NVARCHAR(1000),
    @Recommendations NVARCHAR(1000) = NULL,
    @RestDays        INT            = NULL,
    @Purpose         NVARCHAR(300)  = NULL,
    @DoctorName      NVARCHAR(200),
    @DoctorSpecialty NVARCHAR(100)  = NULL,
    @IssuedBy        NVARCHAR(200)  = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tblMedicalCertificates
        (AdmissionID, PatientID, Diagnosis, Recommendations, RestDays, Purpose,
         DoctorName, DoctorSpecialty, IssuedBy)
    VALUES
        (@AdmissionID, @PatientID, @Diagnosis, @Recommendations, @RestDays, @Purpose,
         @DoctorName, @DoctorSpecialty, @IssuedBy);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS CertificateID;
END
GO

 

CREATE PROCEDURE dbo.usp_tblMedicalCertificates_GetByPatient
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT mc.CertificateID, mc.CertificateNo, mc.AdmissionID, a.AdmissionNo,
           mc.PatientID, mc.Diagnosis, mc.Recommendations, mc.RestDays, mc.Purpose,
           mc.DoctorName, mc.DoctorSpecialty, mc.IssuedDate, mc.IssuedBy
    FROM dbo.tblMedicalCertificates mc
    JOIN dbo.tblAdmissions a ON a.AdmissionID = mc.AdmissionID
    WHERE mc.PatientID = @PatientID
    ORDER BY mc.IssuedDate DESC, mc.CertificateID DESC;
END
GO

CREATE PROCEDURE dbo.usp_tblMedicalCertificates_GetById
    @CertificateID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT mc.CertificateID, mc.CertificateNo, mc.AdmissionID, a.AdmissionNo,
           mc.PatientID, mc.Diagnosis, mc.Recommendations, mc.RestDays, mc.Purpose,
           mc.DoctorName, mc.DoctorSpecialty, mc.IssuedDate, mc.IssuedBy
    FROM dbo.tblMedicalCertificates mc
    JOIN dbo.tblAdmissions a ON a.AdmissionID = mc.AdmissionID
    WHERE mc.CertificateID = @CertificateID;
END
GO
