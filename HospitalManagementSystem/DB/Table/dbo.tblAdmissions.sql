CREATE TABLE dbo.tblAdmissions
(
    AdmissionID            INT IDENTITY(1,1) NOT NULL,
    AdmissionNo            AS (N'ADM-' + RIGHT(N'000000' + CAST(AdmissionID AS NVARCHAR(10)), 6)) PERSISTED,
    PatientID              INT               NOT NULL,
    AssignmentID           INT               NULL,
    BedID                  INT               NULL,
    DepartmentCode         NVARCHAR(50)      NULL,
    DiagnosisCode          NVARCHAR(50)      NULL,
    Symptoms               NVARCHAR(1000)    NULL,
    Diagnosis              NVARCHAR(1000)    NULL,
    DoctorUserID           INT               NULL,
    AttendingPhysician     NVARCHAR(200)     NULL,
    DoctorSpecialty        NVARCHAR(100)     NULL,
    NurseUserID            INT               NULL,
    AppointedNurseID       AS (NurseUserID),   -- same value as NurseUserID, under the name used by the requirements
    AppointedNurse         NVARCHAR(200)     NULL,
    CompanionName          NVARCHAR(200)     NULL,
    CompanionRelation      NVARCHAR(50)      NULL,
    CompanionRelationOther NVARCHAR(100)     NULL,
    CompanionContact       NVARCHAR(50)      NULL,
    Reason                 NVARCHAR(500)     NULL,
    HasPaymentAgreement    BIT               NOT NULL CONSTRAINT DF_tblAdmissions_HasAgreement DEFAULT (0),
    Status                 NVARCHAR(20)      NOT NULL CONSTRAINT DF_tblAdmissions_Status DEFAULT (N'Admitted'),
    AdmitDate              DATETIME2(0)      NOT NULL CONSTRAINT DF_tblAdmissions_AdmitDate DEFAULT (SYSUTCDATETIME()),
    DischargeDate          DATETIME2(0)      NULL,
    DischargeSummary       NVARCHAR(1000)    NULL,
    CancelledBy            NVARCHAR(200)     NULL,
    CreatedBy              NVARCHAR(200)     NULL,
    CreatedAt              DATETIME2(0)      NOT NULL CONSTRAINT DF_tblAdmissions_CreatedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedAt              DATETIME2(0)      NULL,
    CONSTRAINT PK_tblAdmissions PRIMARY KEY CLUSTERED (AdmissionID),
    CONSTRAINT FK_tblAdmissions_Patient FOREIGN KEY (PatientID) REFERENCES dbo.tblPatients (PatientID),
    CONSTRAINT FK_tblAdmissions_Assignment FOREIGN KEY (AssignmentID) REFERENCES dbo.tblRoomAssignments (AssignmentID),
    CONSTRAINT FK_tblAdmissions_Bed FOREIGN KEY (BedID) REFERENCES dbo.tblBeds (BedID),
    CONSTRAINT FK_tblAdmissions_Doctor FOREIGN KEY (DoctorUserID) REFERENCES dbo.tblUsers (UserID),
    CONSTRAINT FK_tblAdmissions_Nurse FOREIGN KEY (NurseUserID) REFERENCES dbo.tblUsers (UserID),
    CONSTRAINT CK_tblAdmissions_Status CHECK (Status IN (N'Admitted', N'Discharged', N'Cancelled')),
    CONSTRAINT CK_tblAdmissions_Dates CHECK (DischargeDate IS NULL OR DischargeDate >= AdmitDate)
);
GO

CREATE UNIQUE NONCLUSTERED INDEX UQ_tblAdmissions_OneActivePerPatient
    ON dbo.tblAdmissions (PatientID) WHERE Status = N'Admitted';
GO