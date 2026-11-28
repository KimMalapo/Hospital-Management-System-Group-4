CREATE TABLE dbo.tblMedicalCertificates
(
    CertificateID   INT IDENTITY(1,1) NOT NULL,
    CertificateNo   AS (N'MC-' + RIGHT(N'000000' + CAST(CertificateID AS NVARCHAR(10)), 6)) PERSISTED,
    AdmissionID     INT               NOT NULL,
    PatientID       INT               NOT NULL,
    Diagnosis       NVARCHAR(1000)    NOT NULL,
    Recommendations NVARCHAR(1000)    NULL,
    RestDays        INT               NULL,
    Purpose         NVARCHAR(300)     NULL,
    DoctorName      NVARCHAR(200)     NOT NULL,
    DoctorSpecialty NVARCHAR(100)     NULL,
    IssuedDate      DATETIME2(0)      NOT NULL CONSTRAINT DF_tblMedicalCertificates_IssuedDate DEFAULT (SYSUTCDATETIME()),
    IssuedBy        NVARCHAR(200)     NULL,
    CONSTRAINT PK_tblMedicalCertificates PRIMARY KEY CLUSTERED (CertificateID),
    CONSTRAINT FK_tblMedicalCertificates_Admission FOREIGN KEY (AdmissionID) REFERENCES dbo.tblAdmissions (AdmissionID),
    CONSTRAINT FK_tblMedicalCertificates_Patient FOREIGN KEY (PatientID) REFERENCES dbo.tblPatients (PatientID)
);
GO