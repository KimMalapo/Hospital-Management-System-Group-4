CREATE TABLE dbo.tblMedications
(
    MedicationID       INT IDENTITY(1,1) NOT NULL,
    AdmissionID        INT               NOT NULL,
    PatientID          INT               NOT NULL,
    DrugName           NVARCHAR(200)     NOT NULL,
    Dosage             NVARCHAR(100)     NOT NULL,
    Route              NVARCHAR(50)      NULL,      -- e.g. Oral, IV
    Frequency          NVARCHAR(100)     NOT NULL,  -- e.g. 3 times a day
    StartDate          DATE              NOT NULL CONSTRAINT DF_tblMedications_StartDate DEFAULT (CAST(SYSUTCDATETIME() AS DATE)),
    EndDate            DATE              NULL,
    Instructions       NVARCHAR(500)     NULL,
    PrescribedByUserID INT               NULL,
    PrescribedBy       NVARCHAR(200)     NOT NULL,
    Status             NVARCHAR(20)      NOT NULL CONSTRAINT DF_tblMedications_Status DEFAULT (N'Active'),
    StoppedReason      NVARCHAR(300)     NULL,
    StoppedAt          DATETIME2(0)      NULL,
    CreatedBy          NVARCHAR(200)     NULL,
    CreatedAt          DATETIME2(0)      NOT NULL CONSTRAINT DF_tblMedications_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_tblMedications PRIMARY KEY CLUSTERED (MedicationID),
    CONSTRAINT FK_tblMedications_Admission FOREIGN KEY (AdmissionID) REFERENCES dbo.tblAdmissions (AdmissionID),
    CONSTRAINT FK_tblMedications_Patient FOREIGN KEY (PatientID) REFERENCES dbo.tblPatients (PatientID),
    CONSTRAINT CK_tblMedications_Status CHECK (Status IN (N'Active', N'Stopped')),
    CONSTRAINT CK_tblMedications_Dates CHECK (EndDate IS NULL OR EndDate >= StartDate)
);
GO

CREATE NONCLUSTERED INDEX IX_tblMedications_Admission ON dbo.tblMedications (AdmissionID);
GO
