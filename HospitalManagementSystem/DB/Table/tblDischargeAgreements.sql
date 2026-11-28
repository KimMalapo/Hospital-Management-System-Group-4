CREATE TABLE dbo.tblDischargeAgreements
(
    AgreementID       INT IDENTITY(1,1) NOT NULL,
    AdmissionID       INT               NOT NULL,
    BillID            INT               NOT NULL,
    PatientID         INT               NOT NULL,
    RemainingBalance  DECIMAL(18,2)     NOT NULL,
    PromisedPayDate   DATE              NOT NULL,
    GuarantorName     NVARCHAR(200)     NOT NULL,
    GuarantorRelation NVARCHAR(100)     NULL,
    GuarantorContact  NVARCHAR(50)      NOT NULL,
    Terms             NVARCHAR(1000)    NULL,
    SignedBy          NVARCHAR(200)     NULL,
    CreatedAt         DATETIME2(0)      NOT NULL CONSTRAINT DF_tblDischargeAgreements_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_tblDischargeAgreements PRIMARY KEY CLUSTERED (AgreementID),
    CONSTRAINT FK_tblDischargeAgreements_Admission FOREIGN KEY (AdmissionID) REFERENCES dbo.tblAdmissions (AdmissionID),
    CONSTRAINT FK_tblDischargeAgreements_Bill FOREIGN KEY (BillID) REFERENCES dbo.tblBills (BillID)
);
GO