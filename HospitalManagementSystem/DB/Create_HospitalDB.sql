-- ============================================================================
-- Hospital Management System: create the whole database in one script.
-- Run in SSMS or Visual Studio (SQL Server Object Explorer): connect to the server, open this file, Execute.
-- It creates HospitalDB, every table, trigger and stored procedure, and the sample master data.
-- It stops by itself if HospitalDB already has the tables (it never drops or changes existing data).
-- To start over: DROP DATABASE HospitalDB first (this deletes all data), then run it again.
-- Demo logins (admin@hospital.com etc., password Hospital@123) are created by the app when it starts.
-- ============================================================================
SET NOCOUNT ON;
GO
IF DB_ID(N'HospitalDB') IS NULL CREATE DATABASE HospitalDB;
GO
USE HospitalDB;
GO
IF OBJECT_ID(N'dbo.tblPatients', N'U') IS NOT NULL
BEGIN
    PRINT N'HospitalDB already has tables. Nothing was changed. Drop the database first to start over.';
    SET NOEXEC ON;
END
GO

-- ---- Table/dbo.tblAuditLog.sql ----
GO
CREATE TABLE dbo.tblAuditLog
(
    AuditLogID    INT IDENTITY(1,1) NOT NULL,
    Username      NVARCHAR(200)  NULL,
    Action        NVARCHAR(50)   NOT NULL,
    TableName     NVARCHAR(200)  NOT NULL,
    KeyValues     NVARCHAR(1000) NULL,
    ChangedValues NVARCHAR(MAX)  NULL,
    CreatedAt     DATETIME2      NOT NULL CONSTRAINT DF_tblAuditLog_CreatedAt DEFAULT SYSUTCDATETIME(),
    CONSTRAINT PK_tblAuditLog PRIMARY KEY CLUSTERED (AuditLogID)
);
GO

CREATE NONCLUSTERED INDEX IX_tblAuditLog_Table_Created
    ON dbo.tblAuditLog (TableName, CreatedAt DESC);
GO

-- ---- Table/dbo.tblDiagnosisCodes.sql ----
GO
CREATE TABLE dbo.tblDiagnosisCodes
(
    DiagnosisCodeID INT IDENTITY(1,1) NOT NULL,
    Code NVARCHAR(50) NOT NULL,
    Description NVARCHAR(400) NOT NULL,
    Status NVARCHAR(50) NOT NULL CONSTRAINT DF_tblDiagnosisCodes_Status DEFAULT (N'Active'),
    Notes NVARCHAR(400) NULL,
    IsDeleted BIT NOT NULL CONSTRAINT DF_tblDiagnosisCodes_IsDeleted DEFAULT (0),
    LastUpdated DATETIME2(0) NULL,
    CONSTRAINT PK_tblDiagnosisCodes PRIMARY KEY CLUSTERED (DiagnosisCodeID)
);
GO

-- Code must be unique among active (non-deleted) rows so soft-deleted codes can be retained
CREATE UNIQUE NONCLUSTERED INDEX UQ_tblDiagnosisCodes_Code_Active
    ON dbo.tblDiagnosisCodes(Code) WHERE IsDeleted = 0;
GO

-- ---- Table/dbo.tblDrugCategories.sql ----
GO
CREATE TABLE dbo.tblDrugCategories
(
    DrugCategoryID INT IDENTITY(1,1) NOT NULL,
    Code NVARCHAR(50) NOT NULL,
    Name NVARCHAR(200) NOT NULL,
    Status NVARCHAR(50) NOT NULL CONSTRAINT DF_tblDrugCategories_Status DEFAULT (N'Active'),
    Notes NVARCHAR(400) NULL,
    IsDeleted BIT NOT NULL CONSTRAINT DF_tblDrugCategories_IsDeleted DEFAULT (0),
    LastUpdated DATETIME2(0) NULL,
    CONSTRAINT PK_tblDrugCategories PRIMARY KEY CLUSTERED (DrugCategoryID)
);
GO

-- Code must be unique among active (non-deleted) rows so soft-deleted codes can be retained
CREATE UNIQUE NONCLUSTERED INDEX UQ_tblDrugCategories_Code_Active
    ON dbo.tblDrugCategories(Code) WHERE IsDeleted = 0;
GO

-- ---- Table/dbo.tblRoomTypes.sql ----
GO
CREATE TABLE dbo.tblRoomTypes
(
    RoomTypeID INT IDENTITY(1,1) NOT NULL,
    Code NVARCHAR(50) NOT NULL,
    Name NVARCHAR(200) NOT NULL,
    Status NVARCHAR(50) NOT NULL CONSTRAINT DF_tblRoomTypes_Status DEFAULT (N'Active'),
    Notes NVARCHAR(400) NULL,
    IsDeleted BIT NOT NULL CONSTRAINT DF_tblRoomTypes_IsDeleted DEFAULT (0),
    LastUpdated DATETIME2(0) NULL,
    CONSTRAINT PK_tblRoomTypes PRIMARY KEY CLUSTERED (RoomTypeID)
);
GO

-- Code must be unique among active (non-deleted) rows so soft-deleted codes can be retained
CREATE UNIQUE NONCLUSTERED INDEX UQ_tblRoomTypes_Code_Active
    ON dbo.tblRoomTypes(Code) WHERE IsDeleted = 0;
GO

-- ---- Table/dbo.tblDepartmentTypes.sql ----
GO
CREATE TABLE dbo.tblDepartmentTypes
(
    DepartmentTypeID INT IDENTITY(1,1) NOT NULL,
    Code NVARCHAR(50) NOT NULL,
    Name NVARCHAR(200) NOT NULL,
    Status NVARCHAR(50) NOT NULL CONSTRAINT DF_tblDepartmentTypes_Status DEFAULT (N'Active'),
    Notes NVARCHAR(400) NULL,
    IsDeleted BIT NOT NULL CONSTRAINT DF_tblDepartmentTypes_IsDeleted DEFAULT (0),
    LastUpdated DATETIME2(0) NULL,
    CONSTRAINT PK_tblDepartmentTypes PRIMARY KEY CLUSTERED (DepartmentTypeID)
);
GO

-- Code must be unique among active (non-deleted) rows so soft-deleted codes can be retained
CREATE UNIQUE NONCLUSTERED INDEX UQ_tblDepartmentTypes_Code_Active
    ON dbo.tblDepartmentTypes(Code) WHERE IsDeleted = 0;
GO

-- ---- Table/dbo.tblUsers.sql ----
GO
CREATE TABLE dbo.tblUsers
(
    UserID       INT IDENTITY(1,1) NOT NULL,
    FullName     NVARCHAR(150)     NOT NULL,
    Email        NVARCHAR(200)     NOT NULL,
    PasswordHash NVARCHAR(256)     NOT NULL,
    Role         NVARCHAR(30)      NOT NULL CONSTRAINT DF_tblUsers_Role DEFAULT (N'Staff'),
    Specialty    NVARCHAR(100)     NULL, -- populated when Role = 'Doctor'
    IsActive     BIT               NOT NULL CONSTRAINT DF_tblUsers_IsActive DEFAULT (1),
    CreatedAt    DATETIME2(0)      NOT NULL CONSTRAINT DF_tblUsers_CreatedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedAt    DATETIME2(0)      NULL,
    CONSTRAINT PK_tblUsers PRIMARY KEY CLUSTERED (UserID),
    CONSTRAINT UQ_tblUsers_Email UNIQUE (Email),
    CONSTRAINT CK_tblUsers_Role CHECK (Role IN (N'Admin', N'Staff', N'Doctor', N'Nurse'))
);
GO
GO

-- ---- Table/dbo.tblPatients.sql ----
GO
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
GO

-- ---- Table/dbo.tblRooms.sql ----
GO
CREATE TABLE dbo.tblRooms
(
    RoomNo    NVARCHAR(20)  NOT NULL,                 -- e.g. '101', 'ICU-A'
    RoomType  NVARCHAR(50)  NOT NULL,                 -- logical link to tblRoomTypes.Code
    Rate      DECIMAL(10,2) NOT NULL CONSTRAINT DF_tblRooms_Rate DEFAULT (0),
    Capacity  INT           NOT NULL CONSTRAINT DF_tblRooms_Capacity DEFAULT (1),
    Status    NVARCHAR(30)  NOT NULL CONSTRAINT DF_tblRooms_Status DEFAULT (N'Available'),
    IsActive  BIT           NOT NULL CONSTRAINT DF_tblRooms_IsActive DEFAULT (1),
    CreatedAt DATETIME2(0)  NOT NULL CONSTRAINT DF_tblRooms_CreatedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2(0)  NULL,
    CONSTRAINT PK_tblRooms PRIMARY KEY CLUSTERED (RoomNo),
    CONSTRAINT CK_tblRooms_Rate CHECK (Rate >= 0),
    CONSTRAINT CK_tblRooms_Capacity CHECK (Capacity > 0),
    CONSTRAINT CK_tblRooms_Status CHECK (Status IN (N'Available', N'Occupied', N'Maintenance', N'Reserved'))
);
GO

-- Index for the logical FK (RoomType stores the Code value)
CREATE NONCLUSTERED INDEX IX_tblRooms_RoomType
    ON dbo.tblRooms (RoomType)
    WHERE IsActive = 1;
GO

-- ---- Table/dbo.tblRoomAssignments.sql ----
GO
CREATE TABLE dbo.tblRoomAssignments
(
    AssignmentID  INT IDENTITY(1,1) NOT NULL,
    PatientID     INT               NOT NULL,
    RoomNo        NVARCHAR(20)      NOT NULL,
    BedNo         NVARCHAR(20)      NULL, -- e.g., 'Bed 1', 'Bed 2'
    AdmitDate     DATETIME2(0)      NOT NULL CONSTRAINT DF_tblRoomAssignments_AdmitDate DEFAULT (SYSUTCDATETIME()),
    DischargeDate DATETIME2(0)      NULL,
    Notes         NVARCHAR(500)     NULL,
    CreatedBy     NVARCHAR(200)     NULL,
    CreatedAt     DATETIME2(0)      NOT NULL CONSTRAINT DF_tblRoomAssignments_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_tblRoomAssignments PRIMARY KEY CLUSTERED (AssignmentID),
    CONSTRAINT FK_tblRoomAssignments_Patient FOREIGN KEY (PatientID) REFERENCES dbo.tblPatients (PatientID),
    CONSTRAINT FK_tblRoomAssignments_Room FOREIGN KEY (RoomNo) REFERENCES dbo.tblRooms (RoomNo)
);
GO

CREATE UNIQUE NONCLUSTERED INDEX UQ_tblRoomAssignments_ActiveBed
    ON dbo.tblRoomAssignments (RoomNo, BedNo)
    WHERE DischargeDate IS NULL AND BedNo IS NOT NULL;
GO
GO

-- ---- Table/dbo.tblAdmissions.sql ----
GO
CREATE TABLE dbo.tblAdmissions
(
    AdmissionID            INT IDENTITY(1,1) NOT NULL,
    AdmissionNo            AS (N'ADM-' + RIGHT(N'000000' + CAST(AdmissionID AS NVARCHAR(10)), 6)) PERSISTED,
    PatientID              INT               NOT NULL,
    AssignmentID           INT               NULL,
    DepartmentCode         NVARCHAR(50)      NULL,
    DiagnosisCode          NVARCHAR(50)      NULL,
    Symptoms               NVARCHAR(1000)    NULL,
    Diagnosis              NVARCHAR(1000)    NULL,
    DoctorUserID           INT               NULL,
    AttendingPhysician     NVARCHAR(200)     NULL,
    DoctorSpecialty        NVARCHAR(100)     NULL,
    NurseUserID            INT               NULL,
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
    CONSTRAINT FK_tblAdmissions_Doctor FOREIGN KEY (DoctorUserID) REFERENCES dbo.tblUsers (UserID),
    CONSTRAINT FK_tblAdmissions_Nurse FOREIGN KEY (NurseUserID) REFERENCES dbo.tblUsers (UserID),
    CONSTRAINT CK_tblAdmissions_Status CHECK (Status IN (N'Admitted', N'Discharged', N'Cancelled')),
    CONSTRAINT CK_tblAdmissions_Dates CHECK (DischargeDate IS NULL OR DischargeDate >= AdmitDate)
);
GO

CREATE UNIQUE NONCLUSTERED INDEX UQ_tblAdmissions_OneActivePerPatient
    ON dbo.tblAdmissions (PatientID) WHERE Status = N'Admitted';
GO
GO

-- ---- Table/dbo.tblServices.sql ----
GO
CREATE TABLE dbo.tblServices
(
    ServiceID        INT            IDENTITY(1,1) NOT NULL,
    Code             NVARCHAR(50)   NOT NULL,
    Name             NVARCHAR(200)  NOT NULL,
    Category         NVARCHAR(50)   NOT NULL,
    DrugCategoryCode NVARCHAR(50)   NULL,          -- only for Medication; logical link to tblDrugCategories.Code
    UnitPrice        DECIMAL(10,2)  NOT NULL,
    IsActive         BIT            NOT NULL CONSTRAINT DF_tblServices_IsActive DEFAULT (1),
    CreatedAt        DATETIME2(0)   NOT NULL CONSTRAINT DF_tblServices_CreatedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedAt        DATETIME2(0)   NULL,
    CONSTRAINT PK_tblServices PRIMARY KEY CLUSTERED (ServiceID),
    CONSTRAINT CK_tblServices_Price CHECK (UnitPrice >= 0),
    CONSTRAINT CK_tblServices_Category CHECK (Category IN
        (N'Consultation', N'Laboratory', N'Imaging', N'Procedure', N'Medication', N'Supply', N'Other'))
);
GO

-- Codes are unique among active services so a retired code can be reused
CREATE UNIQUE NONCLUSTERED INDEX UQ_tblServices_Code_Active
    ON dbo.tblServices (Code) WHERE IsActive = 1;
GO
CREATE NONCLUSTERED INDEX IX_tblServices_Name ON dbo.tblServices (Name);
GO

-- ---- Table/dbo.tblAdmissionCharges.sql ----
GO
CREATE TABLE dbo.tblAdmissionCharges
(
    ChargeID    INT            IDENTITY(1,1) NOT NULL,
    AdmissionID INT            NOT NULL,
    ServiceID   INT            NOT NULL,
    Description NVARCHAR(200)  NOT NULL,          -- copy of the service name at the time of charging
    Quantity    INT            NOT NULL,
    UnitPrice   DECIMAL(10,2)  NOT NULL,          -- copy of the price at the time of charging
    LineTotal   AS (CONVERT(DECIMAL(12,2), Quantity * UnitPrice)) PERSISTED,
    ChargedAt   DATETIME2(0)   NOT NULL CONSTRAINT DF_tblAdmissionCharges_ChargedAt DEFAULT (SYSUTCDATETIME()),
    ChargedBy   NVARCHAR(200)  NULL,
    IsVoided    BIT            NOT NULL CONSTRAINT DF_tblAdmissionCharges_IsVoided DEFAULT (0),
    VoidReason  NVARCHAR(300)  NULL,
    VoidedBy    NVARCHAR(200)  NULL,
    VoidedAt    DATETIME2(0)   NULL,
    CONSTRAINT PK_tblAdmissionCharges PRIMARY KEY CLUSTERED (ChargeID),
    CONSTRAINT FK_tblAdmissionCharges_Admission FOREIGN KEY (AdmissionID) REFERENCES dbo.tblAdmissions (AdmissionID),
    CONSTRAINT FK_tblAdmissionCharges_Service FOREIGN KEY (ServiceID) REFERENCES dbo.tblServices (ServiceID),
    CONSTRAINT CK_tblAdmissionCharges_Qty CHECK (Quantity > 0),
    CONSTRAINT CK_tblAdmissionCharges_Price CHECK (UnitPrice >= 0),
    CONSTRAINT CK_tblAdmissionCharges_Void CHECK (IsVoided = 0 OR VoidReason IS NOT NULL)
);
GO
CREATE NONCLUSTERED INDEX IX_tblAdmissionCharges_Admission ON dbo.tblAdmissionCharges (AdmissionID, IsVoided);
GO

-- ---- Table/dbo.tblBills.sql ----
GO
CREATE TABLE dbo.tblBills
(
    BillID          INT            IDENTITY(1,1) NOT NULL,
    BillNo          AS (N'BILL-' + RIGHT(N'000000' + CAST(BillID AS NVARCHAR(10)), 6)) PERSISTED,
    AdmissionID     INT            NOT NULL,
    RoomCharges     DECIMAL(12,2)  NOT NULL CONSTRAINT DF_tblBills_RoomCharges DEFAULT (0),
    ServiceCharges  DECIMAL(12,2)  NOT NULL CONSTRAINT DF_tblBills_ServiceCharges DEFAULT (0),
    Discount        DECIMAL(12,2)  NOT NULL CONSTRAINT DF_tblBills_Discount DEFAULT (0),
    DiscountReason  NVARCHAR(300)  NULL,
    TotalAmount     AS (RoomCharges + ServiceCharges - Discount) PERSISTED,
    AmountPaid      DECIMAL(12,2)  NOT NULL CONSTRAINT DF_tblBills_AmountPaid DEFAULT (0),   -- kept in step by the payment procedures
    Balance         AS (RoomCharges + ServiceCharges - Discount - AmountPaid) PERSISTED,
    Status          NVARCHAR(20)   NOT NULL CONSTRAINT DF_tblBills_Status DEFAULT (N'Open'),
    GeneratedAt     DATETIME2(0)   NOT NULL CONSTRAINT DF_tblBills_GeneratedAt DEFAULT (SYSUTCDATETIME()),
    GeneratedBy     NVARCHAR(200)  NULL,
    VoidReason      NVARCHAR(300)  NULL,
    VoidedBy        NVARCHAR(200)  NULL,
    VoidedAt        DATETIME2(0)   NULL,
    CONSTRAINT PK_tblBills PRIMARY KEY CLUSTERED (BillID),
    CONSTRAINT FK_tblBills_Admission FOREIGN KEY (AdmissionID) REFERENCES dbo.tblAdmissions (AdmissionID),
    CONSTRAINT CK_tblBills_Amounts CHECK (RoomCharges >= 0 AND ServiceCharges >= 0 AND Discount >= 0 AND AmountPaid >= 0),
    CONSTRAINT CK_tblBills_DiscountMax CHECK (Discount <= RoomCharges + ServiceCharges),
    CONSTRAINT CK_tblBills_NoOverpay CHECK (AmountPaid <= RoomCharges + ServiceCharges - Discount),
    CONSTRAINT CK_tblBills_Status CHECK (Status IN (N'Open', N'PartiallyPaid', N'Paid', N'Voided'))
);
GO

-- Only one live (not voided) bill per admission
CREATE UNIQUE NONCLUSTERED INDEX UQ_tblBills_OneLivePerAdmission
    ON dbo.tblBills (AdmissionID) WHERE Status <> N'Voided';
GO
CREATE NONCLUSTERED INDEX IX_tblBills_Status ON dbo.tblBills (Status);
GO

CREATE TABLE dbo.tblBillItems
(
    BillItemID  INT            IDENTITY(1,1) NOT NULL,
    BillID      INT            NOT NULL,
    ItemType    NVARCHAR(20)   NOT NULL,          -- Room or Service
    Description NVARCHAR(300)  NOT NULL,
    Quantity    INT            NOT NULL,
    UnitPrice   DECIMAL(10,2)  NOT NULL,
    Amount      DECIMAL(12,2)  NOT NULL,
    CONSTRAINT PK_tblBillItems PRIMARY KEY CLUSTERED (BillItemID),
    CONSTRAINT FK_tblBillItems_Bill FOREIGN KEY (BillID) REFERENCES dbo.tblBills (BillID),
    CONSTRAINT CK_tblBillItems_Type CHECK (ItemType IN (N'Room', N'Service')),
    CONSTRAINT CK_tblBillItems_Qty CHECK (Quantity > 0)
);
GO
CREATE NONCLUSTERED INDEX IX_tblBillItems_Bill ON dbo.tblBillItems (BillID);
GO

-- ---- Table/dbo.tblPayments.sql ----
GO
CREATE TABLE dbo.tblPayments
(
    PaymentID   INT            IDENTITY(1,1) NOT NULL,
    ReceiptNo   AS (N'RCPT-' + RIGHT(N'000000' + CAST(PaymentID AS NVARCHAR(10)), 6)) PERSISTED,
    BillID      INT            NOT NULL,
    PaymentDate DATETIME2(0)   NOT NULL CONSTRAINT DF_tblPayments_PaymentDate DEFAULT (SYSUTCDATETIME()),
    Amount      DECIMAL(12,2)  NOT NULL,
    Method      NVARCHAR(30)   NOT NULL,
    ReferenceNo NVARCHAR(100)  NULL,
    ReceivedBy  NVARCHAR(200)  NULL,
    Status      NVARCHAR(20)   NOT NULL CONSTRAINT DF_tblPayments_Status DEFAULT (N'Posted'),
    VoidReason  NVARCHAR(300)  NULL,
    VoidedBy    NVARCHAR(200)  NULL,
    VoidedAt    DATETIME2(0)   NULL,
    CONSTRAINT PK_tblPayments PRIMARY KEY CLUSTERED (PaymentID),
    CONSTRAINT FK_tblPayments_Bill FOREIGN KEY (BillID) REFERENCES dbo.tblBills (BillID),
    CONSTRAINT CK_tblPayments_Amount CHECK (Amount > 0),
    CONSTRAINT CK_tblPayments_Method CHECK (Method IN (N'Cash', N'Card', N'GCash', N'Bank Transfer', N'Insurance')),
    CONSTRAINT CK_tblPayments_Status CHECK (Status IN (N'Posted', N'Voided')),
    CONSTRAINT CK_tblPayments_Reference CHECK (Method = N'Cash' OR (ReferenceNo IS NOT NULL AND LEN(LTRIM(RTRIM(ReferenceNo))) > 0)),
    CONSTRAINT CK_tblPayments_Void CHECK (Status <> N'Voided' OR VoidReason IS NOT NULL)
);
GO
CREATE NONCLUSTERED INDEX IX_tblPayments_Bill ON dbo.tblPayments (BillID, Status);
GO
CREATE NONCLUSTERED INDEX IX_tblPayments_Date ON dbo.tblPayments (PaymentDate);
GO

-- ---- Trigger/dbo.tblDiagnosisCodes_Triggers.sql ----
GO
CREATE TRIGGER dbo.trg_tblDiagnosisCodes_Insert ON dbo.tblDiagnosisCodes AFTER INSERT AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'INSERT', N'tblDiagnosisCodes',
           N'DiagnosisCodeID=' + CAST(i.DiagnosisCodeID AS NVARCHAR(50)),
           N'Code=' + ISNULL(i.Code,N'') + N';Description=' + ISNULL(i.Description,N'') +
           N';Status=' + ISNULL(i.Status,N'') + N';IsDeleted=' + CAST(ISNULL(i.IsDeleted,0) AS NVARCHAR(10))
    FROM inserted i;
END
GO

CREATE TRIGGER dbo.trg_tblDiagnosisCodes_Update ON dbo.tblDiagnosisCodes AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'UPDATE', N'tblDiagnosisCodes',
           N'DiagnosisCodeID=' + CAST(i.DiagnosisCodeID AS NVARCHAR(50)),
           N'Description: ' + ISNULL(d.Description,N'') + N' -> ' + ISNULL(i.Description,N'') +
           N';Status: ' + ISNULL(d.Status,N'') + N' -> ' + ISNULL(i.Status,N'') +
           N';IsDeleted: ' + CAST(ISNULL(d.IsDeleted,0) AS NVARCHAR(10)) + N' -> ' + CAST(ISNULL(i.IsDeleted,0) AS NVARCHAR(10))
    FROM inserted i INNER JOIN deleted d ON i.DiagnosisCodeID = d.DiagnosisCodeID;
END
GO

CREATE TRIGGER dbo.trg_tblDiagnosisCodes_Delete ON dbo.tblDiagnosisCodes AFTER DELETE AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'DELETE', N'tblDiagnosisCodes',
           N'DiagnosisCodeID=' + CAST(d.DiagnosisCodeID AS NVARCHAR(50)),
           N'Code=' + ISNULL(d.Code,N'') + N';Description=' + ISNULL(d.Description,N'')
    FROM deleted d;
END
GO
GO

-- ---- Trigger/dbo.tblDrugCategories_Triggers.sql ----
GO
CREATE TRIGGER dbo.trg_tblDrugCategories_Insert ON dbo.tblDrugCategories AFTER INSERT AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'INSERT', N'tblDrugCategories',
           N'DrugCategoryID=' + CAST(i.DrugCategoryID AS NVARCHAR(50)),
           N'Code=' + ISNULL(i.Code,N'') + N';Name=' + ISNULL(i.Name,N'') + N';Status=' + ISNULL(i.Status,N'')
    FROM inserted i;
END
GO

CREATE TRIGGER dbo.trg_tblDrugCategories_Update ON dbo.tblDrugCategories AFTER UPDATE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'UPDATE', N'tblDrugCategories',
           N'DrugCategoryID=' + CAST(i.DrugCategoryID AS NVARCHAR(50)),
           N'Name: ' + ISNULL(d.Name,N'') + N' -> ' + ISNULL(i.Name,N'') +
           N';Status: ' + ISNULL(d.Status,N'') + N' -> ' + ISNULL(i.Status,N'') +
           N';IsDeleted: ' + CAST(ISNULL(d.IsDeleted,0) AS NVARCHAR(10)) + N' -> ' + CAST(ISNULL(i.IsDeleted,0) AS NVARCHAR(10))
    FROM inserted i INNER JOIN deleted d ON i.DrugCategoryID = d.DrugCategoryID;
END
GO

CREATE TRIGGER dbo.trg_tblDrugCategories_Delete ON dbo.tblDrugCategories AFTER DELETE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'DELETE', N'tblDrugCategories',
           N'DrugCategoryID=' + CAST(d.DrugCategoryID AS NVARCHAR(50)),
           N'Code=' + ISNULL(d.Code,N'') + N';Name=' + ISNULL(d.Name,N'')
    FROM deleted d;
END
GO
GO

-- ---- Trigger/dbo.tblRoomTypes_Triggers.sql ----
GO
CREATE TRIGGER dbo.trg_tblRoomTypes_Insert ON dbo.tblRoomTypes AFTER INSERT AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'INSERT', N'tblRoomTypes',
           N'RoomTypeID=' + CAST(i.RoomTypeID AS NVARCHAR(50)),
           N'Code=' + ISNULL(i.Code,N'') + N';Name=' + ISNULL(i.Name,N'') + N';Status=' + ISNULL(i.Status,N'')
    FROM inserted i;
END
GO

CREATE TRIGGER dbo.trg_tblRoomTypes_Update ON dbo.tblRoomTypes AFTER UPDATE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'UPDATE', N'tblRoomTypes',
           N'RoomTypeID=' + CAST(i.RoomTypeID AS NVARCHAR(50)),
           N'Name: ' + ISNULL(d.Name,N'') + N' -> ' + ISNULL(i.Name,N'') +
           N';Status: ' + ISNULL(d.Status,N'') + N' -> ' + ISNULL(i.Status,N'') +
           N';IsDeleted: ' + CAST(ISNULL(d.IsDeleted,0) AS NVARCHAR(10)) + N' -> ' + CAST(ISNULL(i.IsDeleted,0) AS NVARCHAR(10))
    FROM inserted i INNER JOIN deleted d ON i.RoomTypeID = d.RoomTypeID;
END
GO

CREATE TRIGGER dbo.trg_tblRoomTypes_Delete ON dbo.tblRoomTypes AFTER DELETE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'DELETE', N'tblRoomTypes',
           N'RoomTypeID=' + CAST(d.RoomTypeID AS NVARCHAR(50)),
           N'Code=' + ISNULL(d.Code,N'') + N';Name=' + ISNULL(d.Name,N'')
    FROM deleted d;
END
GO
GO

-- ---- Trigger/dbo.tblDepartmentTypes_Triggers.sql ----
GO
CREATE TRIGGER dbo.trg_tblDepartmentTypes_Insert ON dbo.tblDepartmentTypes AFTER INSERT AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'INSERT', N'tblDepartmentTypes',
           N'DepartmentTypeID=' + CAST(i.DepartmentTypeID AS NVARCHAR(50)),
           N'Code=' + ISNULL(i.Code,N'') + N';Name=' + ISNULL(i.Name,N'') + N';Status=' + ISNULL(i.Status,N'')
    FROM inserted i;
END
GO

CREATE TRIGGER dbo.trg_tblDepartmentTypes_Update ON dbo.tblDepartmentTypes AFTER UPDATE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'UPDATE', N'tblDepartmentTypes',
           N'DepartmentTypeID=' + CAST(i.DepartmentTypeID AS NVARCHAR(50)),
           N'Name: ' + ISNULL(d.Name,N'') + N' -> ' + ISNULL(i.Name,N'') +
           N';Status: ' + ISNULL(d.Status,N'') + N' -> ' + ISNULL(i.Status,N'') +
           N';IsDeleted: ' + CAST(ISNULL(d.IsDeleted,0) AS NVARCHAR(10)) + N' -> ' + CAST(ISNULL(i.IsDeleted,0) AS NVARCHAR(10))
    FROM inserted i INNER JOIN deleted d ON i.DepartmentTypeID = d.DepartmentTypeID;
END
GO

CREATE TRIGGER dbo.trg_tblDepartmentTypes_Delete ON dbo.tblDepartmentTypes AFTER DELETE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'DELETE', N'tblDepartmentTypes',
           N'DepartmentTypeID=' + CAST(d.DepartmentTypeID AS NVARCHAR(50)),
           N'Code=' + ISNULL(d.Code,N'') + N';Name=' + ISNULL(d.Name,N'')
    FROM deleted d;
END
GO
GO

-- ---- Trigger/dbo.tblPatients_Triggers.sql ----
GO
CREATE TRIGGER dbo.trg_tblPatients_Insert ON dbo.tblPatients AFTER INSERT AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'INSERT', N'tblPatients',
           N'PatientID=' + CAST(i.PatientID AS NVARCHAR(50)),
           N'Name=' + ISNULL(i.FirstName,N'') + N' ' + ISNULL(i.LastName,N'') +
           N';Gender=' + ISNULL(i.Gender,N'') + N';IsActive=' + CAST(ISNULL(i.IsActive,1) AS NVARCHAR(10))
    FROM inserted i;
END
GO

CREATE TRIGGER dbo.trg_tblPatients_Update ON dbo.tblPatients AFTER UPDATE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'UPDATE', N'tblPatients',
           N'PatientID=' + CAST(i.PatientID AS NVARCHAR(50)),
           N'Name: ' + ISNULL(d.FirstName,N'') + N' ' + ISNULL(d.LastName,N'') +
           N' -> ' + ISNULL(i.FirstName,N'') + N' ' + ISNULL(i.LastName,N'') +
           N';IsActive: ' + CAST(ISNULL(d.IsActive,1) AS NVARCHAR(10)) + N' -> ' + CAST(ISNULL(i.IsActive,1) AS NVARCHAR(10))
    FROM inserted i INNER JOIN deleted d ON i.PatientID = d.PatientID;
END
GO

CREATE TRIGGER dbo.trg_tblPatients_Delete ON dbo.tblPatients AFTER DELETE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'DELETE', N'tblPatients',
           N'PatientID=' + CAST(d.PatientID AS NVARCHAR(50)),
           N'Name=' + ISNULL(d.FirstName,N'') + N' ' + ISNULL(d.LastName,N'')
    FROM deleted d;
END
GO
GO

-- ---- Trigger/dbo.tblRooms_Triggers.sql ----
GO
CREATE TRIGGER dbo.trg_tblRooms_Insert ON dbo.tblRooms AFTER INSERT AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'INSERT', N'tblRooms',
           N'RoomNo=' + ISNULL(i.RoomNo,N''),
           N'RoomType=' + ISNULL(i.RoomType,N'') + N';Rate=' + CAST(i.Rate AS NVARCHAR(30)) +
           N';Status=' + ISNULL(i.Status,N'')
    FROM inserted i;
END
GO

CREATE TRIGGER dbo.trg_tblRooms_Update ON dbo.tblRooms AFTER UPDATE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'UPDATE', N'tblRooms',
           N'RoomNo=' + ISNULL(i.RoomNo,N''),
           N'RoomType: ' + ISNULL(d.RoomType,N'') + N' -> ' + ISNULL(i.RoomType,N'') +
           N';Status: ' + ISNULL(d.Status,N'') + N' -> ' + ISNULL(i.Status,N'') +
           N';Rate: ' + CAST(d.Rate AS NVARCHAR(30)) + N' -> ' + CAST(i.Rate AS NVARCHAR(30))
    FROM inserted i INNER JOIN deleted d ON i.RoomNo = d.RoomNo;
END
GO

CREATE TRIGGER dbo.trg_tblRooms_Delete ON dbo.tblRooms AFTER DELETE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'DELETE', N'tblRooms',
           N'RoomNo=' + ISNULL(d.RoomNo,N''),
           N'RoomType=' + ISNULL(d.RoomType,N'') + N';Status=' + ISNULL(d.Status,N'')
    FROM deleted d;
END
GO
GO

-- ---- Trigger/dbo.tblRoomAssignments_Triggers.sql ----
GO
CREATE TRIGGER dbo.trg_tblRoomAssignments_Insert ON dbo.tblRoomAssignments AFTER INSERT AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'INSERT', N'tblRoomAssignments',
           N'AssignmentID=' + CAST(i.AssignmentID AS NVARCHAR(50)),
           N'PatientID=' + CAST(i.PatientID AS NVARCHAR(50)) + N';RoomNo=' + ISNULL(i.RoomNo,N'') +
           N';AdmitDate=' + CONVERT(NVARCHAR(30), i.AdmitDate, 126)
    FROM inserted i;
END
GO

CREATE TRIGGER dbo.trg_tblRoomAssignments_Update ON dbo.tblRoomAssignments AFTER UPDATE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'UPDATE', N'tblRoomAssignments',
           N'AssignmentID=' + CAST(i.AssignmentID AS NVARCHAR(50)),
           N'DischargeDate: ' + ISNULL(CONVERT(NVARCHAR(30), d.DischargeDate, 126), N'NULL') +
           N' -> ' + ISNULL(CONVERT(NVARCHAR(30), i.DischargeDate, 126), N'NULL')
    FROM inserted i INNER JOIN deleted d ON i.AssignmentID = d.AssignmentID;
END
GO

CREATE TRIGGER dbo.trg_tblRoomAssignments_Delete ON dbo.tblRoomAssignments AFTER DELETE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'DELETE', N'tblRoomAssignments',
           N'AssignmentID=' + CAST(d.AssignmentID AS NVARCHAR(50)),
           N'PatientID=' + CAST(d.PatientID AS NVARCHAR(50)) + N';RoomNo=' + ISNULL(d.RoomNo,N'')
    FROM deleted d;
END
GO
GO

-- ---- Trigger/dbo.tblUsers_Triggers.sql ----
GO
CREATE TRIGGER dbo.trg_tblUsers_Insert ON dbo.tblUsers AFTER INSERT AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'INSERT', N'tblUsers',
           N'UserID=' + CAST(i.UserID AS NVARCHAR(50)),
           N'Email=' + ISNULL(i.Email,N'') + N';Role=' + ISNULL(i.Role,N'')
    FROM inserted i;
END
GO

CREATE TRIGGER dbo.trg_tblUsers_Update ON dbo.tblUsers AFTER UPDATE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'UPDATE', N'tblUsers',
           N'UserID=' + CAST(i.UserID AS NVARCHAR(50)),
           N'Role: ' + ISNULL(d.Role,N'') + N' -> ' + ISNULL(i.Role,N'') +
           N';IsActive: ' + CAST(ISNULL(d.IsActive,1) AS NVARCHAR(10)) + N' -> ' + CAST(ISNULL(i.IsActive,1) AS NVARCHAR(10))
    FROM inserted i INNER JOIN deleted d ON i.UserID = d.UserID;
END
GO
GO

-- ---- Trigger/dbo.tblServices_Triggers.sql ----
GO
CREATE TRIGGER dbo.trg_tblServices_Insert ON dbo.tblServices AFTER INSERT AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'INSERT', N'tblServices',
           N'ServiceID=' + CAST(i.ServiceID AS NVARCHAR(20)),
           N'Code=' + ISNULL(CAST(i.Code AS NVARCHAR(100)),N'') + N';' + N'Name=' + ISNULL(CAST(i.Name AS NVARCHAR(100)),N'') + N';' + N'Category=' + ISNULL(CAST(i.Category AS NVARCHAR(100)),N'') + N';' + N'UnitPrice=' + ISNULL(CAST(i.UnitPrice AS NVARCHAR(100)),N'') + N';' + N'IsActive=' + ISNULL(CAST(i.IsActive AS NVARCHAR(100)),N'')
    FROM inserted i;
END
GO

CREATE TRIGGER dbo.trg_tblServices_Update ON dbo.tblServices AFTER UPDATE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'UPDATE', N'tblServices',
           N'ServiceID=' + CAST(i.ServiceID AS NVARCHAR(20)),
           N'Code: ' + ISNULL(CAST(d.Code AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.Code AS NVARCHAR(100)),N'') + N';' + N'Name: ' + ISNULL(CAST(d.Name AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.Name AS NVARCHAR(100)),N'') + N';' + N'Category: ' + ISNULL(CAST(d.Category AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.Category AS NVARCHAR(100)),N'') + N';' + N'UnitPrice: ' + ISNULL(CAST(d.UnitPrice AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.UnitPrice AS NVARCHAR(100)),N'') + N';' + N'IsActive: ' + ISNULL(CAST(d.IsActive AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.IsActive AS NVARCHAR(100)),N'')
    FROM inserted i INNER JOIN deleted d ON i.ServiceID = d.ServiceID;
END
GO

CREATE TRIGGER dbo.trg_tblServices_Delete ON dbo.tblServices AFTER DELETE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'DELETE', N'tblServices',
           N'ServiceID=' + CAST(d.ServiceID AS NVARCHAR(20)),
           N'Code=' + ISNULL(CAST(d.Code AS NVARCHAR(100)),N'') + N';' + N'Name=' + ISNULL(CAST(d.Name AS NVARCHAR(100)),N'') + N';' + N'UnitPrice=' + ISNULL(CAST(d.UnitPrice AS NVARCHAR(100)),N'')
    FROM deleted d;
END
GO

-- ---- Trigger/dbo.tblAdmissions_Triggers.sql ----
GO
CREATE TRIGGER dbo.trg_tblAdmissions_Insert ON dbo.tblAdmissions AFTER INSERT AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'INSERT', N'tblAdmissions',
           N'AdmissionID=' + CAST(i.AdmissionID AS NVARCHAR(20)),
           N'PatientID=' + ISNULL(CAST(i.PatientID AS NVARCHAR(100)),N'') + N';' + N'AssignmentID=' + ISNULL(CAST(i.AssignmentID AS NVARCHAR(100)),N'') + N';' + N'DepartmentCode=' + ISNULL(CAST(i.DepartmentCode AS NVARCHAR(100)),N'') + N';' + N'DiagnosisCode=' + ISNULL(CAST(i.DiagnosisCode AS NVARCHAR(100)),N'') + N';' + N'Status=' + ISNULL(CAST(i.Status AS NVARCHAR(100)),N'')
    FROM inserted i;
END
GO

CREATE TRIGGER dbo.trg_tblAdmissions_Update ON dbo.tblAdmissions AFTER UPDATE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'UPDATE', N'tblAdmissions',
           N'AdmissionID=' + CAST(i.AdmissionID AS NVARCHAR(20)),
           N'Status: ' + ISNULL(CAST(d.Status AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.Status AS NVARCHAR(100)),N'') + N';' + N'DepartmentCode: ' + ISNULL(CAST(d.DepartmentCode AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.DepartmentCode AS NVARCHAR(100)),N'') + N';' + N'DiagnosisCode: ' + ISNULL(CAST(d.DiagnosisCode AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.DiagnosisCode AS NVARCHAR(100)),N'') + N';' + N'AttendingPhysician: ' + ISNULL(CAST(d.AttendingPhysician AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.AttendingPhysician AS NVARCHAR(100)),N'') + N';' + N'DischargeSummary: ' + ISNULL(CAST(d.DischargeSummary AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.DischargeSummary AS NVARCHAR(100)),N'')
    FROM inserted i INNER JOIN deleted d ON i.AdmissionID = d.AdmissionID;
END
GO

CREATE TRIGGER dbo.trg_tblAdmissions_Delete ON dbo.tblAdmissions AFTER DELETE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'DELETE', N'tblAdmissions',
           N'AdmissionID=' + CAST(d.AdmissionID AS NVARCHAR(20)),
           N'PatientID=' + ISNULL(CAST(d.PatientID AS NVARCHAR(100)),N'') + N';' + N'Status=' + ISNULL(CAST(d.Status AS NVARCHAR(100)),N'')
    FROM deleted d;
END
GO

-- ---- Trigger/dbo.tblAdmissionCharges_Triggers.sql ----
GO
CREATE TRIGGER dbo.trg_tblAdmissionCharges_Insert ON dbo.tblAdmissionCharges AFTER INSERT AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'INSERT', N'tblAdmissionCharges',
           N'ChargeID=' + CAST(i.ChargeID AS NVARCHAR(20)),
           N'AdmissionID=' + ISNULL(CAST(i.AdmissionID AS NVARCHAR(100)),N'') + N';' + N'ServiceID=' + ISNULL(CAST(i.ServiceID AS NVARCHAR(100)),N'') + N';' + N'Quantity=' + ISNULL(CAST(i.Quantity AS NVARCHAR(100)),N'') + N';' + N'UnitPrice=' + ISNULL(CAST(i.UnitPrice AS NVARCHAR(100)),N'')
    FROM inserted i;
END
GO

CREATE TRIGGER dbo.trg_tblAdmissionCharges_Update ON dbo.tblAdmissionCharges AFTER UPDATE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'UPDATE', N'tblAdmissionCharges',
           N'ChargeID=' + CAST(i.ChargeID AS NVARCHAR(20)),
           N'Quantity: ' + ISNULL(CAST(d.Quantity AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.Quantity AS NVARCHAR(100)),N'') + N';' + N'UnitPrice: ' + ISNULL(CAST(d.UnitPrice AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.UnitPrice AS NVARCHAR(100)),N'') + N';' + N'IsVoided: ' + ISNULL(CAST(d.IsVoided AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.IsVoided AS NVARCHAR(100)),N'') + N';' + N'VoidReason: ' + ISNULL(CAST(d.VoidReason AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.VoidReason AS NVARCHAR(100)),N'')
    FROM inserted i INNER JOIN deleted d ON i.ChargeID = d.ChargeID;
END
GO

CREATE TRIGGER dbo.trg_tblAdmissionCharges_Delete ON dbo.tblAdmissionCharges AFTER DELETE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'DELETE', N'tblAdmissionCharges',
           N'ChargeID=' + CAST(d.ChargeID AS NVARCHAR(20)),
           N'AdmissionID=' + ISNULL(CAST(d.AdmissionID AS NVARCHAR(100)),N'') + N';' + N'ServiceID=' + ISNULL(CAST(d.ServiceID AS NVARCHAR(100)),N'') + N';' + N'Quantity=' + ISNULL(CAST(d.Quantity AS NVARCHAR(100)),N'')
    FROM deleted d;
END
GO

-- ---- Trigger/dbo.tblBills_Triggers.sql ----
GO
CREATE TRIGGER dbo.trg_tblBills_Insert ON dbo.tblBills AFTER INSERT AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'INSERT', N'tblBills',
           N'BillID=' + CAST(i.BillID AS NVARCHAR(20)),
           N'AdmissionID=' + ISNULL(CAST(i.AdmissionID AS NVARCHAR(100)),N'') + N';' + N'RoomCharges=' + ISNULL(CAST(i.RoomCharges AS NVARCHAR(100)),N'') + N';' + N'ServiceCharges=' + ISNULL(CAST(i.ServiceCharges AS NVARCHAR(100)),N'') + N';' + N'Discount=' + ISNULL(CAST(i.Discount AS NVARCHAR(100)),N'') + N';' + N'Status=' + ISNULL(CAST(i.Status AS NVARCHAR(100)),N'')
    FROM inserted i;
END
GO

CREATE TRIGGER dbo.trg_tblBills_Update ON dbo.tblBills AFTER UPDATE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'UPDATE', N'tblBills',
           N'BillID=' + CAST(i.BillID AS NVARCHAR(20)),
           N'RoomCharges: ' + ISNULL(CAST(d.RoomCharges AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.RoomCharges AS NVARCHAR(100)),N'') + N';' + N'ServiceCharges: ' + ISNULL(CAST(d.ServiceCharges AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.ServiceCharges AS NVARCHAR(100)),N'') + N';' + N'Discount: ' + ISNULL(CAST(d.Discount AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.Discount AS NVARCHAR(100)),N'') + N';' + N'DiscountReason: ' + ISNULL(CAST(d.DiscountReason AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.DiscountReason AS NVARCHAR(100)),N'') + N';' + N'AmountPaid: ' + ISNULL(CAST(d.AmountPaid AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.AmountPaid AS NVARCHAR(100)),N'') + N';' + N'Status: ' + ISNULL(CAST(d.Status AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.Status AS NVARCHAR(100)),N'') + N';' + N'VoidReason: ' + ISNULL(CAST(d.VoidReason AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.VoidReason AS NVARCHAR(100)),N'')
    FROM inserted i INNER JOIN deleted d ON i.BillID = d.BillID;
END
GO

CREATE TRIGGER dbo.trg_tblBills_Delete ON dbo.tblBills AFTER DELETE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'DELETE', N'tblBills',
           N'BillID=' + CAST(d.BillID AS NVARCHAR(20)),
           N'AdmissionID=' + ISNULL(CAST(d.AdmissionID AS NVARCHAR(100)),N'') + N';' + N'Status=' + ISNULL(CAST(d.Status AS NVARCHAR(100)),N'')
    FROM deleted d;
END
GO

-- ---- Trigger/dbo.tblPayments_Triggers.sql ----
GO
CREATE TRIGGER dbo.trg_tblPayments_Insert ON dbo.tblPayments AFTER INSERT AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'INSERT', N'tblPayments',
           N'PaymentID=' + CAST(i.PaymentID AS NVARCHAR(20)),
           N'BillID=' + ISNULL(CAST(i.BillID AS NVARCHAR(100)),N'') + N';' + N'Amount=' + ISNULL(CAST(i.Amount AS NVARCHAR(100)),N'') + N';' + N'Method=' + ISNULL(CAST(i.Method AS NVARCHAR(100)),N'') + N';' + N'ReferenceNo=' + ISNULL(CAST(i.ReferenceNo AS NVARCHAR(100)),N'') + N';' + N'Status=' + ISNULL(CAST(i.Status AS NVARCHAR(100)),N'')
    FROM inserted i;
END
GO

CREATE TRIGGER dbo.trg_tblPayments_Update ON dbo.tblPayments AFTER UPDATE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'UPDATE', N'tblPayments',
           N'PaymentID=' + CAST(i.PaymentID AS NVARCHAR(20)),
           N'Amount: ' + ISNULL(CAST(d.Amount AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.Amount AS NVARCHAR(100)),N'') + N';' + N'Method: ' + ISNULL(CAST(d.Method AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.Method AS NVARCHAR(100)),N'') + N';' + N'ReferenceNo: ' + ISNULL(CAST(d.ReferenceNo AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.ReferenceNo AS NVARCHAR(100)),N'') + N';' + N'Status: ' + ISNULL(CAST(d.Status AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.Status AS NVARCHAR(100)),N'') + N';' + N'VoidReason: ' + ISNULL(CAST(d.VoidReason AS NVARCHAR(100)),N'') + N' -> ' + ISNULL(CAST(i.VoidReason AS NVARCHAR(100)),N'')
    FROM inserted i INNER JOIN deleted d ON i.PaymentID = d.PaymentID;
END
GO

CREATE TRIGGER dbo.trg_tblPayments_Delete ON dbo.tblPayments AFTER DELETE AS
BEGIN SET NOCOUNT ON;
    INSERT INTO dbo.tblAuditLog (Username, Action, TableName, KeyValues, ChangedValues)
    SELECT COALESCE(CAST(SESSION_CONTEXT(N'AppUser') AS NVARCHAR(200)), SUSER_SNAME()), N'DELETE', N'tblPayments',
           N'PaymentID=' + CAST(d.PaymentID AS NVARCHAR(20)),
           N'BillID=' + ISNULL(CAST(d.BillID AS NVARCHAR(100)),N'') + N';' + N'Amount=' + ISNULL(CAST(d.Amount AS NVARCHAR(100)),N'') + N';' + N'Status=' + ISNULL(CAST(d.Status AS NVARCHAR(100)),N'')
    FROM deleted d;
END
GO

-- ---- StoredProcedure/SearchStoredProcedures.sql ----
GO
-- Master data search procedures (active rows only)

CREATE PROCEDURE dbo.usp_tblDiagnosisCodes_Search
    @SearchTerm NVARCHAR(200) = N''
AS
BEGIN
    SET NOCOUNT ON;
    SET @SearchTerm = ISNULL(@SearchTerm, N'');

    SELECT DiagnosisCodeID AS Id, Code, Description AS Name, Status, Notes, IsDeleted, LastUpdated
    FROM dbo.tblDiagnosisCodes
    WHERE IsDeleted = 0
      AND (Code LIKE N'%' + @SearchTerm + N'%' OR Description LIKE N'%' + @SearchTerm + N'%')
    ORDER BY Code, Description;
END
GO

CREATE PROCEDURE dbo.usp_tblDrugCategories_Search
    @SearchTerm NVARCHAR(200) = N''
AS
BEGIN
    SET NOCOUNT ON;
    SET @SearchTerm = ISNULL(@SearchTerm, N'');

    SELECT DrugCategoryID AS Id, Code, Name, Status, Notes, IsDeleted, LastUpdated
    FROM dbo.tblDrugCategories
    WHERE IsDeleted = 0
      AND (Code LIKE N'%' + @SearchTerm + N'%' OR Name LIKE N'%' + @SearchTerm + N'%')
    ORDER BY Code, Name;
END
GO

CREATE PROCEDURE dbo.usp_tblRoomTypes_Search
    @SearchTerm NVARCHAR(200) = N''
AS
BEGIN
    SET NOCOUNT ON;
    SET @SearchTerm = ISNULL(@SearchTerm, N'');

    SELECT RoomTypeID AS Id, Code, Name, Status, Notes, IsDeleted, LastUpdated
    FROM dbo.tblRoomTypes
    WHERE IsDeleted = 0
      AND (Code LIKE N'%' + @SearchTerm + N'%' OR Name LIKE N'%' + @SearchTerm + N'%')
    ORDER BY Code, Name;
END
GO

CREATE PROCEDURE dbo.usp_tblDepartmentTypes_Search
    @SearchTerm NVARCHAR(200) = N''
AS
BEGIN
    SET NOCOUNT ON;
    SET @SearchTerm = ISNULL(@SearchTerm, N'');

    SELECT DepartmentTypeID AS Id, Code, Name, Status, Notes, IsDeleted, LastUpdated
    FROM dbo.tblDepartmentTypes
    WHERE IsDeleted = 0
      AND (Code LIKE N'%' + @SearchTerm + N'%' OR Name LIKE N'%' + @SearchTerm + N'%')
    ORDER BY Code, Name;
END
GO
GO

-- ---- StoredProcedure/usp_lookups.sql ----
GO
-- Lookup procedures: list / detail (soft-delete aware)

CREATE PROCEDURE dbo.usp_tblDiagnosisCodes_Get
    @Id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- No @Id: list active rows only. With @Id: return that row even if soft-deleted.
    IF @Id IS NULL
        SELECT DiagnosisCodeID AS Id, Code, Description AS Name, Status, Notes, IsDeleted, LastUpdated
        FROM dbo.tblDiagnosisCodes WHERE IsDeleted = 0 ORDER BY Code;
    ELSE
        SELECT DiagnosisCodeID AS Id, Code, Description AS Name, Status, Notes, IsDeleted, LastUpdated
        FROM dbo.tblDiagnosisCodes WHERE DiagnosisCodeID = @Id;
END
GO

CREATE PROCEDURE dbo.usp_tblDrugCategories_Get
    @Id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- No @Id: list active rows only. With @Id: return that row even if soft-deleted.
    IF @Id IS NULL
        SELECT DrugCategoryID AS Id, Code, Name, Status, Notes, IsDeleted, LastUpdated
        FROM dbo.tblDrugCategories WHERE IsDeleted = 0 ORDER BY Code;
    ELSE
        SELECT DrugCategoryID AS Id, Code, Name, Status, Notes, IsDeleted, LastUpdated
        FROM dbo.tblDrugCategories WHERE DrugCategoryID = @Id;
END
GO

CREATE PROCEDURE dbo.usp_tblRoomTypes_Get
    @Id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- No @Id: list active rows only. With @Id: return that row even if soft-deleted.
    IF @Id IS NULL
        SELECT RoomTypeID AS Id, Code, Name, Status, Notes, IsDeleted, LastUpdated
        FROM dbo.tblRoomTypes WHERE IsDeleted = 0 ORDER BY Code;
    ELSE
        SELECT RoomTypeID AS Id, Code, Name, Status, Notes, IsDeleted, LastUpdated
        FROM dbo.tblRoomTypes WHERE RoomTypeID = @Id;
END
GO

CREATE PROCEDURE dbo.usp_tblDepartmentTypes_Get
    @Id INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- No @Id: list active rows only. With @Id: return that row even if soft-deleted.
    IF @Id IS NULL
        SELECT DepartmentTypeID AS Id, Code, Name, Status, Notes, IsDeleted, LastUpdated
        FROM dbo.tblDepartmentTypes WHERE IsDeleted = 0 ORDER BY Code;
    ELSE
        SELECT DepartmentTypeID AS Id, Code, Name, Status, Notes, IsDeleted, LastUpdated
        FROM dbo.tblDepartmentTypes WHERE DepartmentTypeID = @Id;
END
GO

-- GetById

CREATE PROCEDURE dbo.usp_tblDiagnosisCodes_GetById
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DiagnosisCodeID AS Id, Code, Description AS Name, Status, Notes, IsDeleted, LastUpdated
    FROM dbo.tblDiagnosisCodes WHERE DiagnosisCodeID = @Id;
END
GO

CREATE PROCEDURE dbo.usp_tblDrugCategories_GetById
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DrugCategoryID AS Id, Code, Name, Status, Notes, IsDeleted, LastUpdated
    FROM dbo.tblDrugCategories WHERE DrugCategoryID = @Id;
END
GO

CREATE PROCEDURE dbo.usp_tblRoomTypes_GetById
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT RoomTypeID AS Id, Code, Name, Status, Notes, IsDeleted, LastUpdated
    FROM dbo.tblRoomTypes WHERE RoomTypeID = @Id;
END
GO

CREATE PROCEDURE dbo.usp_tblDepartmentTypes_GetById
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DepartmentTypeID AS Id, Code, Name, Status, Notes, IsDeleted, LastUpdated
    FROM dbo.tblDepartmentTypes WHERE DepartmentTypeID = @Id;
END
GO
GO

-- ---- StoredProcedure/usp_lookups_write.sql ----
GO
-- Create (returns new Id)

CREATE PROCEDURE dbo.usp_tblDiagnosisCodes_Create
    @Code NVARCHAR(50), @Name NVARCHAR(400), @Status NVARCHAR(50) = N'Active', @Notes NVARCHAR(400) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tblDiagnosisCodes (Code, Description, Status, Notes, LastUpdated)
    VALUES (@Code, @Name, @Status, @Notes, SYSUTCDATETIME());
    SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
END
GO

CREATE PROCEDURE dbo.usp_tblDrugCategories_Create
    @Code NVARCHAR(50), @Name NVARCHAR(200), @Status NVARCHAR(50) = N'Active', @Notes NVARCHAR(400) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tblDrugCategories (Code, Name, Status, Notes, LastUpdated)
    VALUES (@Code, @Name, @Status, @Notes, SYSUTCDATETIME());
    SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
END
GO

CREATE PROCEDURE dbo.usp_tblRoomTypes_Create
    @Code NVARCHAR(50), @Name NVARCHAR(200), @Status NVARCHAR(50) = N'Active', @Notes NVARCHAR(400) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tblRoomTypes (Code, Name, Status, Notes, LastUpdated)
    VALUES (@Code, @Name, @Status, @Notes, SYSUTCDATETIME());
    SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
END
GO

CREATE PROCEDURE dbo.usp_tblDepartmentTypes_Create
    @Code NVARCHAR(50), @Name NVARCHAR(200), @Status NVARCHAR(50) = N'Active', @Notes NVARCHAR(400) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tblDepartmentTypes (Code, Name, Status, Notes, LastUpdated)
    VALUES (@Code, @Name, @Status, @Notes, SYSUTCDATETIME());
    SELECT CAST(SCOPE_IDENTITY() AS INT) AS Id;
END
GO

-- Update

CREATE PROCEDURE dbo.usp_tblDiagnosisCodes_Update
    @Id INT,
    @Name NVARCHAR(400),
    @Status NVARCHAR(50),
    @Notes NVARCHAR(400) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- Code is not editable so existing relationships are not broken.
    UPDATE dbo.tblDiagnosisCodes
    SET Description = @Name,
        Status = @Status,
        Notes = @Notes,
        LastUpdated = SYSUTCDATETIME()
    WHERE DiagnosisCodeID = @Id AND IsDeleted = 0;

    SELECT @@ROWCOUNT AS AffectedRows;
END
GO

CREATE PROCEDURE dbo.usp_tblDrugCategories_Update
    @Id INT,
    @Name NVARCHAR(200),
    @Status NVARCHAR(50),
    @Notes NVARCHAR(400) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- Code is not editable so existing relationships are not broken.
    UPDATE dbo.tblDrugCategories
    SET Name = @Name,
        Status = @Status,
        Notes = @Notes,
        LastUpdated = SYSUTCDATETIME()
    WHERE DrugCategoryID = @Id AND IsDeleted = 0;

    SELECT @@ROWCOUNT AS AffectedRows;
END
GO

CREATE PROCEDURE dbo.usp_tblRoomTypes_Update
    @Id INT,
    @Name NVARCHAR(200),
    @Status NVARCHAR(50),
    @Notes NVARCHAR(400) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- Code is not editable so existing relationships are not broken.
    UPDATE dbo.tblRoomTypes
    SET Name = @Name,
        Status = @Status,
        Notes = @Notes,
        LastUpdated = SYSUTCDATETIME()
    WHERE RoomTypeID = @Id AND IsDeleted = 0;

    SELECT @@ROWCOUNT AS AffectedRows;
END
GO

CREATE PROCEDURE dbo.usp_tblDepartmentTypes_Update
    @Id INT,
    @Name NVARCHAR(200),
    @Status NVARCHAR(50),
    @Notes NVARCHAR(400) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- Code is not editable so existing relationships are not broken.
    UPDATE dbo.tblDepartmentTypes
    SET Name = @Name,
        Status = @Status,
        Notes = @Notes,
        LastUpdated = SYSUTCDATETIME()
    WHERE DepartmentTypeID = @Id AND IsDeleted = 0;

    SELECT @@ROWCOUNT AS AffectedRows;
END
GO

-- SoftDelete (used by LookupRepository.SoftDelete)

CREATE PROCEDURE dbo.usp_tblDiagnosisCodes_SoftDelete
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblDiagnosisCodes
    SET IsDeleted = 1, Status = N'Inactive', LastUpdated = SYSUTCDATETIME()
    WHERE DiagnosisCodeID = @Id AND IsDeleted = 0;

    SELECT @@ROWCOUNT AS AffectedRows;
END
GO

CREATE PROCEDURE dbo.usp_tblDrugCategories_SoftDelete
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblDrugCategories
    SET IsDeleted = 1, Status = N'Inactive', LastUpdated = SYSUTCDATETIME()
    WHERE DrugCategoryID = @Id AND IsDeleted = 0;

    SELECT @@ROWCOUNT AS AffectedRows;
END
GO

CREATE PROCEDURE dbo.usp_tblRoomTypes_SoftDelete
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblRoomTypes
    SET IsDeleted = 1, Status = N'Inactive', LastUpdated = SYSUTCDATETIME()
    WHERE RoomTypeID = @Id AND IsDeleted = 0;

    SELECT @@ROWCOUNT AS AffectedRows;
END
GO

CREATE PROCEDURE dbo.usp_tblDepartmentTypes_SoftDelete
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblDepartmentTypes
    SET IsDeleted = 1, Status = N'Inactive', LastUpdated = SYSUTCDATETIME()
    WHERE DepartmentTypeID = @Id AND IsDeleted = 0;

    SELECT @@ROWCOUNT AS AffectedRows;
END
GO

-- CheckCodeExists (validation; active rows only)

CREATE PROCEDURE dbo.usp_tblDiagnosisCodes_CheckCodeExists
    @Code NVARCHAR(50),
    @ExcludeId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- Only active rows count: the unique index ignores soft-deleted codes.
    SELECT COUNT(1) AS CodeExists
    FROM dbo.tblDiagnosisCodes
    WHERE Code = @Code AND IsDeleted = 0
      AND (@ExcludeId IS NULL OR DiagnosisCodeID <> @ExcludeId);
END
GO

CREATE PROCEDURE dbo.usp_tblDrugCategories_CheckCodeExists
    @Code NVARCHAR(50),
    @ExcludeId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- Only active rows count: the unique index ignores soft-deleted codes.
    SELECT COUNT(1) AS CodeExists
    FROM dbo.tblDrugCategories
    WHERE Code = @Code AND IsDeleted = 0
      AND (@ExcludeId IS NULL OR DrugCategoryID <> @ExcludeId);
END
GO

CREATE PROCEDURE dbo.usp_tblRoomTypes_CheckCodeExists
    @Code NVARCHAR(50),
    @ExcludeId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- Only active rows count: the unique index ignores soft-deleted codes.
    SELECT COUNT(1) AS CodeExists
    FROM dbo.tblRoomTypes
    WHERE Code = @Code AND IsDeleted = 0
      AND (@ExcludeId IS NULL OR RoomTypeID <> @ExcludeId);
END
GO

CREATE PROCEDURE dbo.usp_tblDepartmentTypes_CheckCodeExists
    @Code NVARCHAR(50),
    @ExcludeId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- Only active rows count: the unique index ignores soft-deleted codes.
    SELECT COUNT(1) AS CodeExists
    FROM dbo.tblDepartmentTypes
    WHERE Code = @Code AND IsDeleted = 0
      AND (@ExcludeId IS NULL OR DepartmentTypeID <> @ExcludeId);
END
GO
GO

-- ---- StoredProcedure/usp_tblUsers.sql ----
GO
-- Stored procedures expected by UserService

CREATE PROCEDURE dbo.usp_tblUsers_GetByEmail
    @Email NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UserID, FullName, Email, PasswordHash, Role, IsActive, CreatedAt, UpdatedAt
    FROM   dbo.tblUsers
    WHERE  Email = @Email
      AND  IsActive = 1;
END
GO

-- FullName is NOT NULL in dbo.tblUsers, so it defaults to the email when none is given.
-- @Password is the BCrypt hash, never the real password.
CREATE PROCEDURE dbo.usp_tblUsers_Create
    @Email     NVARCHAR(200),
    @Password  NVARCHAR(200),
    @Role      NVARCHAR(50)  = N'Staff',
    @FullName  NVARCHAR(150) = NULL,
    @Specialty NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        INSERT INTO dbo.tblUsers (FullName, Email, PasswordHash, Role, Specialty)
        VALUES (ISNULL(NULLIF(LTRIM(RTRIM(@FullName)), N''), LEFT(@Email, 150)),
                @Email, @Password, @Role,
                CASE WHEN @Role = N'Doctor' THEN @Specialty ELSE NULL END);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS UserID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

-- Changes the role of an active user. UserService only allows an Admin to call this.
CREATE PROCEDURE dbo.usp_tblUsers_SetRole
    @Email     NVARCHAR(200),
    @Role      NVARCHAR(30),
    @Specialty NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblUsers
    SET    Role      = @Role,
           Specialty = CASE WHEN @Role = N'Doctor' THEN @Specialty ELSE NULL END,
           UpdatedAt = SYSUTCDATETIME()
    WHERE  Email = @Email AND IsActive = 1;

    SELECT @@ROWCOUNT AS AffectedRows;
END
GO
GO

-- ---- StoredProcedure/usp_tblPatients.sql ----
GO
-- Stored procedures used by PatientService

CREATE PROCEDURE dbo.usp_tblPatients_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SELECT PatientID, FirstName, LastName, DateOfBirth, Gender,
           ContactNumber, Address, Email, IsUnknownPatient, IsActive, CreatedAt, UpdatedAt
    FROM   dbo.tblPatients
    WHERE  IsActive = 1
    ORDER  BY LastName, FirstName;
END
GO

CREATE PROCEDURE dbo.usp_tblPatients_GetById
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT PatientID, FirstName, LastName, DateOfBirth, Gender,
           ContactNumber, Address, Email, IsUnknownPatient, IsActive, CreatedAt, UpdatedAt
    FROM   dbo.tblPatients
    WHERE  PatientID = @PatientID;
END
GO

CREATE PROCEDURE dbo.usp_tblPatients_Search
    @SearchTerm NVARCHAR(200) = N''
AS
BEGIN
    SET NOCOUNT ON;
    SET @SearchTerm = ISNULL(@SearchTerm, N'');
    SELECT PatientID, FirstName, LastName, DateOfBirth, Gender,
           ContactNumber, Address, Email, IsUnknownPatient, IsActive, CreatedAt, UpdatedAt
    FROM   dbo.tblPatients
    WHERE  IsActive = 1
      AND  (
            FirstName      LIKE N'%' + @SearchTerm + N'%'
         OR LastName       LIKE N'%' + @SearchTerm + N'%'
         OR ContactNumber  LIKE N'%' + @SearchTerm + N'%'
         OR Email          LIKE N'%' + @SearchTerm + N'%'
         OR CAST(PatientID AS NVARCHAR(20)) = @SearchTerm
          )
    ORDER BY LastName, FirstName;
END
GO

CREATE PROCEDURE dbo.usp_tblPatients_Create
    @FirstName     NVARCHAR(100),
    @LastName      NVARCHAR(100),
    @DateOfBirth   DATE           = NULL,
    @Gender        NVARCHAR(20)   = NULL,
    @ContactNumber NVARCHAR(30)   = NULL,
    @Address       NVARCHAR(400)  = NULL,
    @Email         NVARCHAR(200)  = NULL,
    @IsUnknownPatient BIT         = 0
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Existing INT = (SELECT TOP (1) PatientID FROM dbo.tblPatients
                                 WHERE IsActive = 1 AND FirstName = @FirstName AND LastName = @LastName
                                   AND (DateOfBirth = @DateOfBirth OR (DateOfBirth IS NULL AND @DateOfBirth IS NULL)));
        -- Unknown (unconscious) patients have placeholder names, so they skip the duplicate check.
        IF @IsUnknownPatient = 0 AND @Existing IS NOT NULL
        BEGIN
            DECLARE @m1 NVARCHAR(200) = N'A patient with the same name and date of birth already exists (PatientID ' + CAST(@Existing AS NVARCHAR(20)) + N').';
            RAISERROR(@m1, 16, 1);
        END

        INSERT INTO dbo.tblPatients
            (FirstName, LastName, DateOfBirth, Gender, ContactNumber, Address, Email, IsUnknownPatient)
        VALUES
            (@FirstName, @LastName, @DateOfBirth, @Gender, @ContactNumber, @Address, @Email, @IsUnknownPatient);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS PatientID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblPatients_Update
    @PatientID     INT,
    @FirstName     NVARCHAR(100),
    @LastName      NVARCHAR(100),
    @DateOfBirth   DATE           = NULL,
    @Gender        NVARCHAR(20)   = NULL,
    @ContactNumber NVARCHAR(30)   = NULL,
    @Address       NVARCHAR(400)  = NULL,
    @Email         NVARCHAR(200)  = NULL,
    @IsUnknownPatient BIT         = 0
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Existing INT = (SELECT TOP (1) PatientID FROM dbo.tblPatients
                                 WHERE IsActive = 1 AND PatientID <> @PatientID
                                   AND FirstName = @FirstName AND LastName = @LastName
                                   AND (DateOfBirth = @DateOfBirth OR (DateOfBirth IS NULL AND @DateOfBirth IS NULL)));
        IF @IsUnknownPatient = 0 AND @Existing IS NOT NULL
        BEGIN
            DECLARE @m1 NVARCHAR(200) = N'Another patient with the same name and date of birth already exists (PatientID ' + CAST(@Existing AS NVARCHAR(20)) + N').';
            RAISERROR(@m1, 16, 1);
        END

        UPDATE dbo.tblPatients
        SET    FirstName     = @FirstName,
               LastName      = @LastName,
               DateOfBirth   = @DateOfBirth,
               Gender        = @Gender,
               ContactNumber = @ContactNumber,
               Address       = @Address,
               Email         = @Email,
               IsUnknownPatient = @IsUnknownPatient,
               UpdatedAt     = SYSUTCDATETIME()
        WHERE  PatientID = @PatientID;

        SELECT @@ROWCOUNT AS AffectedRows;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblPatients_Delete
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        -- tblAdmissions (DB-01) and tblBills (DB-03) must exist; install those zips first
        IF EXISTS (SELECT 1 FROM dbo.tblAdmissions WHERE PatientID = @PatientID AND Status = N'Admitted')
            RAISERROR(N'This patient is currently admitted. Discharge the patient before deleting the record.', 16, 1);

        IF EXISTS (SELECT 1 FROM dbo.tblBills b JOIN dbo.tblAdmissions a ON a.AdmissionID = b.AdmissionID
                   WHERE a.PatientID = @PatientID AND b.Status IN (N'Open', N'PartiallyPaid'))
            RAISERROR(N'This patient has an unpaid bill. Settle or void the bill before deleting the record.', 16, 1);

        -- Soft delete (history is kept for reports and audit)
        UPDATE dbo.tblPatients
        SET    IsActive  = 0,
               UpdatedAt = SYSUTCDATETIME()
        WHERE  PatientID = @PatientID;

        SELECT @@ROWCOUNT AS AffectedRows;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END

GO

-- Deactivated (soft-deleted) patients, newest change first. Optional search by name, phone, email or ID.
CREATE PROCEDURE dbo.usp_tblPatients_GetDeleted
    @SearchTerm NVARCHAR(200) = N''
AS
BEGIN
    SET NOCOUNT ON;
    SET @SearchTerm = ISNULL(@SearchTerm, N'');
    SELECT PatientID, FirstName, LastName, DateOfBirth, Gender,
           ContactNumber, Address, Email, IsUnknownPatient, IsActive, CreatedAt, UpdatedAt
    FROM   dbo.tblPatients
    WHERE  IsActive = 0
      AND  (
            FirstName      LIKE N'%' + @SearchTerm + N'%'
         OR LastName       LIKE N'%' + @SearchTerm + N'%'
         OR ContactNumber  LIKE N'%' + @SearchTerm + N'%'
         OR Email          LIKE N'%' + @SearchTerm + N'%'
         OR CAST(PatientID AS NVARCHAR(20)) = @SearchTerm
          )
    ORDER BY UpdatedAt DESC, LastName, FirstName;
END
GO

-- Brings a deactivated patient back. Returns the number of rows changed (0 when the patient is not deactivated).
CREATE PROCEDURE dbo.usp_tblPatients_Restore
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        UPDATE dbo.tblPatients
        SET    IsActive  = 1,
               UpdatedAt = SYSUTCDATETIME()
        WHERE  PatientID = @PatientID
          AND  IsActive  = 0;

        SELECT @@ROWCOUNT AS AffectedRows;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO
GO

-- ---- StoredProcedure/usp_tblRooms.sql ----
GO
-- Stored procedures used by RoomService

CREATE PROCEDURE dbo.usp_tblRooms_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SELECT r.RoomNo, r.RoomType, r.Rate, r.Capacity,
           (SELECT COUNT(*) FROM dbo.tblRoomAssignments a WHERE a.RoomNo = r.RoomNo AND a.DischargeDate IS NULL) AS OccupiedBeds,
           CASE WHEN r.Status IN (N'Maintenance', N'Reserved') THEN r.Status
                WHEN (SELECT COUNT(*) FROM dbo.tblRoomAssignments a WHERE a.RoomNo = r.RoomNo AND a.DischargeDate IS NULL) >= r.Capacity
                THEN N'Occupied' ELSE N'Available' END AS Status,
           r.IsActive,
           r.CreatedAt, r.UpdatedAt,
           rt.Name AS RoomTypeName
    FROM   dbo.tblRooms r
    LEFT JOIN dbo.tblRoomTypes rt
           ON rt.Code = r.RoomType AND rt.IsDeleted = 0
    WHERE  r.IsActive = 1
    ORDER  BY r.RoomNo;
END
GO

CREATE PROCEDURE dbo.usp_tblRooms_GetById
    @RoomNo NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT r.RoomNo, r.RoomType, r.Rate, r.Capacity,
           (SELECT COUNT(*) FROM dbo.tblRoomAssignments a WHERE a.RoomNo = r.RoomNo AND a.DischargeDate IS NULL) AS OccupiedBeds,
           CASE WHEN r.Status IN (N'Maintenance', N'Reserved') THEN r.Status
                WHEN (SELECT COUNT(*) FROM dbo.tblRoomAssignments a WHERE a.RoomNo = r.RoomNo AND a.DischargeDate IS NULL) >= r.Capacity
                THEN N'Occupied' ELSE N'Available' END AS Status,
           r.IsActive,
           r.CreatedAt, r.UpdatedAt,
           rt.Name AS RoomTypeName
    FROM   dbo.tblRooms r
    LEFT JOIN dbo.tblRoomTypes rt
           ON rt.Code = r.RoomType AND rt.IsDeleted = 0
    WHERE  r.RoomNo = @RoomNo;
END
GO

CREATE PROCEDURE dbo.usp_tblRooms_Create
    @RoomNo   NVARCHAR(20),
    @RoomType NVARCHAR(50),
    @Rate     DECIMAL(10,2),
    @Capacity INT = 1
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        -- Validate room type exists and is active
        IF NOT EXISTS (
            SELECT 1 FROM dbo.tblRoomTypes
            WHERE Code = @RoomType AND IsDeleted = 0 AND Status = N'Active')
        BEGIN
            THROW 50001, N'The selected room type does not exist or is not active.', 1;
        END

        IF @Capacity < 1
            THROW 50002, N'Room capacity must be at least one bed.', 1;

        INSERT INTO dbo.tblRooms (RoomNo, RoomType, Rate, Capacity, Status)
        VALUES (@RoomNo, @RoomType, @Rate, @Capacity, N'Available');

        SELECT @@ROWCOUNT AS AffectedRows;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblRooms_Update
    @RoomNo   NVARCHAR(20),
    @RoomType NVARCHAR(50),
    @Rate     DECIMAL(10,2),
    @Capacity INT = 1
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @CurrentStatus NVARCHAR(30);
        SELECT @CurrentStatus = Status
        FROM dbo.tblRooms WITH (UPDLOCK, HOLDLOCK)
        WHERE RoomNo = @RoomNo AND IsActive = 1;

        IF @CurrentStatus IS NULL
            THROW 50003, N'The selected room was not found or is inactive.', 1;

        IF NOT EXISTS (
            SELECT 1 FROM dbo.tblRoomTypes
            WHERE Code = @RoomType AND IsDeleted = 0 AND Status = N'Active')
        BEGIN
            THROW 50001, N'The selected room type does not exist or is not active.', 1;
        END

        IF @Capacity < 1
            THROW 50002, N'Room capacity must be at least one bed.', 1;

        IF (SELECT COUNT(*) FROM dbo.tblRoomAssignments WITH (UPDLOCK, HOLDLOCK)
            WHERE RoomNo = @RoomNo AND DischargeDate IS NULL) > @Capacity
            THROW 50004, N'Room capacity cannot be less than the number of admitted patients.', 1;

        -- An occupied room keeps its type and rate until the patient leaves
        IF EXISTS (SELECT 1 FROM dbo.tblRoomAssignments WHERE RoomNo = @RoomNo AND DischargeDate IS NULL)
           AND EXISTS (SELECT 1 FROM dbo.tblRooms WHERE RoomNo = @RoomNo AND (RoomType <> @RoomType OR Rate <> @Rate))
        BEGIN
            THROW 50005, N'The room is in use. Its type and rate cannot be changed while a patient is admitted.', 1;
        END

        UPDATE dbo.tblRooms
        SET    RoomType  = @RoomType,
               Rate      = @Rate,
               Capacity  = @Capacity,
               Status    = CASE WHEN @CurrentStatus IN (N'Maintenance', N'Reserved') THEN @CurrentStatus
                                WHEN (SELECT COUNT(*) FROM dbo.tblRoomAssignments
                                      WHERE RoomNo = @RoomNo AND DischargeDate IS NULL) >= @Capacity
                                THEN N'Occupied' ELSE N'Available' END,
               UpdatedAt = SYSUTCDATETIME()
        WHERE  RoomNo = @RoomNo AND IsActive = 1;

        SELECT @@ROWCOUNT AS AffectedRows;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblRooms_Delete
    @RoomNo NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM dbo.tblRoomAssignments WHERE RoomNo = @RoomNo AND DischargeDate IS NULL)
        BEGIN
            RAISERROR(N'The room is in use. Discharge the patient before deleting the room.', 16, 1);
            RETURN;
        END

        -- Soft delete
        UPDATE dbo.tblRooms
        SET    IsActive  = 0,
               Status    = N'Maintenance',
               UpdatedAt = SYSUTCDATETIME()
        WHERE  RoomNo = @RoomNo;

        SELECT @@ROWCOUNT AS AffectedRows;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

-- ---- StoredProcedure/usp_tblRoomAssignments.sql ----
GO
-- Assign a patient to a room (creates open assignment + marks room Occupied)
CREATE PROCEDURE dbo.usp_tblRoomAssignments_Assign
    @PatientID  INT,
    @RoomNo     NVARCHAR(20),
    @AdmitDate  DATETIME2(0)  = NULL,
    @Notes      NVARCHAR(500) = NULL,
    @CreatedBy  NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        -- Validate patient
        IF NOT EXISTS (SELECT 1 FROM dbo.tblPatients WHERE PatientID = @PatientID AND IsActive = 1)
        BEGIN
            RAISERROR(N'Patient %d does not exist or is inactive.', 16, 1, @PatientID);
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM dbo.tblAdmissions WHERE PatientID = @PatientID AND Status = N'Admitted')
        BEGIN
            RAISERROR(N'This patient is already admitted.', 16, 1);
        END

        IF EXISTS (SELECT 1 FROM dbo.tblRoomAssignments WHERE PatientID = @PatientID AND DischargeDate IS NULL)
            RAISERROR(N'This patient already has an active room assignment.', 16, 1);

        -- Lock the room row before counting assignments to serialize capacity checks.
        DECLARE @Capacity INT, @RoomStatus NVARCHAR(30);
        SELECT @Capacity = Capacity, @RoomStatus = Status
        FROM dbo.tblRooms WITH (UPDLOCK, HOLDLOCK)
        WHERE RoomNo = @RoomNo AND IsActive = 1;

        IF @Capacity IS NULL OR @RoomStatus IN (N'Maintenance', N'Reserved')
        BEGIN
            RAISERROR(N'The room is not available.', 16, 1);
        END

        DECLARE @Occupied INT =
            (SELECT COUNT(*) FROM dbo.tblRoomAssignments WITH (UPDLOCK, HOLDLOCK)
             WHERE RoomNo = @RoomNo AND DischargeDate IS NULL);
        IF @Occupied >= @Capacity
        BEGIN
            RAISERROR(N'The room is at full capacity.', 16, 1);
        END

        DECLARE @Admit DATETIME2(0) = ISNULL(@AdmitDate, SYSUTCDATETIME());

        INSERT INTO dbo.tblRoomAssignments (PatientID, RoomNo, AdmitDate, Notes, CreatedBy)
        VALUES (@PatientID, @RoomNo, @Admit, @Notes, @CreatedBy);

        -- Occupied means every bed is currently assigned; otherwise the room remains available.
        UPDATE dbo.tblRooms
        SET    Status    = CASE WHEN @Occupied + 1 >= Capacity THEN N'Occupied' ELSE N'Available' END,
               UpdatedAt = SYSUTCDATETIME()
        WHERE  RoomNo = @RoomNo;

        COMMIT TRAN;

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS AssignmentID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END
GO

-- Discharge a patient (closes assignment + frees the room)
CREATE PROCEDURE dbo.usp_tblRoomAssignments_Discharge
    @AssignmentID   INT           = NULL,
    @RoomNo         NVARCHAR(20)  = NULL,   -- alternative: discharge by room
    @DischargeDate  DATETIME2(0)  = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

        DECLARE @TargetRoom NVARCHAR(20);
        DECLARE @TargetID   INT = @AssignmentID;

        IF @TargetID IS NULL AND @RoomNo IS NOT NULL
        BEGIN
            SELECT TOP 1 @TargetID = AssignmentID, @TargetRoom = RoomNo
            FROM   dbo.tblRoomAssignments
            WHERE  RoomNo = @RoomNo AND DischargeDate IS NULL
            ORDER  BY AdmitDate DESC;
        END
        ELSE IF @TargetID IS NOT NULL
        BEGIN
            SELECT @TargetRoom = RoomNo
            FROM   dbo.tblRoomAssignments
            WHERE  AssignmentID = @TargetID AND DischargeDate IS NULL;
        END

        IF @TargetID IS NULL OR @TargetRoom IS NULL
        BEGIN
            RAISERROR(N'No open assignment found to discharge.', 16, 1);
            RETURN;
        END

        -- Serialize recalculation with admissions to the same room.
        SELECT @TargetRoom = RoomNo
        FROM dbo.tblRooms WITH (UPDLOCK, HOLDLOCK)
        WHERE RoomNo = @TargetRoom;

        DECLARE @Discharge DATETIME2(0) = ISNULL(@DischargeDate, SYSUTCDATETIME());

        UPDATE dbo.tblRoomAssignments
        SET    DischargeDate = @Discharge
        WHERE  AssignmentID  = @TargetID;

        DECLARE @Affected INT = @@ROWCOUNT;

        -- Recalculate room status after closing this patient's assignment.
        UPDATE dbo.tblRooms
        SET    Status    = CASE WHEN (SELECT COUNT(*) FROM dbo.tblRoomAssignments
                                      WHERE RoomNo = @TargetRoom AND DischargeDate IS NULL) >= Capacity
                                THEN N'Occupied' ELSE N'Available' END,
               UpdatedAt = SYSUTCDATETIME()
        WHERE  RoomNo = @TargetRoom AND Status IN (N'Available', N'Occupied');

        COMMIT TRAN;

        SELECT @Affected AS AffectedRows;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END
GO

-- List current (open) assignments
CREATE PROCEDURE dbo.usp_tblRoomAssignments_GetOpen
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  a.AssignmentID,
            a.PatientID,
            p.FirstName + N' ' + p.LastName AS PatientName,
            a.RoomNo,
            r.RoomType,
            a.AdmitDate,
            a.Notes
    FROM    dbo.tblRoomAssignments a
    INNER JOIN dbo.tblPatients p ON p.PatientID = a.PatientID
    INNER JOIN dbo.tblRooms    r ON r.RoomNo    = a.RoomNo
    WHERE   a.DischargeDate IS NULL
    ORDER BY a.AdmitDate;
END
GO

-- History for a patient or room
CREATE PROCEDURE dbo.usp_tblRoomAssignments_GetHistory
    @PatientID INT          = NULL,
    @RoomNo    NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  a.AssignmentID,
            a.PatientID,
            p.FirstName + N' ' + p.LastName AS PatientName,
            a.RoomNo,
            r.RoomType,
            a.AdmitDate,
            a.DischargeDate,
            a.Notes
    FROM    dbo.tblRoomAssignments a
    INNER JOIN dbo.tblPatients p ON p.PatientID = a.PatientID
    INNER JOIN dbo.tblRooms    r ON r.RoomNo    = a.RoomNo
    WHERE   (@PatientID IS NULL OR a.PatientID = @PatientID)
      AND   (@RoomNo    IS NULL OR a.RoomNo    = @RoomNo)
    ORDER BY a.AdmitDate DESC;
END
GO

-- The patients now in a room, one row per occupied bed.
CREATE PROCEDURE dbo.usp_tblRoomAssignments_GetActiveByRoom
    @RoomNo NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ra.AssignmentID, ra.RoomNo, ra.BedNo, ra.PatientID,
           p.LastName + N', ' + p.FirstName AS PatientName,
           a.AdmissionID, a.AdmissionNo, ra.AdmitDate
    FROM   dbo.tblRoomAssignments ra
    JOIN   dbo.tblPatients p ON p.PatientID = ra.PatientID
    LEFT JOIN dbo.tblAdmissions a ON a.AssignmentID = ra.AssignmentID AND a.Status = N'Admitted'
    WHERE  ra.RoomNo = @RoomNo AND ra.DischargeDate IS NULL
    ORDER BY ra.BedNo, ra.AssignmentID;
END
GO
GO

-- ---- StoredProcedure/usp_tblAdmissions.sql ----
GO
CREATE PROCEDURE dbo.usp_tblAdmissions_Admit
    @PatientID              INT,
    @RoomNo                 NVARCHAR(20),
    @BedNo                  NVARCHAR(20)   = NULL,
    @DepartmentCode         NVARCHAR(50)   = NULL,
    @DiagnosisCode          NVARCHAR(50)   = NULL,
    @Symptoms               NVARCHAR(1000) = NULL,
    @Diagnosis              NVARCHAR(1000) = NULL,
    @DoctorUserID           INT            = NULL,
    @AttendingPhysician     NVARCHAR(200)  = NULL,
    @DoctorSpecialty        NVARCHAR(100)  = NULL,
    @NurseUserID            INT            = NULL,
    @AppointedNurse         NVARCHAR(200)  = NULL,
    @CompanionName          NVARCHAR(200)  = NULL,
    @CompanionRelation      NVARCHAR(50)   = NULL,
    @CompanionRelationOther NVARCHAR(100)  = NULL,
    @CompanionContact       NVARCHAR(50)   = NULL,
    @Reason                 NVARCHAR(500)  = NULL,
    @AdmitDate              DATETIME2(0)   = NULL,
    @CreatedBy              NVARCHAR(200)  = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.tblPatients WHERE PatientID = @PatientID AND IsActive = 1)
            RAISERROR(N'The patient was not found or is inactive.', 16, 1);

        IF EXISTS (SELECT 1 FROM dbo.tblAdmissions WHERE PatientID = @PatientID AND Status = N'Admitted')
            RAISERROR(N'This patient is already admitted. Discharge the current admission first.', 16, 1);

        DECLARE @Capacity INT, @RoomStatus NVARCHAR(30);
        SELECT @Capacity = Capacity, @RoomStatus = Status
        FROM dbo.tblRooms WITH (UPDLOCK, HOLDLOCK)
        WHERE RoomNo = @RoomNo AND IsActive = 1;

        IF @Capacity IS NULL
            RAISERROR(N'The room was not found or is inactive.', 16, 1);

        IF @RoomStatus IN (N'Maintenance', N'Reserved')
            RAISERROR(N'The room is not available for admission.', 16, 1);

        DECLARE @Occupied INT =
            (SELECT COUNT(*) FROM dbo.tblRoomAssignments WITH (UPDLOCK, HOLDLOCK)
             WHERE RoomNo = @RoomNo AND DischargeDate IS NULL);
        IF @Occupied >= @Capacity
            RAISERROR(N'The room is at full capacity. Select another room.', 16, 1);

        IF @BedNo IS NOT NULL AND EXISTS (
            SELECT 1 FROM dbo.tblRoomAssignments WITH (UPDLOCK, HOLDLOCK)
            WHERE RoomNo = @RoomNo AND BedNo = @BedNo AND DischargeDate IS NULL)
            RAISERROR(N'The selected bed is already occupied. Choose another bed.', 16, 1);

        IF @DepartmentCode IS NOT NULL AND NOT EXISTS
            (SELECT 1 FROM dbo.tblDepartmentTypes WHERE Code = @DepartmentCode AND IsDeleted = 0)
            RAISERROR(N'The department was not found.', 16, 1);

        -- Only validate DiagnosisCode if a lookup code was explicitly supplied
        IF @DiagnosisCode IS NOT NULL AND LTRIM(RTRIM(@DiagnosisCode)) <> N'' AND NOT EXISTS
            (SELECT 1 FROM dbo.tblDiagnosisCodes WHERE Code = @DiagnosisCode AND IsDeleted = 0)
            RAISERROR(N'The diagnosis code was not found.', 16, 1);

        DECLARE @When DATETIME2(0) = ISNULL(@AdmitDate, SYSUTCDATETIME());

        INSERT INTO dbo.tblRoomAssignments (PatientID, RoomNo, BedNo, AdmitDate, Notes, CreatedBy)
        VALUES (@PatientID, @RoomNo, @BedNo, @When, @Reason, @CreatedBy);
        DECLARE @AssignmentID INT = CAST(SCOPE_IDENTITY() AS INT);

        UPDATE dbo.tblRooms
        SET Status = CASE WHEN @Occupied + 1 >= @Capacity THEN N'Occupied' ELSE N'Available' END,
            UpdatedAt = SYSUTCDATETIME()
        WHERE RoomNo = @RoomNo;

        INSERT INTO dbo.tblAdmissions
            (PatientID, AssignmentID, DepartmentCode, DiagnosisCode, Symptoms, Diagnosis,
             DoctorUserID, AttendingPhysician, DoctorSpecialty, NurseUserID, AppointedNurse,
             CompanionName, CompanionRelation, CompanionRelationOther, CompanionContact,
             Reason, AdmitDate, CreatedBy)
        VALUES
            (@PatientID, @AssignmentID, @DepartmentCode, @DiagnosisCode, @Symptoms, @Diagnosis,
             @DoctorUserID, @AttendingPhysician, @DoctorSpecialty, @NurseUserID, @AppointedNurse,
             @CompanionName, @CompanionRelation, @CompanionRelationOther, @CompanionContact,
             @Reason, @When, @CreatedBy);

        DECLARE @AdmissionID INT = CAST(SCOPE_IDENTITY() AS INT);
        COMMIT TRANSACTION;

        SELECT @AdmissionID AS AdmissionID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO
GO

-- ---- StoredProcedure/usp_tblServices.sql ----
GO
CREATE PROCEDURE dbo.usp_tblServices_GetAll
    @ActiveOnly BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ServiceID, Code, Name, Category, DrugCategoryCode, UnitPrice, IsActive
    FROM   dbo.tblServices
    WHERE  (@ActiveOnly = 0 OR IsActive = 1)
    ORDER BY Category, Name;
END
GO

CREATE PROCEDURE dbo.usp_tblServices_Search
    @SearchTerm NVARCHAR(200) = NULL,
    @ActiveOnly BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @t NVARCHAR(202) = N'%' + ISNULL(LTRIM(RTRIM(@SearchTerm)), N'') + N'%';
    SELECT ServiceID, Code, Name, Category, DrugCategoryCode, UnitPrice, IsActive
    FROM   dbo.tblServices
    WHERE  (@ActiveOnly = 0 OR IsActive = 1)
      AND  (Code LIKE @t OR Name LIKE @t OR Category LIKE @t)
    ORDER BY Category, Name;
END
GO

CREATE PROCEDURE dbo.usp_tblServices_GetById
    @ServiceID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ServiceID, Code, Name, Category, DrugCategoryCode, UnitPrice, IsActive
    FROM   dbo.tblServices WHERE ServiceID = @ServiceID;
END
GO

CREATE PROCEDURE dbo.usp_tblServices_Create
    @Code             NVARCHAR(50),
    @Name             NVARCHAR(200),
    @Category         NVARCHAR(50),
    @DrugCategoryCode NVARCHAR(50) = NULL,
    @UnitPrice        DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        IF @UnitPrice < 0 RAISERROR(N'The price cannot be negative.', 16, 1);
        IF EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = @Code AND IsActive = 1)
            RAISERROR(N'A service with this code already exists.', 16, 1);
        IF @Category = N'Medication' AND @DrugCategoryCode IS NOT NULL AND NOT EXISTS
           (SELECT 1 FROM dbo.tblDrugCategories WHERE Code = @DrugCategoryCode AND IsDeleted = 0)
            RAISERROR(N'The drug category was not found.', 16, 1);

        INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
        VALUES (@Code, @Name, @Category,
                CASE WHEN @Category = N'Medication' THEN @DrugCategoryCode END, @UnitPrice);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS ServiceID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblServices_Update
    @ServiceID        INT,
    @Code             NVARCHAR(50),
    @Name             NVARCHAR(200),
    @Category         NVARCHAR(50),
    @DrugCategoryCode NVARCHAR(50) = NULL,
    @UnitPrice        DECIMAL(10,2),
    @IsActive         BIT = 1
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE ServiceID = @ServiceID)
            RAISERROR(N'The service was not found.', 16, 1);
        IF @UnitPrice < 0 RAISERROR(N'The price cannot be negative.', 16, 1);
        IF @IsActive = 1 AND EXISTS
           (SELECT 1 FROM dbo.tblServices WHERE Code = @Code AND IsActive = 1 AND ServiceID <> @ServiceID)
            RAISERROR(N'A service with this code already exists.', 16, 1);

        -- Old charges keep their own copy of name and price, so this edit does not change past bills
        UPDATE dbo.tblServices
        SET    Code = @Code, Name = @Name, Category = @Category,
               DrugCategoryCode = CASE WHEN @Category = N'Medication' THEN @DrugCategoryCode END,
               UnitPrice = @UnitPrice, IsActive = @IsActive, UpdatedAt = SYSUTCDATETIME()
        WHERE  ServiceID = @ServiceID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

-- Services are never hard-deleted: charges refer to them. Deactivate hides them from new charges.
CREATE PROCEDURE dbo.usp_tblServices_Deactivate
    @ServiceID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE ServiceID = @ServiceID)
            RAISERROR(N'The service was not found.', 16, 1);
        UPDATE dbo.tblServices SET IsActive = 0, UpdatedAt = SYSUTCDATETIME() WHERE ServiceID = @ServiceID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

-- ---- StoredProcedure/usp_tblAdmissionCharges.sql ----
GO
CREATE PROCEDURE dbo.usp_tblAdmissionCharges_Add
    @AdmissionID INT,
    @ServiceID   INT,
    @Quantity    INT,
    @ChargedBy   NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF @Quantity IS NULL OR @Quantity <= 0 RAISERROR(N'The quantity must be at least 1.', 16, 1);

        DECLARE @Status NVARCHAR(20) = (SELECT Status FROM dbo.tblAdmissions WITH (UPDLOCK) WHERE AdmissionID = @AdmissionID);
        IF @Status IS NULL RAISERROR(N'The admission was not found.', 16, 1);
        IF @Status <> N'Admitted' RAISERROR(N'Charges can only be added to an active admission.', 16, 1);

        -- A bill that already exists (not voided) freezes the charges
        IF EXISTS (SELECT 1 FROM dbo.tblBills WHERE AdmissionID = @AdmissionID AND Status <> N'Voided')
            RAISERROR(N'A bill was already generated. Void it before adding charges.', 16, 1);

        DECLARE @Name NVARCHAR(200), @Price DECIMAL(10,2), @Active BIT;
        SELECT @Name = Name, @Price = UnitPrice, @Active = IsActive FROM dbo.tblServices WHERE ServiceID = @ServiceID;
        IF @Name IS NULL RAISERROR(N'The service was not found.', 16, 1);
        IF @Active = 0 RAISERROR(N'This service is no longer active.', 16, 1);

        INSERT INTO dbo.tblAdmissionCharges (AdmissionID, ServiceID, Description, Quantity, UnitPrice, ChargedBy)
        VALUES (@AdmissionID, @ServiceID, @Name, @Quantity, @Price, @ChargedBy);
        DECLARE @ChargeID INT = CAST(SCOPE_IDENTITY() AS INT);

        COMMIT TRANSACTION;
        SELECT @ChargeID AS ChargeID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblAdmissionCharges_Void
    @ChargeID INT,
    @Reason   NVARCHAR(300),
    @VoidedBy NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF @Reason IS NULL OR LTRIM(RTRIM(@Reason)) = N'' RAISERROR(N'A reason is required to void a charge.', 16, 1);

        DECLARE @Adm INT, @Voided BIT;
        SELECT @Adm = AdmissionID, @Voided = IsVoided FROM dbo.tblAdmissionCharges WITH (UPDLOCK) WHERE ChargeID = @ChargeID;
        IF @Adm IS NULL RAISERROR(N'The charge was not found.', 16, 1);
        IF @Voided = 1 RAISERROR(N'This charge is already voided.', 16, 1);

        IF EXISTS (SELECT 1 FROM dbo.tblBills WHERE AdmissionID = @Adm AND Status <> N'Voided')
            RAISERROR(N'A bill was already generated. Void it before voiding charges.', 16, 1);

        UPDATE dbo.tblAdmissionCharges
        SET    IsVoided = 1, VoidReason = LTRIM(RTRIM(@Reason)), VoidedBy = @VoidedBy, VoidedAt = SYSUTCDATETIME()
        WHERE  ChargeID = @ChargeID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblAdmissionCharges_GetByAdmission
    @AdmissionID   INT,
    @IncludeVoided BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ChargeID, AdmissionID, ServiceID, Description, Quantity, UnitPrice, LineTotal,
           ChargedAt, ChargedBy, IsVoided, VoidReason
    FROM   dbo.tblAdmissionCharges
    WHERE  AdmissionID = @AdmissionID AND (@IncludeVoided = 1 OR IsVoided = 0)
    ORDER BY ChargedAt, ChargeID;
END
GO

-- ---- StoredProcedure/usp_tblBills.sql ----
GO
CREATE PROCEDURE dbo.usp_tblBills_Generate
    @AdmissionID INT,
    @GeneratedBy NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @Status NVARCHAR(20), @AssignmentID INT, @AdmitDate DATETIME2(0);
        SELECT @Status = Status, @AssignmentID = AssignmentID, @AdmitDate = AdmitDate
        FROM   dbo.tblAdmissions WITH (UPDLOCK) WHERE AdmissionID = @AdmissionID;

        IF @Status IS NULL RAISERROR(N'The admission was not found.', 16, 1);
        IF @Status <> N'Admitted' RAISERROR(N'A bill can only be generated for an active admission.', 16, 1);
        IF EXISTS (SELECT 1 FROM dbo.tblBills WHERE AdmissionID = @AdmissionID AND Status <> N'Voided')
            RAISERROR(N'A bill already exists for this admission.', 16, 1);

        -- Room charge: every room the patient stayed in is billed at its own rate for the time spent there.
        -- A started day counts as a full day, minimum 1 day per room. Without a transfer this is one room
        -- from the admit date until now, the same as before.
        DECLARE @Now DATETIME2(0) = SYSUTCDATETIME();
        DECLARE @CurrentRoomNo NVARCHAR(20) =
            (SELECT ra.RoomNo FROM dbo.tblRoomAssignments ra WHERE ra.AssignmentID = @AssignmentID);

        DECLARE @Seg TABLE (RoomNo NVARCHAR(20), StartAt DATETIME2(0), EndAt DATETIME2(0),
                            Rate DECIMAL(10,2), Days INT, Amount DECIMAL(12,2));

        INSERT INTO @Seg (RoomNo, StartAt, EndAt)
        SELECT RoomNo, StartAt, EndAt
        FROM (
            -- the first room: from admission until the first transfer (or until now)
            SELECT ISNULL((SELECT TOP (1) FromRoomNo FROM dbo.tblRoomTransfers
                           WHERE AdmissionID = @AdmissionID ORDER BY TransferDate, TransferID), @CurrentRoomNo) AS RoomNo,
                   @AdmitDate AS StartAt,
                   ISNULL((SELECT MIN(TransferDate) FROM dbo.tblRoomTransfers WHERE AdmissionID = @AdmissionID), @Now) AS EndAt
            UNION ALL
            -- each room moved into: until the next transfer (or until now)
            SELECT t.ToRoomNo, t.TransferDate,
                   ISNULL(LEAD(t.TransferDate) OVER (ORDER BY t.TransferDate, t.TransferID), @Now)
            FROM   dbo.tblRoomTransfers t
            WHERE  t.AdmissionID = @AdmissionID
        ) s;

        UPDATE sg
        SET    Rate = ISNULL(r.Rate, 0),
               Days = CASE WHEN sg.EndAt <= sg.StartAt THEN 1
                           ELSE (DATEDIFF(HOUR, sg.StartAt, sg.EndAt) + 23) / 24 END
        FROM   @Seg sg LEFT JOIN dbo.tblRooms r ON r.RoomNo = sg.RoomNo;

        UPDATE @Seg SET Days = 1 WHERE Days < 1;
        UPDATE @Seg SET Amount = Rate * Days;

        DECLARE @RoomTotal DECIMAL(12,2) = ISNULL((SELECT SUM(Amount) FROM @Seg), 0);
        DECLARE @SvcTotal  DECIMAL(12,2) = ISNULL((SELECT SUM(LineTotal) FROM dbo.tblAdmissionCharges
                                                   WHERE AdmissionID = @AdmissionID AND IsVoided = 0), 0);

        INSERT INTO dbo.tblBills (AdmissionID, RoomCharges, ServiceCharges, Status, GeneratedBy)
        VALUES (@AdmissionID, @RoomTotal, @SvcTotal,
                CASE WHEN @RoomTotal + @SvcTotal = 0 THEN N'Paid' ELSE N'Open' END, @GeneratedBy);
        DECLARE @BillID INT = CAST(SCOPE_IDENTITY() AS INT);

        INSERT INTO dbo.tblBillItems (BillID, ItemType, Description, Quantity, UnitPrice, Amount)
        SELECT @BillID, N'Room', N'Room ' + ISNULL(RoomNo, N'?') + N' (per day)', Days, Rate, Amount
        FROM   @Seg
        ORDER BY StartAt;

        INSERT INTO dbo.tblBillItems (BillID, ItemType, Description, Quantity, UnitPrice, Amount)
        SELECT @BillID, N'Service', Description, Quantity, UnitPrice, LineTotal
        FROM   dbo.tblAdmissionCharges
        WHERE  AdmissionID = @AdmissionID AND IsVoided = 0
        ORDER BY ChargedAt, ChargeID;

        COMMIT TRANSACTION;
        SELECT @BillID AS BillID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblBills_GetByAdmission
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT BillID, BillNo, AdmissionID, RoomCharges, ServiceCharges, Discount, DiscountReason,
           TotalAmount, AmountPaid, Balance, Status, GeneratedAt, GeneratedBy
    FROM   dbo.tblBills
    WHERE  AdmissionID = @AdmissionID AND Status <> N'Voided';
END
GO

CREATE PROCEDURE dbo.usp_tblBills_GetById
    @BillID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT BillID, BillNo, AdmissionID, RoomCharges, ServiceCharges, Discount, DiscountReason,
           TotalAmount, AmountPaid, Balance, Status, GeneratedAt, GeneratedBy
    FROM   dbo.tblBills WHERE BillID = @BillID;
END
GO

CREATE PROCEDURE dbo.usp_tblBills_GetItems
    @BillID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT BillItemID, BillID, ItemType, Description, Quantity, UnitPrice, Amount
    FROM   dbo.tblBillItems WHERE BillID = @BillID
    ORDER BY CASE ItemType WHEN N'Room' THEN 0 ELSE 1 END, BillItemID;
END
GO

-- Sets (not adds to) the discount of a bill. Pass 0 to remove it.
CREATE PROCEDURE dbo.usp_tblBills_ApplyDiscount
    @BillID    INT,
    @Amount    DECIMAL(12,2),
    @Reason    NVARCHAR(300) = NULL,
    @AppliedBy NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @Status NVARCHAR(20), @Gross DECIMAL(12,2), @Paid DECIMAL(12,2);
        SELECT @Status = Status, @Gross = RoomCharges + ServiceCharges, @Paid = AmountPaid
        FROM   dbo.tblBills WITH (UPDLOCK) WHERE BillID = @BillID;

        IF @Status IS NULL RAISERROR(N'The bill was not found.', 16, 1);
        IF @Status = N'Voided' RAISERROR(N'A voided bill cannot be changed.', 16, 1);
        IF @Status = N'Paid' RAISERROR(N'A fully paid bill cannot be changed.', 16, 1);
        IF @Amount < 0 RAISERROR(N'The discount cannot be negative.', 16, 1);
        IF @Amount > @Gross RAISERROR(N'The discount cannot be more than the bill total.', 16, 1);
        IF @Amount > 0 AND (@Reason IS NULL OR LTRIM(RTRIM(@Reason)) = N'')
            RAISERROR(N'A reason is required for a discount.', 16, 1);
        IF @Gross - @Amount < @Paid
            RAISERROR(N'The discount would be more than the unpaid amount.', 16, 1);

        UPDATE dbo.tblBills
        SET    Discount = @Amount,
               DiscountReason = CASE WHEN @Amount > 0 THEN LTRIM(RTRIM(@Reason)) END,
               Status = CASE WHEN @Gross - @Amount - @Paid = 0 THEN N'Paid'
                             WHEN @Paid > 0 THEN N'PartiallyPaid' ELSE N'Open' END
        WHERE  BillID = @BillID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblBills_Void
    @BillID   INT,
    @Reason   NVARCHAR(300),
    @VoidedBy NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF @Reason IS NULL OR LTRIM(RTRIM(@Reason)) = N'' RAISERROR(N'A reason is required to void a bill.', 16, 1);

        DECLARE @Status NVARCHAR(20), @Paid DECIMAL(12,2);
        SELECT @Status = Status, @Paid = AmountPaid FROM dbo.tblBills WITH (UPDLOCK) WHERE BillID = @BillID;

        IF @Status IS NULL RAISERROR(N'The bill was not found.', 16, 1);
        IF @Status = N'Voided' RAISERROR(N'This bill is already voided.', 16, 1);
        IF @Paid > 0 RAISERROR(N'This bill has payments. Void the payments first.', 16, 1);

        UPDATE dbo.tblBills
        SET    Status = N'Voided', VoidReason = LTRIM(RTRIM(@Reason)), VoidedBy = @VoidedBy, VoidedAt = SYSUTCDATETIME()
        WHERE  BillID = @BillID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- ---- StoredProcedure/usp_tblPayments.sql ----
GO
-- Payment procedures (DB-04). Posting and voiding keep tblBills.AmountPaid and Status in step, inside one transaction.

CREATE PROCEDURE dbo.usp_tblPayments_Post
    @BillID      INT,
    @Amount      DECIMAL(12,2),
    @Method      NVARCHAR(30),
    @ReferenceNo NVARCHAR(100) = NULL,
    @ReceivedBy  NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @Status NVARCHAR(20), @Balance DECIMAL(12,2), @Total DECIMAL(12,2), @Paid DECIMAL(12,2);
        SELECT @Status = Status, @Balance = Balance, @Total = TotalAmount, @Paid = AmountPaid
        FROM   dbo.tblBills WITH (UPDLOCK, HOLDLOCK) WHERE BillID = @BillID;

        IF @Status IS NULL RAISERROR(N'The bill was not found.', 16, 1);
        IF @Status = N'Voided' RAISERROR(N'The bill was voided. No payment can be posted.', 16, 1);
        IF @Status = N'Paid' RAISERROR(N'This bill is already fully paid.', 16, 1);
        IF @Amount IS NULL OR @Amount <= 0 RAISERROR(N'The payment amount must be more than zero.', 16, 1);
        IF @Amount > @Balance RAISERROR(N'The payment is more than the remaining balance.', 16, 1);
        IF @Method <> N'Cash' AND (@ReferenceNo IS NULL OR LTRIM(RTRIM(@ReferenceNo)) = N'')
            RAISERROR(N'A reference number is required for this payment method.', 16, 1);

        INSERT INTO dbo.tblPayments (BillID, Amount, Method, ReferenceNo, ReceivedBy)
        VALUES (@BillID, @Amount, @Method, NULLIF(LTRIM(RTRIM(@ReferenceNo)), N''), @ReceivedBy);
        DECLARE @PaymentID INT = CAST(SCOPE_IDENTITY() AS INT);

        UPDATE dbo.tblBills
        SET    AmountPaid = @Paid + @Amount,
               Status = CASE WHEN @Paid + @Amount >= @Total THEN N'Paid' ELSE N'PartiallyPaid' END
        WHERE  BillID = @BillID;

        COMMIT TRANSACTION;

        SELECT PaymentID, ReceiptNo, BillID, PaymentDate, Amount, Method, ReferenceNo, ReceivedBy, Status, VoidReason
        FROM   dbo.tblPayments WHERE PaymentID = @PaymentID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblPayments_Void
    @PaymentID INT,
    @Reason    NVARCHAR(300),
    @VoidedBy  NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        IF @Reason IS NULL OR LTRIM(RTRIM(@Reason)) = N'' RAISERROR(N'A reason is required to void a payment.', 16, 1);

        DECLARE @BillID INT, @PStatus NVARCHAR(20), @Amount DECIMAL(12,2);
        SELECT @BillID = BillID, @PStatus = Status, @Amount = Amount
        FROM   dbo.tblPayments WITH (UPDLOCK) WHERE PaymentID = @PaymentID;

        IF @BillID IS NULL RAISERROR(N'The payment was not found.', 16, 1);
        IF @PStatus = N'Voided' RAISERROR(N'This payment is already voided.', 16, 1);

        DECLARE @Total DECIMAL(12,2), @Paid DECIMAL(12,2), @BStatus NVARCHAR(20), @AdmStatus NVARCHAR(20);
        SELECT @Total = b.TotalAmount, @Paid = b.AmountPaid, @BStatus = b.Status, @AdmStatus = a.Status
        FROM   dbo.tblBills b WITH (UPDLOCK) JOIN dbo.tblAdmissions a ON a.AdmissionID = b.AdmissionID
        WHERE  b.BillID = @BillID;

        IF @AdmStatus = N'Discharged' RAISERROR(N'The patient is already discharged. Payments can no longer be voided.', 16, 1);
        IF @BStatus = N'Voided' RAISERROR(N'The bill was voided.', 16, 1);

        UPDATE dbo.tblPayments
        SET    Status = N'Voided', VoidReason = LTRIM(RTRIM(@Reason)), VoidedBy = @VoidedBy, VoidedAt = SYSUTCDATETIME()
        WHERE  PaymentID = @PaymentID;

        UPDATE dbo.tblBills
        SET    AmountPaid = @Paid - @Amount,
               Status = CASE WHEN @Paid - @Amount <= 0 THEN N'Open' ELSE N'PartiallyPaid' END
        WHERE  BillID = @BillID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblPayments_GetByBill
    @BillID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT PaymentID, ReceiptNo, BillID, PaymentDate, Amount, Method, ReferenceNo, ReceivedBy, Status, VoidReason
    FROM   dbo.tblPayments WHERE BillID = @BillID
    ORDER BY PaymentDate, PaymentID;
END
GO

-- @From and @To are inclusive dates. @PatientID NULL = every patient.
CREATE PROCEDURE dbo.usp_tblPayments_GetHistory
    @From      DATE,
    @To        DATE,
    @PatientID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.PaymentID, p.ReceiptNo, p.BillID, p.PaymentDate, p.Amount, p.Method, p.ReferenceNo,
           p.ReceivedBy, p.Status, p.VoidReason,
           b.BillNo, pt.LastName + N', ' + pt.FirstName AS PatientName
    FROM   dbo.tblPayments p
    JOIN   dbo.tblBills b ON b.BillID = p.BillID
    JOIN   dbo.tblAdmissions a ON a.AdmissionID = b.AdmissionID
    JOIN   dbo.tblPatients pt ON pt.PatientID = a.PatientID
    WHERE  p.PaymentDate >= @From AND p.PaymentDate < DATEADD(DAY, 1, @To)
      AND  (@PatientID IS NULL OR a.PatientID = @PatientID)
    ORDER BY p.PaymentDate DESC, p.PaymentID DESC;
END
GO

CREATE PROCEDURE dbo.usp_Receipt_GetByPayment
    @PaymentID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.PaymentID, p.ReceiptNo, p.PaymentDate,
           pt.LastName + N', ' + pt.FirstName AS PatientName,
           b.BillNo, a.AdmissionNo, p.Amount, p.Method, p.ReferenceNo, b.TotalAmount,
           b.TotalAmount - ISNULL((SELECT SUM(x.Amount) FROM dbo.tblPayments x
                                   WHERE x.BillID = p.BillID AND x.Status = N'Posted' AND x.PaymentID <= p.PaymentID), 0)
               AS BalanceAfter,
           p.ReceivedBy
    FROM   dbo.tblPayments p
    JOIN   dbo.tblBills b ON b.BillID = p.BillID
    JOIN   dbo.tblAdmissions a ON a.AdmissionID = b.AdmissionID
    JOIN   dbo.tblPatients pt ON pt.PatientID = a.PatientID
    WHERE  p.PaymentID = @PaymentID;
END
GO

-- ---- StoredProcedure/usp_reports.sql ----
GO
-- Report procedures (DB-05). Read-only. @From / @To are inclusive dates.

CREATE PROCEDURE dbo.usp_Report_BillingSummary
    @From DATE,
    @To   DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(*)                                   AS BillsGenerated,
           ISNULL(SUM(RoomCharges + ServiceCharges), 0) AS GrossBilled,
           ISNULL(SUM(Discount), 0)                   AS TotalDiscounts,
           ISNULL(SUM(TotalAmount), 0)                AS NetBilled,
           ISNULL(SUM(AmountPaid), 0)                 AS TotalCollected,
           ISNULL(SUM(Balance), 0)                    AS OutstandingBalance
    FROM   dbo.tblBills
    WHERE  Status <> N'Voided'
      AND  GeneratedAt >= @From AND GeneratedAt < DATEADD(DAY, 1, @To);
END
GO

CREATE PROCEDURE dbo.usp_Report_PaymentHistory
    @From      DATE,
    @To        DATE,
    @PatientID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.PaymentDate, p.ReceiptNo, b.BillNo,
           pt.LastName + N', ' + pt.FirstName AS PatientName,
           p.Method, p.ReferenceNo, p.Amount, p.ReceivedBy, p.Status
    FROM   dbo.tblPayments p
    JOIN   dbo.tblBills b ON b.BillID = p.BillID
    JOIN   dbo.tblAdmissions a ON a.AdmissionID = b.AdmissionID
    JOIN   dbo.tblPatients pt ON pt.PatientID = a.PatientID
    WHERE  p.PaymentDate >= @From AND p.PaymentDate < DATEADD(DAY, 1, @To)
      AND  (@PatientID IS NULL OR a.PatientID = @PatientID)
    ORDER BY p.PaymentDate DESC, p.PaymentID DESC;
END
GO

-- One row per payment method for the day, only posted (not voided) payments
CREATE PROCEDURE dbo.usp_Report_DailyCollections
    @Date DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Method, COUNT(*) AS PaymentCount, SUM(Amount) AS TotalAmount
    FROM   dbo.tblPayments
    WHERE  Status = N'Posted'
      AND  PaymentDate >= @Date AND PaymentDate < DATEADD(DAY, 1, @Date)
    GROUP BY Method
    ORDER BY Method;
END
GO

CREATE PROCEDURE dbo.usp_Report_OutstandingBalances
AS
BEGIN
    SET NOCOUNT ON;
    SELECT b.BillNo, a.AdmissionNo, pt.LastName + N', ' + pt.FirstName AS PatientName,
           b.TotalAmount, b.AmountPaid, b.Balance, b.Status, b.GeneratedAt
    FROM   dbo.tblBills b
    JOIN   dbo.tblAdmissions a ON a.AdmissionID = b.AdmissionID
    JOIN   dbo.tblPatients pt ON pt.PatientID = a.PatientID
    WHERE  b.Status <> N'Voided' AND b.Balance > 0
    ORDER BY b.Balance DESC;
END
GO

CREATE PROCEDURE dbo.usp_Report_Admissions
    @From   DATE,
    @To     DATE,
    @Status NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT a.AdmissionNo, pt.LastName + N', ' + pt.FirstName AS PatientName, ra.RoomNo,
           a.DepartmentCode, a.DiagnosisCode, a.AttendingPhysician, a.Status, a.AdmitDate, a.DischargeDate
    FROM   dbo.tblAdmissions a
    JOIN   dbo.tblPatients pt ON pt.PatientID = a.PatientID
    LEFT JOIN dbo.tblRoomAssignments ra ON ra.AssignmentID = a.AssignmentID
    WHERE  a.AdmitDate >= @From AND a.AdmitDate < DATEADD(DAY, 1, @To)
      AND  (@Status IS NULL OR a.Status = @Status)
    ORDER BY a.AdmitDate DESC;
END
GO

CREATE PROCEDURE dbo.usp_Report_RoomOccupancy
AS
BEGIN
    SET NOCOUNT ON;
    SELECT r.RoomNo, r.RoomType, r.Rate, r.Capacity,
           (SELECT COUNT(*) FROM dbo.tblRoomAssignments currentAssignment
            WHERE currentAssignment.RoomNo = r.RoomNo AND currentAssignment.DischargeDate IS NULL) AS OccupiedBeds,
           r.Capacity - (SELECT COUNT(*) FROM dbo.tblRoomAssignments currentAssignment
                         WHERE currentAssignment.RoomNo = r.RoomNo AND currentAssignment.DischargeDate IS NULL) AS AvailableBeds,
           CASE WHEN r.Status IN (N'Maintenance', N'Reserved') THEN r.Status
                WHEN (SELECT COUNT(*) FROM dbo.tblRoomAssignments currentAssignment
                      WHERE currentAssignment.RoomNo = r.RoomNo AND currentAssignment.DischargeDate IS NULL) >= r.Capacity
                THEN N'Occupied' ELSE N'Available' END AS Status,
           pt.LastName + N', ' + pt.FirstName AS PatientName,
           ra.AdmitDate,
           CASE WHEN ra.AssignmentID IS NULL THEN NULL
                ELSE DATEDIFF(DAY, ra.AdmitDate, SYSUTCDATETIME()) + 1 END AS DaysStayed
    FROM   dbo.tblRooms r
    LEFT JOIN dbo.tblRoomAssignments ra ON ra.RoomNo = r.RoomNo AND ra.DischargeDate IS NULL
    LEFT JOIN dbo.tblPatients pt ON pt.PatientID = ra.PatientID
    WHERE  r.IsActive = 1
    ORDER BY r.RoomNo;
END
GO

CREATE PROCEDURE dbo.usp_Report_DischargeSummary
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT a.AdmissionNo, pt.LastName + N', ' + pt.FirstName AS PatientName, ra.RoomNo,
           a.DepartmentCode, a.DiagnosisCode, a.AttendingPhysician, a.Reason,
           a.AdmitDate, a.DischargeDate, a.DischargeSummary,
           b.BillNo, b.TotalAmount, b.AmountPaid, b.Balance
    FROM   dbo.tblAdmissions a
    JOIN   dbo.tblPatients pt ON pt.PatientID = a.PatientID
    LEFT JOIN dbo.tblRoomAssignments ra ON ra.AssignmentID = a.AssignmentID
    LEFT JOIN dbo.tblBills b ON b.AdmissionID = a.AdmissionID AND b.Status <> N'Voided'
    WHERE  a.AdmissionID = @AdmissionID;
END
GO

CREATE PROCEDURE dbo.usp_Dashboard_Counts
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        (SELECT COUNT(*) FROM dbo.tblAdmissions WHERE Status = N'Admitted')                       AS ActiveAdmissions,
        (SELECT COUNT(*) FROM dbo.tblRooms r WHERE r.IsActive = 1 AND r.Status NOT IN (N'Maintenance', N'Reserved')
            AND (SELECT COUNT(*) FROM dbo.tblRoomAssignments a WHERE a.RoomNo = r.RoomNo AND a.DischargeDate IS NULL) < r.Capacity) AS AvailableRooms,
        (SELECT COUNT(*) FROM dbo.tblBills WHERE Status IN (N'Open', N'PartiallyPaid'))            AS UnpaidBills,
        (SELECT ISNULL(SUM(Amount), 0) FROM dbo.tblPayments
          WHERE Status = N'Posted' AND PaymentDate >= CAST(SYSUTCDATETIME() AS DATE))              AS TodaysCollections;
END
GO

-- ---- Table/tblRoomTransfers.sql ----
GO
CREATE TABLE dbo.tblRoomTransfers
(
    TransferID   INT IDENTITY(1,1) NOT NULL,
    AdmissionID  INT               NOT NULL,
    PatientID    INT               NOT NULL,
    FromRoomNo   NVARCHAR(20)      NOT NULL,
    FromBedNo    NVARCHAR(20)      NULL,
    ToRoomNo     NVARCHAR(20)      NOT NULL,
    ToBedNo      NVARCHAR(20)      NULL,
    Reason       NVARCHAR(500)     NULL,
    TransferredBy NVARCHAR(200)    NULL,
    TransferDate DATETIME2(0)      NOT NULL CONSTRAINT DF_tblRoomTransfers_Date DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_tblRoomTransfers PRIMARY KEY CLUSTERED (TransferID),
    CONSTRAINT FK_tblRoomTransfers_Admission FOREIGN KEY (AdmissionID) REFERENCES dbo.tblAdmissions (AdmissionID),
    CONSTRAINT FK_tblRoomTransfers_Patient FOREIGN KEY (PatientID) REFERENCES dbo.tblPatients (PatientID)
);
GO
GO

-- ---- Table/tblDischargeAgreements.sql ----
GO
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
GO

-- ---- Table/tblMedicalCertificates.sql ----
GO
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
GO

-- ---- StoredProcedure/usp_tblUsers_GetClinicalStaff.sql ----
GO
CREATE PROCEDURE dbo.usp_tblUsers_GetClinicalStaff
    @Role      NVARCHAR(30)  = NULL,
    @Specialty NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UserID, FullName, Email, Role, Specialty
    FROM dbo.tblUsers
    WHERE IsActive = 1
      AND (@Role IS NULL OR Role = @Role)
      AND (@Specialty IS NULL OR Specialty = @Specialty)
    ORDER BY FullName;
END
GO

CREATE PROCEDURE dbo.usp_tblUsers_GetDoctorSpecialties
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DISTINCT Specialty
    FROM   dbo.tblUsers
    WHERE  IsActive = 1 AND Role = N'Doctor' AND Specialty IS NOT NULL AND LTRIM(RTRIM(Specialty)) <> N''
    ORDER BY Specialty;
END
GO
GO

-- ---- StoredProcedure/usp_tblAdmissions_TransferRoom.sql ----
GO
CREATE PROCEDURE dbo.usp_tblAdmissions_TransferRoom
    @AdmissionID   INT,
    @ToRoomNo      NVARCHAR(20),
    @ToBedNo       NVARCHAR(20)  = NULL,
    @Reason        NVARCHAR(500) = NULL,
    @TransferredBy NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @PatientID INT, @OldAssignmentID INT, @FromRoomNo NVARCHAR(20), @FromBedNo NVARCHAR(20);
        SELECT @PatientID = a.PatientID, @OldAssignmentID = a.AssignmentID,
               @FromRoomNo = ra.RoomNo, @FromBedNo = ra.BedNo
        FROM dbo.tblAdmissions a
        JOIN dbo.tblRoomAssignments ra ON ra.AssignmentID = a.AssignmentID
        WHERE a.AdmissionID = @AdmissionID AND a.Status = N'Admitted';

        IF @PatientID IS NULL
            RAISERROR(N'Active admission not found.', 16, 1);

        IF @FromRoomNo = @ToRoomNo AND ISNULL(@FromBedNo, N'') = ISNULL(@ToBedNo, N'')
            RAISERROR(N'Select a different room or bed for transfer.', 16, 1);

        DECLARE @Capacity INT, @RoomStatus NVARCHAR(30);
        SELECT @Capacity = Capacity, @RoomStatus = Status
        FROM dbo.tblRooms WITH (UPDLOCK, HOLDLOCK)
        WHERE RoomNo = @ToRoomNo AND IsActive = 1;

        IF @Capacity IS NULL OR @RoomStatus IN (N'Maintenance', N'Reserved')
            RAISERROR(N'Destination room is not available.', 16, 1);

        DECLARE @Occupied INT = (
            SELECT COUNT(*) FROM dbo.tblRoomAssignments WITH (UPDLOCK, HOLDLOCK)
            WHERE RoomNo = @ToRoomNo AND DischargeDate IS NULL AND AssignmentID <> @OldAssignmentID
        );
        IF @Occupied >= @Capacity
            RAISERROR(N'Destination room is at full capacity.', 16, 1);

        IF @ToBedNo IS NOT NULL AND EXISTS (
            SELECT 1 FROM dbo.tblRoomAssignments WITH (UPDLOCK, HOLDLOCK)
            WHERE RoomNo = @ToRoomNo AND BedNo = @ToBedNo AND DischargeDate IS NULL AND AssignmentID <> @OldAssignmentID)
            RAISERROR(N'Selected bed is already occupied.', 16, 1);

        DECLARE @Now DATETIME2(0) = SYSUTCDATETIME();

        UPDATE dbo.tblRoomAssignments SET DischargeDate = @Now WHERE AssignmentID = @OldAssignmentID;
        UPDATE dbo.tblRooms
        SET Status = CASE WHEN (SELECT COUNT(*) FROM dbo.tblRoomAssignments WHERE RoomNo = @FromRoomNo AND DischargeDate IS NULL) >= Capacity
                          THEN N'Occupied' ELSE N'Available' END,
            UpdatedAt = @Now
        WHERE RoomNo = @FromRoomNo AND Status IN (N'Available', N'Occupied');

        INSERT INTO dbo.tblRoomAssignments (PatientID, RoomNo, BedNo, AdmitDate, Notes, CreatedBy)
        VALUES (@PatientID, @ToRoomNo, @ToBedNo, @Now, @Reason, @TransferredBy);
        DECLARE @NewAssignmentID INT = CAST(SCOPE_IDENTITY() AS INT);

        UPDATE dbo.tblRooms
        SET Status = CASE WHEN (SELECT COUNT(*) FROM dbo.tblRoomAssignments WHERE RoomNo = @ToRoomNo AND DischargeDate IS NULL) >= Capacity
                          THEN N'Occupied' ELSE N'Available' END,
            UpdatedAt = @Now
        WHERE RoomNo = @ToRoomNo AND Status IN (N'Available', N'Occupied');

        UPDATE dbo.tblAdmissions SET AssignmentID = @NewAssignmentID, UpdatedAt = @Now WHERE AdmissionID = @AdmissionID;

        INSERT INTO dbo.tblRoomTransfers (AdmissionID, PatientID, FromRoomNo, FromBedNo, ToRoomNo, ToBedNo, Reason, TransferredBy, TransferDate)
        VALUES (@AdmissionID, @PatientID, @FromRoomNo, @FromBedNo, @ToRoomNo, @ToBedNo, @Reason, @TransferredBy, @Now);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS TransferID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO
GO

-- ---- StoredProcedure/usp_tblAdmissions_GetActive.sql ----
GO
CREATE PROCEDURE dbo.usp_tblAdmissions_GetActive
AS
BEGIN
    SET NOCOUNT ON;
    SELECT a.AdmissionID, a.AdmissionNo, a.PatientID, p.LastName + N', ' + p.FirstName AS PatientName,
           a.AssignmentID, ra.RoomNo, ra.BedNo, a.DepartmentCode, a.DiagnosisCode,
           COALESCE(NULLIF(a.Diagnosis, N''), dc.Description, a.DiagnosisCode) AS DiagnosisName,
           a.Symptoms, a.Diagnosis, a.DoctorUserID, a.AttendingPhysician, a.DoctorSpecialty,
           a.NurseUserID, a.AppointedNurse, a.CompanionName, a.CompanionRelation,
           a.CompanionRelationOther, a.CompanionContact, a.Reason, a.HasPaymentAgreement,
           a.Status, a.AdmitDate, a.DischargeDate, a.DischargeSummary, a.CreatedBy, stay.DaysStayed,
           CONVERT(DECIMAL(12,2), CASE WHEN a.Status = N'Admitted' OR bill.TotalAmount IS NULL
               THEN ISNULL(r.Rate, 0) * stay.DaysStayed + ISNULL(charges.ServiceTotal, 0)
               ELSE bill.TotalAmount END) AS RunningTotal
    FROM dbo.tblAdmissions a
    JOIN dbo.tblPatients p ON p.PatientID = a.PatientID
    LEFT JOIN dbo.tblRoomAssignments ra ON ra.AssignmentID = a.AssignmentID
    LEFT JOIN dbo.tblRooms r ON r.RoomNo = ra.RoomNo
    LEFT JOIN dbo.tblDiagnosisCodes dc ON dc.Code = a.DiagnosisCode AND dc.IsDeleted = 0
    OUTER APPLY
    (
        SELECT SUM(c.LineTotal) AS ServiceTotal
        FROM dbo.tblAdmissionCharges c
        WHERE c.AdmissionID = a.AdmissionID AND c.IsVoided = 0
    ) charges
    CROSS APPLY (SELECT COALESCE(a.DischargeDate, SYSUTCDATETIME()) AS EndDate) stayEnd
    CROSS APPLY
    (
        SELECT CASE WHEN stayEnd.EndDate <= a.AdmitDate THEN 1
               ELSE (DATEDIFF(HOUR, a.AdmitDate, stayEnd.EndDate) + 23) / 24 END AS DaysStayed
    ) stay
    OUTER APPLY
    (
        SELECT TOP (1) b.TotalAmount
        FROM dbo.tblBills b
        WHERE b.AdmissionID = a.AdmissionID AND b.Status <> N'Voided'
        ORDER BY b.GeneratedAt DESC, b.BillID DESC
    ) bill
    WHERE a.Status = N'Admitted'
    ORDER BY a.AdmitDate DESC;
END
GO
GO

-- ---- StoredProcedure/usp_tblAdmissions_GetById.sql ----
GO
CREATE PROCEDURE dbo.usp_tblAdmissions_GetById
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT a.AdmissionID, a.AdmissionNo, a.PatientID, p.LastName + N', ' + p.FirstName AS PatientName,
           a.AssignmentID, ra.RoomNo, ra.BedNo, a.DepartmentCode, a.DiagnosisCode,
           COALESCE(NULLIF(a.Diagnosis, N''), dc.Description, a.DiagnosisCode) AS DiagnosisName,
           a.Symptoms, a.Diagnosis, a.DoctorUserID, a.AttendingPhysician, a.DoctorSpecialty,
           a.NurseUserID, a.AppointedNurse, a.CompanionName, a.CompanionRelation,
           a.CompanionRelationOther, a.CompanionContact, a.Reason, a.HasPaymentAgreement,
           a.Status, a.AdmitDate, a.DischargeDate, a.DischargeSummary, a.CreatedBy
    FROM dbo.tblAdmissions a
    JOIN dbo.tblPatients p ON p.PatientID = a.PatientID
    LEFT JOIN dbo.tblRoomAssignments ra ON ra.AssignmentID = a.AssignmentID
    LEFT JOIN dbo.tblDiagnosisCodes dc ON dc.Code = a.DiagnosisCode AND dc.IsDeleted = 0
    WHERE a.AdmissionID = @AdmissionID;
END
GO
GO

-- ---- StoredProcedure/usp_tblAdmissions_GetByPatient.sql ----
GO
CREATE PROCEDURE dbo.usp_tblAdmissions_GetByPatient
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT a.AdmissionID, a.AdmissionNo, a.PatientID, p.LastName + N', ' + p.FirstName AS PatientName,
           a.AssignmentID, ra.RoomNo, ra.BedNo, a.DepartmentCode, a.DiagnosisCode,
           COALESCE(NULLIF(a.Diagnosis, N''), dc.Description, a.DiagnosisCode) AS DiagnosisName,
           a.Symptoms, a.Diagnosis, a.DoctorUserID, a.AttendingPhysician, a.DoctorSpecialty,
           a.NurseUserID, a.AppointedNurse, a.CompanionName, a.CompanionRelation,
           a.CompanionRelationOther, a.CompanionContact, a.Reason, a.HasPaymentAgreement,
           a.Status, a.AdmitDate, a.DischargeDate, a.DischargeSummary, a.CreatedBy
    FROM dbo.tblAdmissions a
    JOIN dbo.tblPatients p ON p.PatientID = a.PatientID
    LEFT JOIN dbo.tblRoomAssignments ra ON ra.AssignmentID = a.AssignmentID
    LEFT JOIN dbo.tblDiagnosisCodes dc ON dc.Code = a.DiagnosisCode AND dc.IsDeleted = 0
    WHERE a.PatientID = @PatientID
    ORDER BY a.AdmitDate DESC;
END
GO
GO

-- ---- StoredProcedure/usp_tblAdmissions_Search.sql ----
GO
CREATE PROCEDURE dbo.usp_tblAdmissions_Search
    @SearchTerm NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @t NVARCHAR(202) = N'%' + ISNULL(LTRIM(RTRIM(@SearchTerm)), N'') + N'%';
    SELECT a.AdmissionID, a.AdmissionNo, a.PatientID, p.LastName + N', ' + p.FirstName AS PatientName,
           a.AssignmentID, ra.RoomNo, ra.BedNo, a.DepartmentCode, a.DiagnosisCode,
           COALESCE(NULLIF(a.Diagnosis, N''), dc.Description, a.DiagnosisCode) AS DiagnosisName,
           a.Symptoms, a.Diagnosis, a.DoctorUserID, a.AttendingPhysician, a.DoctorSpecialty,
           a.NurseUserID, a.AppointedNurse, a.CompanionName, a.CompanionRelation,
           a.CompanionRelationOther, a.CompanionContact, a.Reason, a.HasPaymentAgreement,
           a.Status, a.AdmitDate, a.DischargeDate, a.DischargeSummary, a.CreatedBy, stay.DaysStayed,
           CONVERT(DECIMAL(12,2), CASE WHEN a.Status = N'Admitted' OR bill.TotalAmount IS NULL
               THEN ISNULL(r.Rate, 0) * stay.DaysStayed + ISNULL(charges.ServiceTotal, 0)
               ELSE bill.TotalAmount END) AS RunningTotal
    FROM dbo.tblAdmissions a
    JOIN dbo.tblPatients p ON p.PatientID = a.PatientID
    LEFT JOIN dbo.tblRoomAssignments ra ON ra.AssignmentID = a.AssignmentID
    LEFT JOIN dbo.tblRooms r ON r.RoomNo = ra.RoomNo
    LEFT JOIN dbo.tblDiagnosisCodes dc ON dc.Code = a.DiagnosisCode AND dc.IsDeleted = 0
    OUTER APPLY
    (
        SELECT SUM(c.LineTotal) AS ServiceTotal
        FROM dbo.tblAdmissionCharges c
        WHERE c.AdmissionID = a.AdmissionID AND c.IsVoided = 0
    ) charges
    CROSS APPLY (SELECT COALESCE(a.DischargeDate, SYSUTCDATETIME()) AS EndDate) stayEnd
    CROSS APPLY
    (
        SELECT CASE WHEN stayEnd.EndDate <= a.AdmitDate THEN 1
               ELSE (DATEDIFF(HOUR, a.AdmitDate, stayEnd.EndDate) + 23) / 24 END AS DaysStayed
    ) stay
    OUTER APPLY
    (
        SELECT TOP (1) b.TotalAmount
        FROM dbo.tblBills b
        WHERE b.AdmissionID = a.AdmissionID AND b.Status <> N'Voided'
        ORDER BY b.GeneratedAt DESC, b.BillID DESC
    ) bill
    WHERE p.FirstName LIKE @t OR p.LastName LIKE @t
       OR p.FirstName + N' ' + p.LastName LIKE @t
       OR a.AdmissionNo LIKE @t OR ra.RoomNo LIKE @t
    ORDER BY a.AdmitDate DESC;
END
GO
GO

-- ---- StoredProcedure/usp_tblAdmissions_Discharge.sql ----
GO
CREATE PROCEDURE dbo.usp_tblAdmissions_Discharge
    @AdmissionID      INT,
    @DischargeSummary NVARCHAR(1000) = NULL,
    @DischargedBy     NVARCHAR(200)  = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @Status NVARCHAR(20), @AssignmentID INT, @RoomNo NVARCHAR(20);

        SELECT @Status = Status, @AssignmentID = AssignmentID
        FROM dbo.tblAdmissions WITH (UPDLOCK) WHERE AdmissionID = @AdmissionID;

        IF @Status IS NULL RAISERROR(N'The admission was not found.', 16, 1);
        IF @Status <> N'Admitted' RAISERROR(N'This admission is not active.', 16, 1);

        IF NOT EXISTS (SELECT 1 FROM dbo.tblBills WHERE AdmissionID = @AdmissionID AND Status = N'Paid')
           AND NOT EXISTS (SELECT 1 FROM dbo.tblDischargeAgreements WHERE AdmissionID = @AdmissionID)
            RAISERROR(N'The bill must be fully paid or a promissory payment agreement must be recorded before discharge.', 16, 1);

        SELECT @RoomNo = RoomNo FROM dbo.tblRoomAssignments WHERE AssignmentID = @AssignmentID;

        SELECT @RoomNo = RoomNo
        FROM dbo.tblRooms WITH (UPDLOCK, HOLDLOCK)
        WHERE RoomNo = @RoomNo;

        UPDATE dbo.tblRoomAssignments
        SET DischargeDate = CASE WHEN SYSUTCDATETIME() < AdmitDate THEN AdmitDate ELSE SYSUTCDATETIME() END
        WHERE AssignmentID = @AssignmentID AND DischargeDate IS NULL;

        UPDATE dbo.tblRooms
        SET Status = CASE WHEN (SELECT COUNT(*) FROM dbo.tblRoomAssignments
                                WHERE RoomNo = @RoomNo AND DischargeDate IS NULL) >= Capacity
                          THEN N'Occupied' ELSE N'Available' END,
            UpdatedAt = SYSUTCDATETIME()
        WHERE RoomNo = @RoomNo AND Status IN (N'Available', N'Occupied');

        UPDATE dbo.tblAdmissions
        SET Status = N'Discharged',
            DischargeDate = CASE WHEN SYSUTCDATETIME() < AdmitDate THEN AdmitDate ELSE SYSUTCDATETIME() END,
            DischargeSummary = @DischargeSummary,
            UpdatedAt = SYSUTCDATETIME()
        WHERE AdmissionID = @AdmissionID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO
GO

-- ---- StoredProcedure/usp_tblRoomTransfers_GetByAdmission.sql ----
GO
CREATE PROCEDURE dbo.usp_tblRoomTransfers_GetByAdmission
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TransferID, AdmissionID, PatientID, FromRoomNo, FromBedNo, ToRoomNo, ToBedNo,
           Reason, TransferredBy, TransferDate
    FROM dbo.tblRoomTransfers
    WHERE AdmissionID = @AdmissionID
    ORDER BY TransferDate DESC, TransferID DESC;
END
GO

CREATE PROCEDURE dbo.usp_tblRoomTransfers_GetByPatient
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.TransferID, t.AdmissionID, a.AdmissionNo, t.PatientID,
           t.FromRoomNo, t.FromBedNo, t.ToRoomNo, t.ToBedNo,
           t.Reason, t.TransferredBy, t.TransferDate
    FROM dbo.tblRoomTransfers t
    JOIN dbo.tblAdmissions a ON a.AdmissionID = t.AdmissionID
    WHERE t.PatientID = @PatientID
    ORDER BY t.TransferDate DESC, t.TransferID DESC;
END
GO
GO

-- ---- StoredProcedure/usp_tblDischargeAgreements_Create.sql ----
GO
CREATE PROCEDURE dbo.usp_tblDischargeAgreements_Create
    @AdmissionID       INT,
    @BillID            INT,
    @PatientID         INT,
    @RemainingBalance  DECIMAL(18,2),
    @PromisedPayDate   DATE,
    @GuarantorName     NVARCHAR(200),
    @GuarantorRelation NVARCHAR(100)  = NULL,
    @GuarantorContact  NVARCHAR(50),
    @Terms             NVARCHAR(1000) = NULL,
    @SignedBy          NVARCHAR(200)  = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.tblDischargeAgreements
            (AdmissionID, BillID, PatientID, RemainingBalance, PromisedPayDate,
             GuarantorName, GuarantorRelation, GuarantorContact, Terms, SignedBy)
        VALUES
            (@AdmissionID, @BillID, @PatientID, @RemainingBalance, @PromisedPayDate,
             @GuarantorName, @GuarantorRelation, @GuarantorContact, @Terms, @SignedBy);

        DECLARE @AgreementID INT = CAST(SCOPE_IDENTITY() AS INT);

        UPDATE dbo.tblAdmissions
        SET HasPaymentAgreement = 1, UpdatedAt = SYSUTCDATETIME()
        WHERE AdmissionID = @AdmissionID;

        COMMIT TRANSACTION;
        SELECT @AgreementID AS AgreementID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblDischargeAgreements_GetByAdmission
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (1) AgreementID, AdmissionID, BillID, PatientID, RemainingBalance,
           PromisedPayDate, GuarantorName, GuarantorRelation, GuarantorContact,
           Terms, SignedBy, CreatedAt
    FROM dbo.tblDischargeAgreements
    WHERE AdmissionID = @AdmissionID
    ORDER BY CreatedAt DESC, AgreementID DESC;
END
GO

CREATE PROCEDURE dbo.usp_tblDischargeAgreements_GetOverdue
    @AsOf DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Today DATE = ISNULL(@AsOf, CAST(SYSUTCDATETIME() AS DATE));

    -- Promissory agreements whose promised date has passed and whose bill still has a balance.
    SELECT g.AgreementID, g.AdmissionID, a.AdmissionNo, g.PatientID,
           p.LastName + N', ' + p.FirstName AS PatientName,
           g.BillID, g.RemainingBalance AS PromisedBalance, b.Balance AS CurrentBalance,
           g.PromisedPayDate, DATEDIFF(DAY, g.PromisedPayDate, @Today) AS DaysOverdue,
           g.GuarantorName, g.GuarantorContact
    FROM   dbo.tblDischargeAgreements g
    JOIN   dbo.tblBills      b ON b.BillID = g.BillID
    JOIN   dbo.tblAdmissions a ON a.AdmissionID = g.AdmissionID
    JOIN   dbo.tblPatients   p ON p.PatientID = g.PatientID
    WHERE  g.PromisedPayDate < @Today AND b.Balance > 0
    ORDER BY g.PromisedPayDate, g.AgreementID;
END
GO
GO

-- ---- StoredProcedure/usp_tblMedicalCertificates_Create.sql ----
GO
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
GO

-- ---- Table/tblMedications.sql ----
GO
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
GO

-- ---- Table/tblAdmissionDoctors.sql ----
GO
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
GO

-- ---- StoredProcedure/usp_tblMedications.sql ----
GO
CREATE PROCEDURE dbo.usp_tblMedications_Add
    @AdmissionID        INT,
    @DrugName           NVARCHAR(200),
    @Dosage             NVARCHAR(100),
    @Route              NVARCHAR(50)  = NULL,
    @Frequency          NVARCHAR(100),
    @StartDate          DATE          = NULL,
    @EndDate            DATE          = NULL,
    @Instructions       NVARCHAR(500) = NULL,
    @PrescribedByUserID INT           = NULL,
    @PrescribedBy       NVARCHAR(200),
    @CreatedBy          NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        DECLARE @PatientID INT, @Status NVARCHAR(20);
        SELECT @PatientID = PatientID, @Status = Status FROM dbo.tblAdmissions WHERE AdmissionID = @AdmissionID;

        IF @PatientID IS NULL RAISERROR(N'The admission was not found.', 16, 1);
        IF @Status <> N'Admitted' RAISERROR(N'Medicines can only be added to an active admission.', 16, 1);

        INSERT INTO dbo.tblMedications
            (AdmissionID, PatientID, DrugName, Dosage, Route, Frequency, StartDate, EndDate,
             Instructions, PrescribedByUserID, PrescribedBy, CreatedBy)
        VALUES
            (@AdmissionID, @PatientID, @DrugName, @Dosage, @Route, @Frequency,
             ISNULL(@StartDate, CAST(SYSUTCDATETIME() AS DATE)), @EndDate,
             @Instructions, @PrescribedByUserID, @PrescribedBy, @CreatedBy);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS MedicationID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblMedications_GetByAdmission
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MedicationID, AdmissionID, PatientID, DrugName, Dosage, Route, Frequency, StartDate, EndDate,
           Instructions, PrescribedByUserID, PrescribedBy, Status, StoppedReason, StoppedAt, CreatedAt
    FROM   dbo.tblMedications
    WHERE  AdmissionID = @AdmissionID
    ORDER BY CASE WHEN Status = N'Active' THEN 0 ELSE 1 END, StartDate DESC, MedicationID DESC;
END
GO

CREATE PROCEDURE dbo.usp_tblMedications_GetByPatient
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT MedicationID, AdmissionID, PatientID, DrugName, Dosage, Route, Frequency, StartDate, EndDate,
           Instructions, PrescribedByUserID, PrescribedBy, Status, StoppedReason, StoppedAt, CreatedAt
    FROM   dbo.tblMedications
    WHERE  PatientID = @PatientID
    ORDER BY StartDate DESC, MedicationID DESC;
END
GO

CREATE PROCEDURE dbo.usp_tblMedications_Stop
    @MedicationID INT,
    @Reason       NVARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Status NVARCHAR(20);
        SELECT @Status = Status FROM dbo.tblMedications WHERE MedicationID = @MedicationID;

        IF @Status IS NULL RAISERROR(N'The medicine was not found.', 16, 1);
        IF @Status = N'Stopped' RAISERROR(N'This medicine is already stopped.', 16, 1);

        UPDATE dbo.tblMedications
        SET    Status = N'Stopped', StoppedReason = @Reason, StoppedAt = SYSUTCDATETIME()
        WHERE  MedicationID = @MedicationID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO
GO

-- ---- StoredProcedure/usp_tblAdmissionDoctors.sql ----
GO
CREATE PROCEDURE dbo.usp_tblAdmissionDoctors_Add
    @AdmissionID  INT,
    @DoctorUserID INT,
    @DoctorName   NVARCHAR(200),
    @Specialty    NVARCHAR(100) = NULL,
    @Reason       NVARCHAR(300) = NULL,
    @AssignedBy   NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        DECLARE @Status NVARCHAR(20), @Attending INT;
        SELECT @Status = Status, @Attending = DoctorUserID FROM dbo.tblAdmissions WHERE AdmissionID = @AdmissionID;

        IF @Status IS NULL RAISERROR(N'The admission was not found.', 16, 1);
        IF @Status <> N'Admitted' RAISERROR(N'Doctors can only be added to an active admission.', 16, 1);
        IF @Attending = @DoctorUserID RAISERROR(N'This doctor is already the attending doctor.', 16, 1);
        IF EXISTS (SELECT 1 FROM dbo.tblAdmissionDoctors
                   WHERE AdmissionID = @AdmissionID AND DoctorUserID = @DoctorUserID AND RemovedAt IS NULL)
            RAISERROR(N'This doctor is already on the admission.', 16, 1);

        INSERT INTO dbo.tblAdmissionDoctors (AdmissionID, DoctorUserID, DoctorName, Specialty, Reason, AssignedBy)
        VALUES (@AdmissionID, @DoctorUserID, @DoctorName, @Specialty, @Reason, @AssignedBy);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS AdmissionDoctorID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblAdmissionDoctors_Remove
    @AdmissionDoctorID INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblAdmissionDoctors SET RemovedAt = SYSUTCDATETIME()
    WHERE  AdmissionDoctorID = @AdmissionDoctorID AND RemovedAt IS NULL;

    IF @@ROWCOUNT = 0 THROW 50000, N'The doctor was not found on the admission.', 1;
END
GO

-- The attending doctor (from the admission) first, then the specialists added later.
CREATE PROCEDURE dbo.usp_tblAdmissionDoctors_GetByAdmission
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT 0 AS AdmissionDoctorID, a.AdmissionID, a.DoctorUserID, a.AttendingPhysician AS DoctorName,
           a.DoctorSpecialty AS Specialty, CAST(N'Attending' AS NVARCHAR(20)) AS DoctorRole,
           CAST(NULL AS NVARCHAR(300)) AS Reason, a.AdmitDate AS AssignedAt
    FROM   dbo.tblAdmissions a
    WHERE  a.AdmissionID = @AdmissionID AND a.DoctorUserID IS NOT NULL
    UNION ALL
    SELECT d.AdmissionDoctorID, d.AdmissionID, d.DoctorUserID, d.DoctorName, d.Specialty,
           N'Specialist', d.Reason, d.AssignedAt
    FROM   dbo.tblAdmissionDoctors d
    WHERE  d.AdmissionID = @AdmissionID AND d.RemovedAt IS NULL
    ORDER BY AdmissionDoctorID, AssignedAt;
END
GO
GO

-- ---- Seed/Seed_Lookups.sql ----
GO
-- Lookup data (re-runnable: each row is inserted only when its code is missing)
SET NOCOUNT ON;

-- Diagnosis codes
IF NOT EXISTS (SELECT 1 FROM dbo.tblDiagnosisCodes WHERE Code = N'A00' AND IsDeleted = 0)
    INSERT INTO dbo.tblDiagnosisCodes (Code, Description, Status) VALUES (N'A00', N'Cholera', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDiagnosisCodes WHERE Code = N'J18' AND IsDeleted = 0)
    INSERT INTO dbo.tblDiagnosisCodes (Code, Description, Status) VALUES (N'J18', N'Pneumonia, unspecified', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDiagnosisCodes WHERE Code = N'I10' AND IsDeleted = 0)
    INSERT INTO dbo.tblDiagnosisCodes (Code, Description, Status) VALUES (N'I10', N'Essential hypertension', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDiagnosisCodes WHERE Code = N'E11' AND IsDeleted = 0)
    INSERT INTO dbo.tblDiagnosisCodes (Code, Description, Status) VALUES (N'E11', N'Type 2 diabetes mellitus', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDiagnosisCodes WHERE Code = N'K35' AND IsDeleted = 0)
    INSERT INTO dbo.tblDiagnosisCodes (Code, Description, Status) VALUES (N'K35', N'Acute appendicitis', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDiagnosisCodes WHERE Code = N'S72' AND IsDeleted = 0)
    INSERT INTO dbo.tblDiagnosisCodes (Code, Description, Status) VALUES (N'S72', N'Fracture of femur', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDiagnosisCodes WHERE Code = N'O80' AND IsDeleted = 0)
    INSERT INTO dbo.tblDiagnosisCodes (Code, Description, Status) VALUES (N'O80', N'Normal delivery', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDiagnosisCodes WHERE Code = N'J45' AND IsDeleted = 0)
    INSERT INTO dbo.tblDiagnosisCodes (Code, Description, Status) VALUES (N'J45', N'Asthma', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDiagnosisCodes WHERE Code = N'N39' AND IsDeleted = 0)
    INSERT INTO dbo.tblDiagnosisCodes (Code, Description, Status) VALUES (N'N39', N'Urinary tract infection', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDiagnosisCodes WHERE Code = N'R50' AND IsDeleted = 0)
    INSERT INTO dbo.tblDiagnosisCodes (Code, Description, Status) VALUES (N'R50', N'Fever of unknown origin', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDiagnosisCodes WHERE Code = N'M54' AND IsDeleted = 0)
    INSERT INTO dbo.tblDiagnosisCodes (Code, Description, Status) VALUES (N'M54', N'Back pain', N'Active');

-- Drug categories
IF NOT EXISTS (SELECT 1 FROM dbo.tblDrugCategories WHERE Code = N'ANTIB' AND IsDeleted = 0)
    INSERT INTO dbo.tblDrugCategories (Code, Name, Status) VALUES (N'ANTIB', N'Antibiotics', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDrugCategories WHERE Code = N'ANALG' AND IsDeleted = 0)
    INSERT INTO dbo.tblDrugCategories (Code, Name, Status) VALUES (N'ANALG', N'Analgesics', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDrugCategories WHERE Code = N'CARDIO' AND IsDeleted = 0)
    INSERT INTO dbo.tblDrugCategories (Code, Name, Status) VALUES (N'CARDIO', N'Cardiovascular', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDrugCategories WHERE Code = N'ANTID' AND IsDeleted = 0)
    INSERT INTO dbo.tblDrugCategories (Code, Name, Status) VALUES (N'ANTID', N'Antidiabetics', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDrugCategories WHERE Code = N'VITAM' AND IsDeleted = 0)
    INSERT INTO dbo.tblDrugCategories (Code, Name, Status) VALUES (N'VITAM', N'Vitamins and supplements', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDrugCategories WHERE Code = N'IVFLU' AND IsDeleted = 0)
    INSERT INTO dbo.tblDrugCategories (Code, Name, Status) VALUES (N'IVFLU', N'IV fluids', N'Active');

-- Room types
IF NOT EXISTS (SELECT 1 FROM dbo.tblRoomTypes WHERE Code = N'GEN' AND IsDeleted = 0)
    INSERT INTO dbo.tblRoomTypes (Code, Name, Status) VALUES (N'GEN', N'General Ward', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblRoomTypes WHERE Code = N'ICU' AND IsDeleted = 0)
    INSERT INTO dbo.tblRoomTypes (Code, Name, Status) VALUES (N'ICU', N'Intensive Care', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblRoomTypes WHERE Code = N'PRV' AND IsDeleted = 0)
    INSERT INTO dbo.tblRoomTypes (Code, Name, Status) VALUES (N'PRV', N'Private Room', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblRoomTypes WHERE Code = N'SEMI' AND IsDeleted = 0)
    INSERT INTO dbo.tblRoomTypes (Code, Name, Status) VALUES (N'SEMI', N'Semi-private Room', N'Active');

-- Departments
IF NOT EXISTS (SELECT 1 FROM dbo.tblDepartmentTypes WHERE Code = N'EMR' AND IsDeleted = 0)
    INSERT INTO dbo.tblDepartmentTypes (Code, Name, Status) VALUES (N'EMR', N'Emergency', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDepartmentTypes WHERE Code = N'MED' AND IsDeleted = 0)
    INSERT INTO dbo.tblDepartmentTypes (Code, Name, Status) VALUES (N'MED', N'Internal Medicine', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDepartmentTypes WHERE Code = N'SURG' AND IsDeleted = 0)
    INSERT INTO dbo.tblDepartmentTypes (Code, Name, Status) VALUES (N'SURG', N'Surgery', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDepartmentTypes WHERE Code = N'PED' AND IsDeleted = 0)
    INSERT INTO dbo.tblDepartmentTypes (Code, Name, Status) VALUES (N'PED', N'Pediatrics', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDepartmentTypes WHERE Code = N'OBG' AND IsDeleted = 0)
    INSERT INTO dbo.tblDepartmentTypes (Code, Name, Status) VALUES (N'OBG', N'Obstetrics and Gynecology', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDepartmentTypes WHERE Code = N'CAR' AND IsDeleted = 0)
    INSERT INTO dbo.tblDepartmentTypes (Code, Name, Status) VALUES (N'CAR', N'Cardiology', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDepartmentTypes WHERE Code = N'NEU' AND IsDeleted = 0)
    INSERT INTO dbo.tblDepartmentTypes (Code, Name, Status) VALUES (N'NEU', N'Neurology', N'Active');
IF NOT EXISTS (SELECT 1 FROM dbo.tblDepartmentTypes WHERE Code = N'ORT' AND IsDeleted = 0)
    INSERT INTO dbo.tblDepartmentTypes (Code, Name, Status) VALUES (N'ORT', N'Orthopedics', N'Active');

-- Rooms (rate is per day, in pesos)
IF NOT EXISTS (SELECT 1 FROM dbo.tblRooms WHERE RoomNo = N'101')
    INSERT INTO dbo.tblRooms (RoomNo, RoomType, Rate, Capacity) VALUES (N'101', N'GEN', 800, 4);
IF NOT EXISTS (SELECT 1 FROM dbo.tblRooms WHERE RoomNo = N'102')
    INSERT INTO dbo.tblRooms (RoomNo, RoomType, Rate, Capacity) VALUES (N'102', N'GEN', 800, 4);
IF NOT EXISTS (SELECT 1 FROM dbo.tblRooms WHERE RoomNo = N'103')
    INSERT INTO dbo.tblRooms (RoomNo, RoomType, Rate, Capacity) VALUES (N'103', N'GEN', 800, 4);
IF NOT EXISTS (SELECT 1 FROM dbo.tblRooms WHERE RoomNo = N'201')
    INSERT INTO dbo.tblRooms (RoomNo, RoomType, Rate, Capacity) VALUES (N'201', N'SEMI', 1500, 2);
IF NOT EXISTS (SELECT 1 FROM dbo.tblRooms WHERE RoomNo = N'202')
    INSERT INTO dbo.tblRooms (RoomNo, RoomType, Rate, Capacity) VALUES (N'202', N'SEMI', 1500, 2);
IF NOT EXISTS (SELECT 1 FROM dbo.tblRooms WHERE RoomNo = N'301')
    INSERT INTO dbo.tblRooms (RoomNo, RoomType, Rate, Capacity) VALUES (N'301', N'PRV', 3000, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.tblRooms WHERE RoomNo = N'302')
    INSERT INTO dbo.tblRooms (RoomNo, RoomType, Rate, Capacity) VALUES (N'302', N'PRV', 3000, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.tblRooms WHERE RoomNo = N'303')
    INSERT INTO dbo.tblRooms (RoomNo, RoomType, Rate, Capacity) VALUES (N'303', N'PRV', 3200, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.tblRooms WHERE RoomNo = N'ICU-A')
    INSERT INTO dbo.tblRooms (RoomNo, RoomType, Rate, Capacity) VALUES (N'ICU-A', N'ICU', 6000, 1);
IF NOT EXISTS (SELECT 1 FROM dbo.tblRooms WHERE RoomNo = N'ICU-B')
    INSERT INTO dbo.tblRooms (RoomNo, RoomType, Rate, Capacity) VALUES (N'ICU-B', N'ICU', 6000, 1);

DECLARE @WardRoom INT = 104;
WHILE @WardRoom <= 115
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.tblRooms WHERE RoomNo = CONVERT(NVARCHAR(20), @WardRoom))
        INSERT INTO dbo.tblRooms (RoomNo, RoomType, Rate, Capacity)
        VALUES (CONVERT(NVARCHAR(20), @WardRoom), N'GEN', 800, 4);
    SET @WardRoom += 1;
END;

DECLARE @AdditionalRoom INT = 304;
WHILE @AdditionalRoom <= 307
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.tblRooms WHERE RoomNo = CONVERT(NVARCHAR(20), @AdditionalRoom))
        INSERT INTO dbo.tblRooms (RoomNo, RoomType, Rate, Capacity)
        VALUES (CONVERT(NVARCHAR(20), @AdditionalRoom), N'GEN', 800, 4);
    SET @AdditionalRoom += 1;
END;

UPDATE dbo.tblRooms
SET Capacity = CASE
    WHEN RoomNo BETWEEN N'101' AND N'115' THEN 4
    WHEN RoomNo IN (N'201', N'202') THEN 2
    WHEN RoomNo BETWEEN N'301' AND N'303' OR RoomNo IN (N'ICU-A', N'ICU-B') THEN 1
    WHEN RoomNo BETWEEN N'304' AND N'307' THEN 4
END
WHERE RoomNo BETWEEN N'101' AND N'115'
   OR RoomNo IN (N'201', N'202', N'ICU-A', N'ICU-B')
   OR RoomNo BETWEEN N'301' AND N'307';
GO

-- ---- Seed/Seed_Services.sql ----
GO
-- Service catalog (re-runnable: a service is inserted only when its code is missing)
SET NOCOUNT ON;

IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = N'CONS-GEN' AND IsActive = 1)
    INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
    VALUES (N'CONS-GEN', N'General consultation', N'Consultation', NULL, 500);
IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = N'CONS-SPEC' AND IsActive = 1)
    INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
    VALUES (N'CONS-SPEC', N'Specialist consultation', N'Consultation', NULL, 1200);
IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = N'LAB-CBC' AND IsActive = 1)
    INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
    VALUES (N'LAB-CBC', N'Complete blood count', N'Laboratory', NULL, 350);
IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = N'LAB-URI' AND IsActive = 1)
    INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
    VALUES (N'LAB-URI', N'Urinalysis', N'Laboratory', NULL, 150);
IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = N'LAB-GLU' AND IsActive = 1)
    INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
    VALUES (N'LAB-GLU', N'Blood glucose', N'Laboratory', NULL, 120);
IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = N'IMG-XRAY' AND IsActive = 1)
    INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
    VALUES (N'IMG-XRAY', N'Chest X-ray', N'Imaging', NULL, 600);
IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = N'IMG-US' AND IsActive = 1)
    INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
    VALUES (N'IMG-US', N'Ultrasound', N'Imaging', NULL, 1200);
IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = N'IMG-CT' AND IsActive = 1)
    INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
    VALUES (N'IMG-CT', N'CT scan', N'Imaging', NULL, 5500);
IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = N'PRC-SUT' AND IsActive = 1)
    INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
    VALUES (N'PRC-SUT', N'Wound suturing', N'Procedure', NULL, 1500);
IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = N'PRC-APP' AND IsActive = 1)
    INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
    VALUES (N'PRC-APP', N'Appendectomy', N'Procedure', NULL, 35000);
IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = N'MED-AMOX' AND IsActive = 1)
    INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
    VALUES (N'MED-AMOX', N'Amoxicillin 500 mg capsule', N'Medication', N'ANTIB', 15);
IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = N'MED-PARA' AND IsActive = 1)
    INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
    VALUES (N'MED-PARA', N'Paracetamol 500 mg tablet', N'Medication', N'ANALG', 5);
IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = N'MED-IVF' AND IsActive = 1)
    INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
    VALUES (N'MED-IVF', N'IV fluid 1 L', N'Medication', N'IVFLU', 120);
IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = N'SUP-GLOVE' AND IsActive = 1)
    INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
    VALUES (N'SUP-GLOVE', N'Examination gloves (pair)', N'Supply', NULL, 20);
IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = N'SUP-DRSG' AND IsActive = 1)
    INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
    VALUES (N'SUP-DRSG', N'Wound dressing set', N'Supply', NULL, 250);
IF NOT EXISTS (SELECT 1 FROM dbo.tblServices WHERE Code = N'OTH-ERF' AND IsActive = 1)
    INSERT INTO dbo.tblServices (Code, Name, Category, DrugCategoryCode, UnitPrice)
    VALUES (N'OTH-ERF', N'Emergency room fee', N'Other', NULL, 1000);
GO

-- ---- Seed/Seed_Demo.sql ----
GO
-- Re-runnable realistic demo data: patient, room, admission, clinical, billing, and payment examples.
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;

-- Replace the earlier placeholder identities in place; do not alter unrelated patients.
DECLARE @LegacyPatients TABLE
(
    SeedNo INT NOT NULL PRIMARY KEY,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    Gender NVARCHAR(20) NOT NULL,
    Street NVARCHAR(100) NOT NULL,
    City NVARCHAR(60) NOT NULL
);

INSERT INTO @LegacyPatients (SeedNo, FirstName, LastName, Gender, Street, City)
SELECT ROW_NUMBER() OVER (ORDER BY f.FirstName, l.LastName), f.FirstName, l.LastName, f.Gender, l.Street, l.City
FROM (VALUES
    (N'Ana', N'Female'), (N'Carlo', N'Male'), (N'Lea', N'Female'), (N'Miguel', N'Male'), (N'Maria', N'Female'),
    (N'Jose', N'Male'), (N'Sofia', N'Female'), (N'Gabriel', N'Male'), (N'Angela', N'Female'), (N'Rafael', N'Male')
) f(FirstName, Gender)
CROSS JOIN (VALUES
    (N'Reyes', N'Rizal Street', N'Quezon City'), (N'Santos', N'Mabini Avenue', N'Manila'),
    (N'Cruz', N'Bonifacio Street', N'Pasig'), (N'Mendoza', N'Katipunan Avenue', N'Quezon City'),
    (N'Garcia', N'Legazpi Street', N'Makati')
) l(LastName, Street, City);

UPDATE p
SET p.FirstName = s.FirstName,
    p.LastName = s.LastName,
    p.DateOfBirth = DATEADD(DAY, (s.SeedNo * 37) % 365, DATEFROMPARTS(1970 + (s.SeedNo % 30), 1, 1)),
    p.Gender = s.Gender,
    p.ContactNumber = N'09' + RIGHT(N'000000000' + CONVERT(NVARCHAR(9), 170000000 + s.SeedNo), 9),
    p.Address = CONVERT(NVARCHAR(5), 10 + s.SeedNo) + N' ' + s.Street + N', ' + s.City,
    p.Email = LOWER(s.FirstName + N'.' + s.LastName + RIGHT(N'000' + CONVERT(NVARCHAR(3), s.SeedNo), 3) + N'@example.test'),
    p.UpdatedAt = SYSUTCDATETIME()
FROM dbo.tblPatients p
JOIN @LegacyPatients s
  ON p.Email = N'patient' + RIGHT(N'000' + CONVERT(NVARCHAR(3), s.SeedNo), 3) + N'@example.test'
  OR p.Email = LOWER(s.FirstName + N'.' + s.LastName + RIGHT(N'000' + CONVERT(NVARCHAR(3), s.SeedNo), 3) + N'@example.test');

INSERT INTO dbo.tblPatients (FirstName, LastName, DateOfBirth, Gender, ContactNumber, Address, Email)
SELECT s.FirstName, s.LastName, s.DateOfBirth, s.Gender, s.ContactNumber, s.Address, s.Email
FROM (VALUES
    (N'Maria', N'Santos', CONVERT(date, '19850312'), N'Female', N'0917-100-0001', N'12 Rizal St, Quezon City', N'maria.santos@demo.hms'),
    (N'Juan', N'Dela Cruz', CONVERT(date, '19721102'), N'Male', N'0917-100-0002', N'45 Mabini Ave, Manila', N'juan.delacruz@demo.hms'),
    (N'Ana', N'Reyes', CONVERT(date, '19900725'), N'Female', N'0917-100-0003', N'8 Bonifacio St, Pasig', N'ana.reyes@demo.hms'),
    (N'Pedro', N'Garcia', CONVERT(date, '19640130'), N'Male', N'0917-100-0004', N'23 Luna St, Makati', N'pedro.garcia@demo.hms'),
    (N'Liza', N'Mendoza', CONVERT(date, '20010909'), N'Female', N'0917-100-0005', N'77 Aguinaldo Hwy, Cavite', N'liza.mendoza@demo.hms'),
    (N'Carlo', N'Ramos', CONVERT(date, '19780518'), N'Male', N'0917-100-0006', N'5 Katipunan Ave, Quezon City', N'carlo.ramos@demo.hms'),
    (N'Grace', N'Villanueva', CONVERT(date, '19551221'), N'Female', N'0917-100-0007', N'91 Taft Ave, Manila', N'grace.villanueva@demo.hms'),
    (N'Mark', N'Torres', CONVERT(date, '19950404'), N'Male', N'0917-100-0008', N'14 Ortigas Ave, Pasig', N'mark.torres@demo.hms'),
    (N'Joy', N'Aquino', CONVERT(date, '20150816'), N'Female', N'0917-100-0009', N'3 Commonwealth Ave, QC', N'joy.aquino@demo.hms'),
    (N'Ramon', N'Bautista', CONVERT(date, '19490227'), N'Male', N'0917-100-0010', N'60 Espana Blvd, Manila', N'ramon.bautista@demo.hms'),
    (N'Noel', N'Villareal', CONVERT(date, '19830209'), N'Male', N'0917-100-0016', N'18 P. Tuazon St, Quezon City', N'noel.villareal@demo.hms'),
    (N'Rosa', N'Dizon', CONVERT(date, '19761127'), N'Female', N'0917-100-0017', N'6 Pedro Gil St, Manila', N'rosa.dizon@demo.hms'),
    (N'Paolo', N'Gonzales', CONVERT(date, '19990413'), N'Male', N'0917-100-0018', N'55 J.P. Rizal, Makati', N'paolo.gonzales@demo.hms'),
    (N'Teresa', N'Chua', CONVERT(date, '19580530'), N'Female', N'0917-100-0019', N'27 Wilson St, San Juan', N'teresa.chua@demo.hms'),
    (N'Francis', N'Lim', CONVERT(date, '20031102'), N'Male', N'0917-100-0020', N'14 Congressional Ave, Quezon City', N'francis.lim@demo.hms'),
    (N'Elena', N'Navarro', CONVERT(date, '19880614'), N'Female', N'0917-100-0021', N'16 Aurora Blvd, Quezon City', N'elena.navarro@demo.hms'),
    (N'Luis', N'Fernandez', CONVERT(date, '19750923'), N'Male', N'0917-100-0022', N'22 Taft Avenue, Manila', N'luis.fernandez@demo.hms'),
    (N'Bea', N'Castillo', CONVERT(date, '20080219'), N'Female', N'0917-100-0023', N'9 Shaw Boulevard, Mandaluyong', N'bea.castillo@demo.hms'),
    (N'Andres', N'Ramos', CONVERT(date, '19681205'), N'Male', N'0917-100-0024', N'31 EDSA, Makati', N'andres.ramos@demo.hms'),
    (N'Camille', N'Flores', CONVERT(date, '19930811'), N'Female', N'0917-100-0025', N'4 Ortigas Avenue, Pasig', N'camille.flores@demo.hms')
) s(FirstName, LastName, DateOfBirth, Gender, ContactNumber, Address, Email)
WHERE NOT EXISTS (SELECT 1 FROM dbo.tblPatients p WHERE p.Email = s.Email);

BEGIN
    DECLARE @Maria INT = (SELECT PatientID FROM dbo.tblPatients WHERE Email = N'maria.santos@demo.hms');
    DECLARE @Juan  INT = (SELECT PatientID FROM dbo.tblPatients WHERE Email = N'juan.delacruz@demo.hms');
    DECLARE @Ana   INT = (SELECT PatientID FROM dbo.tblPatients WHERE Email = N'ana.reyes@demo.hms');
    DECLARE @Pedro INT = (SELECT PatientID FROM dbo.tblPatients WHERE Email = N'pedro.garcia@demo.hms');
    DECLARE @when  DATETIME2(0);
    DECLARE @adm   INT, @bill INT, @svc INT;
    DECLARE @ids TABLE (Id INT);

    -- 1) Maria: admitted only (room 101)
    IF NOT EXISTS (SELECT 1 FROM dbo.tblAdmissions WHERE PatientID = @Maria AND CreatedBy = N'demo seed')
    BEGIN
    SET @when = DATEADD(HOUR, -20, SYSUTCDATETIME());
    DELETE FROM @ids; INSERT INTO @ids EXEC dbo.usp_tblAdmissions_Admit
        @PatientID = @Maria, @RoomNo = N'101', @DepartmentCode = N'MED', @DiagnosisCode = N'J18',
        @AttendingPhysician = N'Dr. Cruz', @Reason = N'Fever and cough for 4 days', @AdmitDate = @when, @CreatedBy = N'demo seed';
    END

    -- 2) Juan: admitted, charges added, bill generated but unpaid (room 102)
    IF NOT EXISTS (SELECT 1 FROM dbo.tblAdmissions WHERE PatientID = @Juan AND CreatedBy = N'demo seed')
    BEGIN
    SET @when = DATEADD(DAY, -2, SYSUTCDATETIME());
    DELETE FROM @ids; INSERT INTO @ids EXEC dbo.usp_tblAdmissions_Admit
        @PatientID = @Juan, @RoomNo = N'102', @DepartmentCode = N'MED', @DiagnosisCode = N'I10',
        @AttendingPhysician = N'Dr. Lim', @Reason = N'High blood pressure, monitoring', @AdmitDate = @when, @CreatedBy = N'demo seed';
    SELECT @adm = MAX(Id) FROM @ids;
    SELECT @svc = ServiceID FROM dbo.tblServices WHERE Code = N'CONS-SPEC' AND IsActive = 1;
    EXEC dbo.usp_tblAdmissionCharges_Add @AdmissionID = @adm, @ServiceID = @svc, @Quantity = 1, @ChargedBy = N'demo seed';
    SELECT @svc = ServiceID FROM dbo.tblServices WHERE Code = N'LAB-CBC' AND IsActive = 1;
    EXEC dbo.usp_tblAdmissionCharges_Add @AdmissionID = @adm, @ServiceID = @svc, @Quantity = 1, @ChargedBy = N'demo seed';
    SELECT @svc = ServiceID FROM dbo.tblServices WHERE Code = N'MED-PARA' AND IsActive = 1;
    EXEC dbo.usp_tblAdmissionCharges_Add @AdmissionID = @adm, @ServiceID = @svc, @Quantity = 12, @ChargedBy = N'demo seed';
    DELETE FROM @ids; INSERT INTO @ids EXEC dbo.usp_tblBills_Generate @AdmissionID = @adm, @GeneratedBy = N'demo seed';
    END

    -- 3) Ana: full cycle, admitted, charged, billed, paid in two payments and discharged (room 201)
    IF NOT EXISTS (SELECT 1 FROM dbo.tblAdmissions WHERE PatientID = @Ana AND CreatedBy = N'demo seed')
    BEGIN
    SET @when = DATEADD(DAY, -3, SYSUTCDATETIME());
    DELETE FROM @ids; INSERT INTO @ids EXEC dbo.usp_tblAdmissions_Admit
        @PatientID = @Ana, @RoomNo = N'201', @DepartmentCode = N'SURG', @DiagnosisCode = N'K35',
        @AttendingPhysician = N'Dr. Tan', @Reason = N'Acute abdominal pain', @AdmitDate = @when, @CreatedBy = N'demo seed';
    SELECT @adm = MAX(Id) FROM @ids;
    SELECT @svc = ServiceID FROM dbo.tblServices WHERE Code = N'PRC-APP' AND IsActive = 1;
    EXEC dbo.usp_tblAdmissionCharges_Add @AdmissionID = @adm, @ServiceID = @svc, @Quantity = 1, @ChargedBy = N'demo seed';
    SELECT @svc = ServiceID FROM dbo.tblServices WHERE Code = N'IMG-US' AND IsActive = 1;
    EXEC dbo.usp_tblAdmissionCharges_Add @AdmissionID = @adm, @ServiceID = @svc, @Quantity = 1, @ChargedBy = N'demo seed';
    DELETE FROM @ids; INSERT INTO @ids EXEC dbo.usp_tblBills_Generate @AdmissionID = @adm, @GeneratedBy = N'demo seed';
    SELECT @bill = MAX(Id) FROM @ids;
    EXEC dbo.usp_tblPayments_Post @BillID = @bill, @Amount = 20000, @Method = N'Cash', @ReceivedBy = N'demo seed';
    DECLARE @rest DECIMAL(12,2) = (SELECT Balance FROM dbo.tblBills WHERE BillID = @bill);
    EXEC dbo.usp_tblPayments_Post @BillID = @bill, @Amount = @rest, @Method = N'Card', @ReferenceNo = N'DEMO-CARD-0001', @ReceivedBy = N'demo seed';
    EXEC dbo.usp_tblAdmissions_Discharge @AdmissionID = @adm, @DischargeSummary = N'Recovered well after surgery. Follow-up in two weeks.', @DischargedBy = N'demo seed';
    END
END;

-- Add admission, clinical charge, billing, and payment examples for the remaining demo patients.
DECLARE @AdditionalCases TABLE
(
    CaseNo INT NOT NULL PRIMARY KEY,
    PatientEmail NVARCHAR(200) NOT NULL,
    RoomNo NVARCHAR(20) NOT NULL,
    DepartmentCode NVARCHAR(50) NOT NULL,
    DiagnosisCode NVARCHAR(50) NOT NULL,
    Physician NVARCHAR(200) NOT NULL,
    Reason NVARCHAR(500) NOT NULL,
    ServiceCode1 NVARCHAR(50) NOT NULL,
    ServiceCode2 NVARCHAR(50) NOT NULL
);

INSERT INTO @AdditionalCases
VALUES
    (1, N'pedro.garcia@demo.hms', N'301', N'MED', N'E11', N'Dr. Elena Garcia', N'Blood glucose monitoring', N'LAB-GLU', N'MED-AMOX'),
    (2, N'liza.mendoza@demo.hms', N'302', N'EMR', N'S72', N'Dr. Rafael Bautista', N'Fall injury assessment', N'IMG-XRAY', N'SUP-DRSG'),
    (3, N'carlo.ramos@demo.hms', N'303', N'MED', N'I10', N'Dr. Sofia Reyes', N'Blood pressure evaluation', N'LAB-CBC', N'CONS-SPEC'),
    (4, N'grace.villanueva@demo.hms', N'304', N'MED', N'J18', N'Dr. Daniel Santos', N'Respiratory observation', N'IMG-XRAY', N'MED-IVF'),
    (5, N'mark.torres@demo.hms', N'305', N'EMR', N'S72', N'Dr. Maya Cruz', N'Minor injury assessment', N'PRC-SUT', N'SUP-GLOVE'),
    (6, N'joy.aquino@demo.hms', N'306', N'PED', N'J18', N'Dr. Isabel Flores', N'Pediatric respiratory observation', N'LAB-CBC', N'MED-AMOX'),
    (7, N'ramon.bautista@demo.hms', N'307', N'MED', N'E11', N'Dr. Marco Ramos', N'Routine glucose monitoring', N'LAB-GLU', N'CONS-SPEC'),
    (8, N'elena.navarro@demo.hms', N'201', N'OBG', N'O80', N'Dr. Patricia Lim', N'Post-delivery monitoring', N'LAB-CBC', N'CONS-SPEC'),
    (9, N'luis.fernandez@demo.hms', N'201', N'CAR', N'I10', N'Dr. Roberto Tan', N'Cardiac observation', N'LAB-CBC', N'IMG-XRAY'),
    (10, N'bea.castillo@demo.hms', N'104', N'PED', N'J45', N'Dr. Isabel Flores', N'Asthma observation', N'LAB-CBC', N'MED-AMOX'),
    (11, N'andres.ramos@demo.hms', N'105', N'ORT', N'M54', N'Dr. Marco Ramos', N'Back pain assessment', N'IMG-XRAY', N'CONS-SPEC'),
    (12, N'camille.flores@demo.hms', N'106', N'MED', N'N39', N'Dr. Elena Garcia', N'Urinary infection treatment', N'LAB-URI', N'MED-AMOX');

DECLARE @MorePatientID INT;
DECLARE @MoreRoomNo NVARCHAR(20);
DECLARE @MoreDepartmentCode NVARCHAR(50);
DECLARE @MoreDiagnosisCode NVARCHAR(50);
DECLARE @MorePhysician NVARCHAR(200);
DECLARE @MoreReason NVARCHAR(500);
DECLARE @MoreAdmitDate DATETIME2(0);
DECLARE @MoreCaseNo INT;
DECLARE @MoreAdmissionID INT;
DECLARE @MoreServiceID INT;
DECLARE @MoreServiceCode NVARCHAR(50);
DECLARE @MoreQuantity INT;
DECLARE @MoreIDs TABLE (ID INT);

DECLARE more_admission_cursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT c.CaseNo, p.PatientID, c.RoomNo, c.DepartmentCode, c.DiagnosisCode, c.Physician, c.Reason
    FROM @AdditionalCases c
    JOIN dbo.tblPatients p ON p.Email = c.PatientEmail AND p.IsActive = 1
    ORDER BY c.CaseNo;

OPEN more_admission_cursor;
FETCH NEXT FROM more_admission_cursor INTO @MoreCaseNo, @MorePatientID, @MoreRoomNo, @MoreDepartmentCode, @MoreDiagnosisCode, @MorePhysician, @MoreReason;
WHILE @@FETCH_STATUS = 0
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.tblAdmissions WHERE PatientID = @MorePatientID AND CreatedBy = N'demo seed')
       AND EXISTS (SELECT 1 FROM dbo.tblRooms r WHERE r.RoomNo = @MoreRoomNo AND r.IsActive = 1
                   AND r.Status NOT IN (N'Maintenance', N'Reserved')
                   AND (SELECT COUNT(*) FROM dbo.tblRoomAssignments a
                        WHERE a.RoomNo = r.RoomNo AND a.DischargeDate IS NULL) < r.Capacity)
    BEGIN
        DELETE FROM @MoreIDs;
        SET @MoreAdmitDate = DATEADD(DAY, -(@MoreCaseNo + 1), SYSUTCDATETIME());
        INSERT INTO @MoreIDs (ID)
        EXEC dbo.usp_tblAdmissions_Admit
            @PatientID = @MorePatientID,
            @RoomNo = @MoreRoomNo,
            @DepartmentCode = @MoreDepartmentCode,
            @DiagnosisCode = @MoreDiagnosisCode,
            @AttendingPhysician = @MorePhysician,
            @Reason = @MoreReason,
            @AdmitDate = @MoreAdmitDate,
            @CreatedBy = N'demo seed';
    END;

    FETCH NEXT FROM more_admission_cursor INTO @MoreCaseNo, @MorePatientID, @MoreRoomNo, @MoreDepartmentCode, @MoreDiagnosisCode, @MorePhysician, @MoreReason;
END;
CLOSE more_admission_cursor;
DEALLOCATE more_admission_cursor;

DECLARE more_charge_cursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT a.AdmissionID, svc.ServiceID, v.Quantity
    FROM @AdditionalCases c
    JOIN dbo.tblPatients p ON p.Email = c.PatientEmail
    JOIN dbo.tblAdmissions a ON a.PatientID = p.PatientID AND a.CreatedBy = N'demo seed' AND a.Status = N'Admitted'
    CROSS APPLY (VALUES (c.ServiceCode1, 1), (c.ServiceCode2, CASE WHEN c.CaseNo = 7 THEN 2 ELSE 1 END)) v(ServiceCode, Quantity)
    JOIN dbo.tblServices svc ON svc.Code = v.ServiceCode AND svc.IsActive = 1
    WHERE NOT EXISTS (SELECT 1 FROM dbo.tblBills b WHERE b.AdmissionID = a.AdmissionID AND b.Status <> N'Voided')
      AND NOT EXISTS
      (
          SELECT 1 FROM dbo.tblAdmissionCharges ch
          WHERE ch.AdmissionID = a.AdmissionID AND ch.ServiceID = svc.ServiceID
            AND ch.ChargedBy = N'demo seed' AND ch.IsVoided = 0
      )
    ORDER BY c.CaseNo, svc.ServiceID;

OPEN more_charge_cursor;
FETCH NEXT FROM more_charge_cursor INTO @MoreAdmissionID, @MoreServiceID, @MoreQuantity;
WHILE @@FETCH_STATUS = 0
BEGIN
    DELETE FROM @MoreIDs;
    INSERT INTO @MoreIDs (ID)
    EXEC dbo.usp_tblAdmissionCharges_Add
        @AdmissionID = @MoreAdmissionID,
        @ServiceID = @MoreServiceID,
        @Quantity = @MoreQuantity,
        @ChargedBy = N'demo seed';

    FETCH NEXT FROM more_charge_cursor INTO @MoreAdmissionID, @MoreServiceID, @MoreQuantity;
END;
CLOSE more_charge_cursor;
DEALLOCATE more_charge_cursor;

DECLARE more_bill_cursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT a.AdmissionID
    FROM @AdditionalCases c
    JOIN dbo.tblPatients p ON p.Email = c.PatientEmail
    JOIN dbo.tblAdmissions a ON a.PatientID = p.PatientID AND a.CreatedBy = N'demo seed' AND a.Status = N'Admitted'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.tblBills b WHERE b.AdmissionID = a.AdmissionID AND b.Status <> N'Voided');

OPEN more_bill_cursor;
FETCH NEXT FROM more_bill_cursor INTO @MoreAdmissionID;
WHILE @@FETCH_STATUS = 0
BEGIN
    DELETE FROM @MoreIDs;
    INSERT INTO @MoreIDs (ID)
    EXEC dbo.usp_tblBills_Generate @AdmissionID = @MoreAdmissionID, @GeneratedBy = N'demo seed';

    FETCH NEXT FROM more_bill_cursor INTO @MoreAdmissionID;
END;
CLOSE more_bill_cursor;
DEALLOCATE more_bill_cursor;

DECLARE @MoreBillID INT;
DECLARE @MoreBalance DECIMAL(12,2);
DECLARE @MorePaymentAmount DECIMAL(12,2);

DECLARE more_payment_cursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT c.CaseNo, b.BillID, b.Balance
    FROM @AdditionalCases c
    JOIN dbo.tblPatients p ON p.Email = c.PatientEmail
    JOIN dbo.tblAdmissions a ON a.PatientID = p.PatientID AND a.CreatedBy = N'demo seed'
    JOIN dbo.tblBills b ON b.AdmissionID = a.AdmissionID AND b.Status <> N'Voided'
    WHERE c.CaseNo IN (1, 3, 5)
      AND b.Balance > 0
      AND NOT EXISTS (SELECT 1 FROM dbo.tblPayments pay WHERE pay.BillID = b.BillID AND pay.ReceivedBy = N'demo seed')
    ORDER BY c.CaseNo;

OPEN more_payment_cursor;
FETCH NEXT FROM more_payment_cursor INTO @MoreCaseNo, @MoreBillID, @MoreBalance;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @MorePaymentAmount = CASE WHEN @MoreCaseNo = 3 THEN @MoreBalance ELSE ROUND(@MoreBalance / 2.0, 2) END;
    EXEC dbo.usp_tblPayments_Post
        @BillID = @MoreBillID,
        @Amount = @MorePaymentAmount,
        @Method = N'Cash',
        @ReceivedBy = N'demo seed';

    FETCH NEXT FROM more_payment_cursor INTO @MoreCaseNo, @MoreBillID, @MoreBalance;
END;
CLOSE more_payment_cursor;
DEALLOCATE more_payment_cursor;
GO

SET NOEXEC OFF;
GO
PRINT N'HospitalDB is ready.';
GO
