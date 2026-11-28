CREATE TABLE dbo.tblPatients
(
    PatientID        INT IDENTITY(1,1) NOT NULL,
    FirstName        NVARCHAR(100)     NOT NULL,
    LastName         NVARCHAR(100)     NOT NULL,
    DateOfBirth      DATE              NULL,
    Gender           NVARCHAR(20)      NULL,
    ContactNumber    NVARCHAR(30)      NULL,
    Address          NVARCHAR(400)     NULL,
    Email            NVARCHAR(200)     NULL,
    IsUnknownPatient BIT               NOT NULL CONSTRAINT DF_tblPatients_IsUnknown DEFAULT (0),
    IsActive         BIT               NOT NULL CONSTRAINT DF_tblPatients_IsActive DEFAULT (1),
    CreatedAt        DATETIME2(0)      NOT NULL CONSTRAINT DF_tblPatients_CreatedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedAt        DATETIME2(0)      NULL,
    CONSTRAINT PK_tblPatients PRIMARY KEY CLUSTERED (PatientID)
);
GO

CREATE NONCLUSTERED INDEX IX_tblPatients_Name
    ON dbo.tblPatients (LastName, FirstName)
    WHERE IsActive = 1;
GO

-- Only enforce unique Name + DOB for known patients
CREATE UNIQUE NONCLUSTERED INDEX UQ_tblPatients_Identity_Active
    ON dbo.tblPatients (LastName, FirstName, DateOfBirth)
    WHERE IsActive = 1 AND IsUnknownPatient = 0;
GO