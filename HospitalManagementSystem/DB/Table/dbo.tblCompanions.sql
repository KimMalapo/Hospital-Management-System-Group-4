-- The person who came with the patient (or brought an unknown patient). One or more per admission.
CREATE TABLE dbo.tblCompanions
(
    CompanionID   INT IDENTITY(1,1) NOT NULL,
    AdmissionID   INT               NOT NULL,
    PatientID     INT               NOT NULL,
    FullName      NVARCHAR(200)     NOT NULL,
    Relation      NVARCHAR(20)      NOT NULL,       -- Family, Friend or Other
    RelationOther NVARCHAR(100)     NULL,           -- the "specify" text: required for Other, optional detail (Spouse, Parent...) for Family
    ContactNumber NVARCHAR(50)      NULL,
    CreatedAt     DATETIME2(0)      NOT NULL CONSTRAINT DF_tblCompanions_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_tblCompanions PRIMARY KEY CLUSTERED (CompanionID),
    CONSTRAINT FK_tblCompanions_Admission FOREIGN KEY (AdmissionID) REFERENCES dbo.tblAdmissions (AdmissionID),
    CONSTRAINT FK_tblCompanions_Patient FOREIGN KEY (PatientID) REFERENCES dbo.tblPatients (PatientID),
    CONSTRAINT CK_tblCompanions_Relation CHECK (Relation IN (N'Family', N'Friend', N'Other')),
    CONSTRAINT CK_tblCompanions_Other CHECK (Relation <> N'Other' OR LEN(LTRIM(RTRIM(ISNULL(RelationOther, N'')))) > 0)
);
GO
CREATE NONCLUSTERED INDEX IX_tblCompanions_Admission ON dbo.tblCompanions (AdmissionID);
GO
