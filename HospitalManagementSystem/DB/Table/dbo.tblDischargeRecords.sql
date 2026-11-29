-- One permanent record per discharged admission. Written by usp_tblAdmissions_Discharge and never deleted.
CREATE TABLE dbo.tblDischargeRecords
(
    DischargeRecordID INT IDENTITY(1,1) NOT NULL,
    AdmissionID       INT               NOT NULL,
    PatientID         INT               NOT NULL,
    DischargeDate     DATETIME2(0)      NOT NULL,
    DischargeSummary  NVARCHAR(1000)    NULL,
    BillID            INT               NULL,
    AgreementID       INT               NULL,       -- set when the patient left under a promissory payment agreement
    SettledInFull     BIT               NOT NULL CONSTRAINT DF_tblDischargeRecords_Settled DEFAULT (0),
    DischargedBy      NVARCHAR(200)     NULL,
    CreatedAt         DATETIME2(0)      NOT NULL CONSTRAINT DF_tblDischargeRecords_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_tblDischargeRecords PRIMARY KEY CLUSTERED (DischargeRecordID),
    CONSTRAINT UQ_tblDischargeRecords_Admission UNIQUE (AdmissionID),
    CONSTRAINT FK_tblDischargeRecords_Admission FOREIGN KEY (AdmissionID) REFERENCES dbo.tblAdmissions (AdmissionID),
    CONSTRAINT FK_tblDischargeRecords_Patient FOREIGN KEY (PatientID) REFERENCES dbo.tblPatients (PatientID),
    CONSTRAINT FK_tblDischargeRecords_Bill FOREIGN KEY (BillID) REFERENCES dbo.tblBills (BillID),
    CONSTRAINT FK_tblDischargeRecords_Agreement FOREIGN KEY (AgreementID) REFERENCES dbo.tblDischargeAgreements (AgreementID)
);
GO
