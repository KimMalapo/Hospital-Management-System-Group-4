-- Diagnoses given during an admission (tblDiagnosisCodes is only the lookup list of codes).
CREATE TABLE dbo.tblDiagnoses
(
    DiagnosisID       INT IDENTITY(1,1) NOT NULL,
    AdmissionID       INT               NOT NULL,
    PatientID         INT               NOT NULL,
    DiagnosisCode     NVARCHAR(50)      NULL,       -- logical link to tblDiagnosisCodes.Code
    Description       NVARCHAR(1000)    NOT NULL,
    IsPrimary         BIT               NOT NULL CONSTRAINT DF_tblDiagnoses_IsPrimary DEFAULT (1),
    DiagnosedByUserID INT               NULL,
    DiagnosedBy       NVARCHAR(200)     NULL,
    DiagnosedAt       DATETIME2(0)      NOT NULL CONSTRAINT DF_tblDiagnoses_DiagnosedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_tblDiagnoses PRIMARY KEY CLUSTERED (DiagnosisID),
    CONSTRAINT FK_tblDiagnoses_Admission FOREIGN KEY (AdmissionID) REFERENCES dbo.tblAdmissions (AdmissionID),
    CONSTRAINT FK_tblDiagnoses_Patient FOREIGN KEY (PatientID) REFERENCES dbo.tblPatients (PatientID),
    CONSTRAINT FK_tblDiagnoses_Doctor FOREIGN KEY (DiagnosedByUserID) REFERENCES dbo.tblUsers (UserID)
);
GO
CREATE NONCLUSTERED INDEX IX_tblDiagnoses_Admission ON dbo.tblDiagnoses (AdmissionID);
GO
CREATE NONCLUSTERED INDEX IX_tblDiagnoses_Patient ON dbo.tblDiagnoses (PatientID);
GO
