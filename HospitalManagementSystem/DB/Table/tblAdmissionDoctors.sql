-- Extra doctors (specialists) on an admission, besides the attending doctor kept on tblAdmissions.
CREATE TABLE dbo.tblAdmissionDoctors
(
    AdmissionDoctorID INT IDENTITY(1,1) NOT NULL,
    AdmissionID       INT               NOT NULL,
    DoctorUserID      INT               NOT NULL,
    DoctorName        NVARCHAR(200)     NOT NULL,
    Specialty         NVARCHAR(100)     NULL,
    Reason            NVARCHAR(300)     NULL,   -- why the specialist was called
    AssignedBy        NVARCHAR(200)     NULL,
    AssignedAt        DATETIME2(0)      NOT NULL CONSTRAINT DF_tblAdmissionDoctors_AssignedAt DEFAULT (SYSUTCDATETIME()),
    RemovedAt         DATETIME2(0)      NULL,
    CONSTRAINT PK_tblAdmissionDoctors PRIMARY KEY CLUSTERED (AdmissionDoctorID),
    CONSTRAINT FK_tblAdmissionDoctors_Admission FOREIGN KEY (AdmissionID) REFERENCES dbo.tblAdmissions (AdmissionID),
    CONSTRAINT FK_tblAdmissionDoctors_Doctor FOREIGN KEY (DoctorUserID) REFERENCES dbo.tblUsers (UserID)
);
GO

CREATE UNIQUE NONCLUSTERED INDEX UQ_tblAdmissionDoctors_Active
    ON dbo.tblAdmissionDoctors (AdmissionID, DoctorUserID) WHERE RemovedAt IS NULL;
GO
