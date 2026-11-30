/* =====================================================================================================
   Migration_001_SchemaSupport.sql   -   Hospital Management System database

   Brings an EXISTING HospitalDB up to the schema the new features need. It is safe to run more than once
   and it never drops a table or a column and never deletes rows, so no data is lost.

   HOW TO RUN: open this file in SQL Server Management Studio, select the HospitalDB database
   (or put  USE HospitalDB;  on the next line) and press Execute. No SQLCMD mode is needed.
   For a brand-new database, publish the DB project instead: it already contains everything below.

   WHAT IT DOES
     1. Users           Role (Admin / Staff / Doctor / Nurse) exists and defaults to Staff.
     2. Beds            dbo.tblBeds (new beds default to Available); dbo.tblAdmissions.BedID.
     3. Patients        MiddleName, CivilStatus, BloodType, Allergies, and TempID (TMP-000123) for unknown patients,
                        next to the existing IsUnknownPatient flag.
     4. Companions      dbo.tblCompanions (relation Family / Friend / Other + specify).
     5. Admissions      AppointedNurseID (same value as NurseUserID), Symptoms, records kept after discharge.
     6. Charges         dbo.tblAdmissionCharges.NurseID (the nurse who gave the service).
     7. New tables      dbo.tblDiagnoses, dbo.tblDischargeRecords, dbo.tblSettings.
                        (Doctors.Specialty, tblAdmissionDoctors, tblMedications, tblRoomTransfers, tblDischargeAgreements
                         and tblMedicalCertificates are already part of the project.)
     8. Procedures      the stored procedures that use the new tables and columns (CREATE OR ALTER).
     9. Seed data       beds for every room, the HospitalName setting, the user accounts, and the new tables filled
                        from the admissions that already exist.
   ===================================================================================================== */
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
GO

/* ---------- 1. Users: Role that defaults to Staff ---------- */
IF COL_LENGTH(N'dbo.tblUsers', N'Role') IS NULL
    ALTER TABLE dbo.tblUsers ADD Role NVARCHAR(30) NOT NULL CONSTRAINT DF_tblUsers_Role DEFAULT (N'Staff');
GO
IF COL_LENGTH(N'dbo.tblUsers', N'Specialty') IS NULL
    ALTER TABLE dbo.tblUsers ADD Specialty NVARCHAR(100) NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints
               WHERE parent_object_id = OBJECT_ID(N'dbo.tblUsers')
                 AND parent_column_id = COLUMNPROPERTY(OBJECT_ID(N'dbo.tblUsers'), N'Role', 'ColumnId'))
    ALTER TABLE dbo.tblUsers ADD CONSTRAINT DF_tblUsers_Role DEFAULT (N'Staff') FOR Role;
GO
-- An older check constraint that only allowed Admin / Staff is replaced; unknown role values become Staff.
IF EXISTS (SELECT 1 FROM sys.check_constraints
           WHERE name = N'CK_tblUsers_Role' AND parent_object_id = OBJECT_ID(N'dbo.tblUsers')
             AND definition NOT LIKE N'%Nurse%')
    ALTER TABLE dbo.tblUsers DROP CONSTRAINT CK_tblUsers_Role;
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
               WHERE name = N'CK_tblUsers_Role' AND parent_object_id = OBJECT_ID(N'dbo.tblUsers'))
BEGIN
    UPDATE dbo.tblUsers SET Role = N'Staff' WHERE Role NOT IN (N'Admin', N'Staff', N'Doctor', N'Nurse') OR Role IS NULL;
    ALTER TABLE dbo.tblUsers WITH CHECK ADD CONSTRAINT CK_tblUsers_Role CHECK (Role IN (N'Admin', N'Staff', N'Doctor', N'Nurse'));
END
GO

/* ---------- 2. Beds ---------- */
IF OBJECT_ID(N'dbo.tblBeds', N'U') IS NULL
    EXEC (N'-- One row per bed of a room. New beds are Available; the admission, transfer and discharge procedures keep Status in step.
CREATE TABLE dbo.tblBeds
(
    BedID     INT IDENTITY(1,1) NOT NULL,
    RoomNo    NVARCHAR(20)      NOT NULL,
    BedNo     NVARCHAR(20)      NOT NULL,          -- Bed-1, Bed-2, ... (the names the admission screen uses)
    Status    NVARCHAR(20)      NOT NULL CONSTRAINT DF_tblBeds_Status DEFAULT (N''Available''),
    IsActive  BIT               NOT NULL CONSTRAINT DF_tblBeds_IsActive DEFAULT (1),
    CreatedAt DATETIME2(0)      NOT NULL CONSTRAINT DF_tblBeds_CreatedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2(0)      NULL,
    CONSTRAINT PK_tblBeds PRIMARY KEY CLUSTERED (BedID),
    CONSTRAINT FK_tblBeds_Room FOREIGN KEY (RoomNo) REFERENCES dbo.tblRooms (RoomNo),
    CONSTRAINT UQ_tblBeds_Room_Bed UNIQUE (RoomNo, BedNo),
    CONSTRAINT CK_tblBeds_Status CHECK (Status IN (N''Available'', N''Occupied'', N''Maintenance''))
);');
GO

IF COL_LENGTH(N'dbo.tblAdmissions', N'BedID') IS NULL
    ALTER TABLE dbo.tblAdmissions ADD BedID INT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_tblAdmissions_Bed' AND parent_object_id = OBJECT_ID(N'dbo.tblAdmissions'))
    ALTER TABLE dbo.tblAdmissions ADD CONSTRAINT FK_tblAdmissions_Bed FOREIGN KEY (BedID) REFERENCES dbo.tblBeds (BedID);
GO

/* ---------- 3. Patients: complete information, IsUnknownPatient flag, temporary ID ---------- */
IF COL_LENGTH(N'dbo.tblPatients', N'IsUnknownPatient') IS NULL
    ALTER TABLE dbo.tblPatients ADD IsUnknownPatient BIT NOT NULL CONSTRAINT DF_tblPatients_IsUnknown DEFAULT (0);
GO
IF COL_LENGTH(N'dbo.tblPatients', N'MiddleName') IS NULL  ALTER TABLE dbo.tblPatients ADD MiddleName  NVARCHAR(100) NULL;
GO
IF COL_LENGTH(N'dbo.tblPatients', N'CivilStatus') IS NULL ALTER TABLE dbo.tblPatients ADD CivilStatus NVARCHAR(30)  NULL;
GO
IF COL_LENGTH(N'dbo.tblPatients', N'BloodType') IS NULL   ALTER TABLE dbo.tblPatients ADD BloodType   NVARCHAR(5)   NULL;
GO
IF COL_LENGTH(N'dbo.tblPatients', N'Allergies') IS NULL   ALTER TABLE dbo.tblPatients ADD Allergies   NVARCHAR(400) NULL;
GO
IF COL_LENGTH(N'dbo.tblPatients', N'TempID') IS NULL
    ALTER TABLE dbo.tblPatients ADD TempID AS (CASE WHEN IsUnknownPatient = 1 THEN N'TMP-' + RIGHT(N'000000' + CAST(PatientID AS NVARCHAR(10)), 6) END) PERSISTED;
GO

/* ---------- 4. Companions ---------- */
IF OBJECT_ID(N'dbo.tblCompanions', N'U') IS NULL
    EXEC (N'-- The person who came with the patient (or brought an unknown patient). One or more per admission.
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
    CONSTRAINT CK_tblCompanions_Relation CHECK (Relation IN (N''Family'', N''Friend'', N''Other'')),
    CONSTRAINT CK_tblCompanions_Other CHECK (Relation <> N''Other'' OR LEN(LTRIM(RTRIM(ISNULL(RelationOther, N'''')))) > 0)
);');
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_tblCompanions_Admission' AND object_id = OBJECT_ID(N'dbo.tblCompanions'))
    CREATE NONCLUSTERED INDEX IX_tblCompanions_Admission ON dbo.tblCompanions (AdmissionID);
GO

/* ---------- 5. Admissions: AppointedNurseID (alias of NurseUserID); Symptoms; nothing is ever deleted ---------- */
IF COL_LENGTH(N'dbo.tblAdmissions', N'NurseUserID') IS NULL
    ALTER TABLE dbo.tblAdmissions ADD NurseUserID INT NULL;
GO
IF COL_LENGTH(N'dbo.tblAdmissions', N'Symptoms') IS NULL
    ALTER TABLE dbo.tblAdmissions ADD Symptoms NVARCHAR(1000) NULL;
GO
IF COL_LENGTH(N'dbo.tblAdmissions', N'AppointedNurseID') IS NULL
    ALTER TABLE dbo.tblAdmissions ADD AppointedNurseID AS (NurseUserID);
GO

/* ---------- 6. Charges / services: the nurse who gave the service ---------- */
IF COL_LENGTH(N'dbo.tblAdmissionCharges', N'NurseID') IS NULL
    ALTER TABLE dbo.tblAdmissionCharges ADD NurseID INT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = N'FK_tblAdmissionCharges_Nurse' AND parent_object_id = OBJECT_ID(N'dbo.tblAdmissionCharges'))
    ALTER TABLE dbo.tblAdmissionCharges ADD CONSTRAINT FK_tblAdmissionCharges_Nurse FOREIGN KEY (NurseID) REFERENCES dbo.tblUsers (UserID);
GO

/* ---------- 7. Diagnoses, discharge records, settings ---------- */
IF OBJECT_ID(N'dbo.tblDiagnoses', N'U') IS NULL
    EXEC (N'-- Diagnoses given during an admission (tblDiagnosisCodes is only the lookup list of codes).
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
);');
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_tblDiagnoses_Admission' AND object_id = OBJECT_ID(N'dbo.tblDiagnoses'))
    CREATE NONCLUSTERED INDEX IX_tblDiagnoses_Admission ON dbo.tblDiagnoses (AdmissionID);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_tblDiagnoses_Patient' AND object_id = OBJECT_ID(N'dbo.tblDiagnoses'))
    CREATE NONCLUSTERED INDEX IX_tblDiagnoses_Patient ON dbo.tblDiagnoses (PatientID);
GO
IF OBJECT_ID(N'dbo.tblDischargeRecords', N'U') IS NULL
    EXEC (N'-- One permanent record per discharged admission. Written by usp_tblAdmissions_Discharge and never deleted.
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
);');
GO
IF OBJECT_ID(N'dbo.tblSettings', N'U') IS NULL
    EXEC (N'-- Application-wide settings as key/value pairs. HospitalName is the name printed on receipts, statements and certificates.
CREATE TABLE dbo.tblSettings
(
    SettingKey   NVARCHAR(100) NOT NULL,
    SettingValue NVARCHAR(500) NOT NULL,
    UpdatedAt    DATETIME2(0)  NOT NULL CONSTRAINT DF_tblSettings_UpdatedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedBy    NVARCHAR(200) NULL,
    CONSTRAINT PK_tblSettings PRIMARY KEY CLUSTERED (SettingKey)
);');
GO
/* ---------- 8. Stored procedures (CREATE OR ALTER, so they are replaced in place) ---------- */
-- usp_tblBeds
-- Beds of a room. Every room has one bed per unit of capacity (Bed-1, Bed-2, ...), Available until a patient is admitted.

-- Creates the missing beds of a room (safe to call any number of times). Beds above a lowered capacity are retired
-- when empty; occupied ones are left alone so no patient loses a bed.
CREATE OR ALTER PROCEDURE dbo.usp_tblBeds_EnsureForRoom
    @RoomNo NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Capacity INT = (SELECT Capacity FROM dbo.tblRooms WHERE RoomNo = @RoomNo);
    IF @Capacity IS NULL RETURN;

    INSERT INTO dbo.tblBeds (RoomNo, BedNo)
    SELECT @RoomNo, N'Bed-' + CAST(n.n AS NVARCHAR(10))
    FROM  (SELECT TOP (@Capacity) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n FROM sys.all_objects) n
    WHERE NOT EXISTS (SELECT 1 FROM dbo.tblBeds b WHERE b.RoomNo = @RoomNo AND b.BedNo = N'Bed-' + CAST(n.n AS NVARCHAR(10)));

    -- beds inside the capacity are in use again; beds outside it are retired when empty
    UPDATE dbo.tblBeds SET IsActive = 1, UpdatedAt = SYSUTCDATETIME()
    WHERE RoomNo = @RoomNo AND IsActive = 0
      AND BedNo IN (SELECT N'Bed-' + CAST(n.n AS NVARCHAR(10))
                    FROM (SELECT TOP (@Capacity) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n FROM sys.all_objects) n);

    UPDATE b SET IsActive = 0, UpdatedAt = SYSUTCDATETIME()
    FROM dbo.tblBeds b
    WHERE b.RoomNo = @RoomNo AND b.IsActive = 1 AND b.Status <> N'Occupied'
      AND b.BedNo NOT IN (SELECT N'Bed-' + CAST(n.n AS NVARCHAR(10))
                          FROM (SELECT TOP (@Capacity) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n FROM sys.all_objects) n);
END
GO

-- Every active bed of a room with the patient in it (if any).
CREATE OR ALTER PROCEDURE dbo.usp_tblBeds_GetByRoom
    @RoomNo NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT b.BedID, b.RoomNo, b.BedNo, b.Status,
           a.AdmissionID, a.AdmissionNo, p.PatientID,
           p.LastName + N', ' + p.FirstName AS PatientName
    FROM   dbo.tblBeds b
    LEFT JOIN dbo.tblAdmissions a ON a.BedID = b.BedID AND a.Status = N'Admitted'
    LEFT JOIN dbo.tblPatients   p ON p.PatientID = a.PatientID
    WHERE  b.RoomNo = @RoomNo AND b.IsActive = 1
    ORDER BY b.BedID;
END
GO

-- Admin: take a bed out of use (Maintenance) or put it back (Available). An occupied bed cannot be changed.
CREATE OR ALTER PROCEDURE dbo.usp_tblBeds_SetStatus
    @BedID  INT,
    @Status NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    IF @Status NOT IN (N'Available', N'Maintenance')
        THROW 50010, N'A bed can only be set to Available or Maintenance. Occupied is set by admitting a patient.', 1;
    IF EXISTS (SELECT 1 FROM dbo.tblBeds WHERE BedID = @BedID AND Status = N'Occupied')
        THROW 50011, N'The bed is occupied. Transfer or discharge the patient first.', 1;

    UPDATE dbo.tblBeds SET Status = @Status, UpdatedAt = SYSUTCDATETIME() WHERE BedID = @BedID;
    SELECT @@ROWCOUNT AS AffectedRows;
END
GO

-- usp_tblSettings
CREATE OR ALTER PROCEDURE dbo.usp_tblSettings_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SELECT SettingKey, SettingValue, UpdatedAt, UpdatedBy FROM dbo.tblSettings ORDER BY SettingKey;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_tblSettings_Get
    @SettingKey NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT SettingKey, SettingValue, UpdatedAt, UpdatedBy FROM dbo.tblSettings WHERE SettingKey = @SettingKey;
END
GO

-- Creates the setting or changes its value.
CREATE OR ALTER PROCEDURE dbo.usp_tblSettings_Set
    @SettingKey   NVARCHAR(100),
    @SettingValue NVARCHAR(500),
    @UpdatedBy    NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @SettingValue IS NULL OR LTRIM(RTRIM(@SettingValue)) = N''
        THROW 50020, N'The setting value cannot be empty.', 1;

    UPDATE dbo.tblSettings
    SET SettingValue = LTRIM(RTRIM(@SettingValue)), UpdatedAt = SYSUTCDATETIME(), UpdatedBy = @UpdatedBy
    WHERE SettingKey = @SettingKey;

    IF @@ROWCOUNT = 0
        INSERT INTO dbo.tblSettings (SettingKey, SettingValue, UpdatedBy)
        VALUES (@SettingKey, LTRIM(RTRIM(@SettingValue)), @UpdatedBy);

    SELECT SettingKey, SettingValue, UpdatedAt, UpdatedBy FROM dbo.tblSettings WHERE SettingKey = @SettingKey;
END
GO

-- usp_tblAdmissionRecords
-- Read procedures for the per-admission records: companions, diagnoses and the discharge record.

CREATE OR ALTER PROCEDURE dbo.usp_tblCompanions_GetByAdmission
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CompanionID, AdmissionID, PatientID, FullName, Relation, RelationOther, ContactNumber, CreatedAt
    FROM   dbo.tblCompanions
    WHERE  AdmissionID = @AdmissionID
    ORDER BY CompanionID;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_tblDiagnoses_GetByAdmission
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DiagnosisID, AdmissionID, PatientID, DiagnosisCode, Description, IsPrimary,
           DiagnosedByUserID, DiagnosedBy, DiagnosedAt
    FROM   dbo.tblDiagnoses
    WHERE  AdmissionID = @AdmissionID
    ORDER BY IsPrimary DESC, DiagnosisID;
END
GO

-- All diagnoses of a patient across every stay, newest first (kept after discharge).
CREATE OR ALTER PROCEDURE dbo.usp_tblDiagnoses_GetByPatient
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT d.DiagnosisID, d.AdmissionID, a.AdmissionNo, d.PatientID, d.DiagnosisCode, d.Description,
           d.IsPrimary, d.DiagnosedBy, d.DiagnosedAt
    FROM   dbo.tblDiagnoses d
    JOIN   dbo.tblAdmissions a ON a.AdmissionID = d.AdmissionID
    WHERE  d.PatientID = @PatientID
    ORDER BY d.DiagnosedAt DESC, d.DiagnosisID DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_tblDischargeRecords_GetByAdmission
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DischargeRecordID, AdmissionID, PatientID, DischargeDate, DischargeSummary,
           BillID, AgreementID, SettledInFull, DischargedBy, CreatedAt
    FROM   dbo.tblDischargeRecords
    WHERE  AdmissionID = @AdmissionID;
END
GO

-- usp_tblRooms
-- Stored procedures used by RoomService

CREATE OR ALTER PROCEDURE dbo.usp_tblRooms_GetAll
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

CREATE OR ALTER PROCEDURE dbo.usp_tblRooms_GetById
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

CREATE OR ALTER PROCEDURE dbo.usp_tblRooms_Create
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
        DECLARE @Rows INT = @@ROWCOUNT;

        EXEC dbo.usp_tblBeds_EnsureForRoom @RoomNo = @RoomNo;   -- every new bed starts Available

        SELECT @Rows AS AffectedRows;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_tblRooms_Update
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
        DECLARE @Rows INT = @@ROWCOUNT;

        EXEC dbo.usp_tblBeds_EnsureForRoom @RoomNo = @RoomNo;   -- add beds for a higher capacity, retire empty extra beds

        SELECT @Rows AS AffectedRows;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_tblRooms_Delete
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

-- usp_tblPatients
-- Stored procedures used by PatientService

CREATE OR ALTER PROCEDURE dbo.usp_tblPatients_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SELECT PatientID, FirstName, LastName, DateOfBirth, Gender,
           ContactNumber, Address, Email, IsUnknownPatient, IsActive, CreatedAt, UpdatedAt,
           MiddleName, CivilStatus, BloodType, Allergies, TempID
    FROM   dbo.tblPatients
    WHERE  IsActive = 1
    ORDER  BY LastName, FirstName;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_tblPatients_GetById
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT PatientID, FirstName, LastName, DateOfBirth, Gender,
           ContactNumber, Address, Email, IsUnknownPatient, IsActive, CreatedAt, UpdatedAt,
           MiddleName, CivilStatus, BloodType, Allergies, TempID
    FROM   dbo.tblPatients
    WHERE  PatientID = @PatientID;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_tblPatients_Search
    @SearchTerm NVARCHAR(200) = N''
AS
BEGIN
    SET NOCOUNT ON;
    SET @SearchTerm = ISNULL(@SearchTerm, N'');
    SELECT PatientID, FirstName, LastName, DateOfBirth, Gender,
           ContactNumber, Address, Email, IsUnknownPatient, IsActive, CreatedAt, UpdatedAt,
           MiddleName, CivilStatus, BloodType, Allergies, TempID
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

CREATE OR ALTER PROCEDURE dbo.usp_tblPatients_Create
    @FirstName     NVARCHAR(100),
    @LastName      NVARCHAR(100),
    @DateOfBirth   DATE           = NULL,
    @Gender        NVARCHAR(20)   = NULL,
    @ContactNumber NVARCHAR(30)   = NULL,
    @Address       NVARCHAR(400)  = NULL,
    @Email         NVARCHAR(200)  = NULL,
    @IsUnknownPatient BIT         = 0,
    @MiddleName    NVARCHAR(100)  = NULL,
    @CivilStatus   NVARCHAR(30)   = NULL,
    @BloodType     NVARCHAR(5)    = NULL,
    @Allergies     NVARCHAR(400)  = NULL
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
            (FirstName, MiddleName, LastName, DateOfBirth, Gender, ContactNumber, Address, Email,
             CivilStatus, BloodType, Allergies, IsUnknownPatient)
        VALUES
            (@FirstName, @MiddleName, @LastName, @DateOfBirth, @Gender, @ContactNumber, @Address, @Email,
             @CivilStatus, @BloodType, @Allergies, @IsUnknownPatient);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS PatientID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_tblPatients_Update
    @PatientID     INT,
    @FirstName     NVARCHAR(100),
    @LastName      NVARCHAR(100),
    @DateOfBirth   DATE           = NULL,
    @Gender        NVARCHAR(20)   = NULL,
    @ContactNumber NVARCHAR(30)   = NULL,
    @Address       NVARCHAR(400)  = NULL,
    @Email         NVARCHAR(200)  = NULL,
    @IsUnknownPatient BIT         = 0,
    @MiddleName    NVARCHAR(100)  = NULL,
    @CivilStatus   NVARCHAR(30)   = NULL,
    @BloodType     NVARCHAR(5)    = NULL,
    @Allergies     NVARCHAR(400)  = NULL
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
               -- a screen that does not send these keeps what is stored
               MiddleName    = COALESCE(@MiddleName, MiddleName),
               CivilStatus   = COALESCE(@CivilStatus, CivilStatus),
               BloodType     = COALESCE(@BloodType, BloodType),
               Allergies     = COALESCE(@Allergies, Allergies),
               UpdatedAt     = SYSUTCDATETIME()
        WHERE  PatientID = @PatientID;

        SELECT @@ROWCOUNT AS AffectedRows;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_tblPatients_Delete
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
CREATE OR ALTER PROCEDURE dbo.usp_tblPatients_GetDeleted
    @SearchTerm NVARCHAR(200) = N''
AS
BEGIN
    SET NOCOUNT ON;
    SET @SearchTerm = ISNULL(@SearchTerm, N'');
    SELECT PatientID, FirstName, LastName, DateOfBirth, Gender,
           ContactNumber, Address, Email, IsUnknownPatient, IsActive, CreatedAt, UpdatedAt,
           MiddleName, CivilStatus, BloodType, Allergies, TempID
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
CREATE OR ALTER PROCEDURE dbo.usp_tblPatients_Restore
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

-- usp_tblAdmissions
CREATE OR ALTER PROCEDURE dbo.usp_tblAdmissions_Admit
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

        -- Beds: make sure the room's beds exist, then use the chosen bed (or the first free one when none was chosen)
        EXEC dbo.usp_tblBeds_EnsureForRoom @RoomNo = @RoomNo;
        DECLARE @BedID INT;
        IF @BedNo IS NOT NULL
        BEGIN
            SELECT @BedID = BedID FROM dbo.tblBeds WITH (UPDLOCK, HOLDLOCK)
            WHERE RoomNo = @RoomNo AND BedNo = @BedNo AND IsActive = 1;
            IF @BedID IS NULL
                RAISERROR(N'The selected bed does not belong to this room.', 16, 1);
            IF EXISTS (SELECT 1 FROM dbo.tblBeds WHERE BedID = @BedID AND Status <> N'Available')
                RAISERROR(N'The selected bed is not available. Choose another bed.', 16, 1);
        END
        ELSE
        BEGIN
            SELECT TOP (1) @BedID = BedID, @BedNo = BedNo
            FROM dbo.tblBeds WITH (UPDLOCK, HOLDLOCK)
            WHERE RoomNo = @RoomNo AND IsActive = 1 AND Status = N'Available'
              AND NOT EXISTS (SELECT 1 FROM dbo.tblRoomAssignments ra
                              WHERE ra.RoomNo = @RoomNo AND ra.BedNo = tblBeds.BedNo AND ra.DischargeDate IS NULL)
            ORDER BY BedID;
        END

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
            (PatientID, AssignmentID, BedID, DepartmentCode, DiagnosisCode, Symptoms, Diagnosis,
             DoctorUserID, AttendingPhysician, DoctorSpecialty, NurseUserID, AppointedNurse,
             CompanionName, CompanionRelation, CompanionRelationOther, CompanionContact,
             Reason, AdmitDate, CreatedBy)
        VALUES
            (@PatientID, @AssignmentID, @BedID, @DepartmentCode, @DiagnosisCode, @Symptoms, @Diagnosis,
             @DoctorUserID, @AttendingPhysician, @DoctorSpecialty, @NurseUserID, @AppointedNurse,
             @CompanionName, @CompanionRelation, @CompanionRelationOther, @CompanionContact,
             @Reason, @When, @CreatedBy);

        DECLARE @AdmissionID INT = CAST(SCOPE_IDENTITY() AS INT);

        -- the bed is now taken
        IF @BedID IS NOT NULL
            UPDATE dbo.tblBeds SET Status = N'Occupied', UpdatedAt = SYSUTCDATETIME() WHERE BedID = @BedID;

        -- who came with the patient (Family, Friend or Other + specify)
        IF @CompanionName IS NOT NULL AND LTRIM(RTRIM(@CompanionName)) <> N''
        BEGIN
            DECLARE @Rel NVARCHAR(20) = CASE WHEN LTRIM(RTRIM(ISNULL(@CompanionRelation, N''))) = N'Friend' THEN N'Friend'
                                             WHEN LTRIM(RTRIM(ISNULL(@CompanionRelation, N''))) IN (N'', N'Other') THEN N'Other'
                                             ELSE N'Family' END;
            DECLARE @RelText NVARCHAR(100) =
                CASE WHEN @Rel = N'Family' THEN LEFT(LTRIM(RTRIM(@CompanionRelation)), 100)
                     WHEN @Rel = N'Other'  THEN ISNULL(NULLIF(LTRIM(RTRIM(@CompanionRelationOther)), N''), N'Not specified')
                     ELSE NULL END;
            INSERT INTO dbo.tblCompanions (AdmissionID, PatientID, FullName, Relation, RelationOther, ContactNumber)
            VALUES (@AdmissionID, @PatientID, LEFT(LTRIM(RTRIM(@CompanionName)), 200), @Rel, @RelText,
                    NULLIF(LTRIM(RTRIM(@CompanionContact)), N''));
        END

        -- the diagnosis given at admission
        IF (@Diagnosis IS NOT NULL AND LTRIM(RTRIM(@Diagnosis)) <> N'')
           OR (@DiagnosisCode IS NOT NULL AND LTRIM(RTRIM(@DiagnosisCode)) <> N'')
        BEGIN
            INSERT INTO dbo.tblDiagnoses (AdmissionID, PatientID, DiagnosisCode, Description, IsPrimary,
                                          DiagnosedByUserID, DiagnosedBy, DiagnosedAt)
            SELECT @AdmissionID, @PatientID, NULLIF(LTRIM(RTRIM(@DiagnosisCode)), N''),
                   COALESCE(NULLIF(LTRIM(RTRIM(@Diagnosis)), N''),
                            (SELECT TOP (1) Description FROM dbo.tblDiagnosisCodes WHERE Code = @DiagnosisCode AND IsDeleted = 0),
                            LTRIM(RTRIM(@DiagnosisCode))),
                   1, @DoctorUserID, @AttendingPhysician, @When;
        END

        COMMIT TRANSACTION;

        SELECT @AdmissionID AS AdmissionID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- usp_tblAdmissions_Discharge
CREATE OR ALTER PROCEDURE dbo.usp_tblAdmissions_Discharge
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

        -- free the bed (the admission keeps its BedID as history)
        UPDATE b SET Status = N'Available', UpdatedAt = SYSUTCDATETIME()
        FROM dbo.tblBeds b
        JOIN dbo.tblAdmissions a ON a.BedID = b.BedID
        WHERE a.AdmissionID = @AdmissionID AND b.Status = N'Occupied';

        -- permanent discharge record
        IF NOT EXISTS (SELECT 1 FROM dbo.tblDischargeRecords WHERE AdmissionID = @AdmissionID)
            INSERT INTO dbo.tblDischargeRecords
                (AdmissionID, PatientID, DischargeDate, DischargeSummary, BillID, AgreementID, SettledInFull, DischargedBy)
            SELECT a.AdmissionID, a.PatientID, a.DischargeDate, a.DischargeSummary,
                   (SELECT TOP (1) BillID FROM dbo.tblBills WHERE AdmissionID = a.AdmissionID AND Status <> N'Voided' ORDER BY BillID DESC),
                   (SELECT TOP (1) AgreementID FROM dbo.tblDischargeAgreements WHERE AdmissionID = a.AdmissionID ORDER BY AgreementID DESC),
                   CASE WHEN EXISTS (SELECT 1 FROM dbo.tblBills WHERE AdmissionID = a.AdmissionID AND Status = N'Paid') THEN 1 ELSE 0 END,
                   @DischargedBy
            FROM dbo.tblAdmissions a
            WHERE a.AdmissionID = @AdmissionID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- usp_tblAdmissions_TransferRoom
CREATE OR ALTER PROCEDURE dbo.usp_tblAdmissions_TransferRoom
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

        -- Beds: pick the destination bed (the chosen one, or the first free one) and check it is free
        EXEC dbo.usp_tblBeds_EnsureForRoom @RoomNo = @ToRoomNo;
        DECLARE @NewBedID INT;
        IF @ToBedNo IS NOT NULL
        BEGIN
            SELECT @NewBedID = BedID FROM dbo.tblBeds WITH (UPDLOCK, HOLDLOCK)
            WHERE RoomNo = @ToRoomNo AND BedNo = @ToBedNo AND IsActive = 1;
            IF @NewBedID IS NULL
                RAISERROR(N'The selected bed does not belong to the destination room.', 16, 1);
            IF EXISTS (SELECT 1 FROM dbo.tblBeds WHERE BedID = @NewBedID AND Status <> N'Available')
                RAISERROR(N'The selected bed is not available.', 16, 1);
        END
        ELSE
        BEGIN
            SELECT TOP (1) @NewBedID = BedID, @ToBedNo = BedNo
            FROM dbo.tblBeds WITH (UPDLOCK, HOLDLOCK)
            WHERE RoomNo = @ToRoomNo AND IsActive = 1 AND Status = N'Available'
              AND NOT EXISTS (SELECT 1 FROM dbo.tblRoomAssignments ra
                              WHERE ra.RoomNo = @ToRoomNo AND ra.BedNo = tblBeds.BedNo AND ra.DischargeDate IS NULL)
            ORDER BY BedID;
        END

        DECLARE @Now DATETIME2(0) = SYSUTCDATETIME();

        -- the old bed is free again
        UPDATE b SET Status = N'Available', UpdatedAt = @Now
        FROM dbo.tblBeds b
        JOIN dbo.tblAdmissions a ON a.BedID = b.BedID
        WHERE a.AdmissionID = @AdmissionID AND b.Status = N'Occupied';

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

        UPDATE dbo.tblAdmissions SET AssignmentID = @NewAssignmentID, BedID = @NewBedID, UpdatedAt = @Now WHERE AdmissionID = @AdmissionID;
        IF @NewBedID IS NOT NULL
            UPDATE dbo.tblBeds SET Status = N'Occupied', UpdatedAt = @Now WHERE BedID = @NewBedID;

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

-- usp_tblAdmissionCharges
CREATE OR ALTER PROCEDURE dbo.usp_tblAdmissionCharges_Add
    @AdmissionID INT,
    @ServiceID   INT,
    @Quantity    INT,
    @ChargedBy   NVARCHAR(200) = NULL,
    @NurseID     INT           = NULL      -- the nurse who gave the service (optional)
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- when a nurse records the service herself, she is the nurse on it
        IF @NurseID IS NULL
            SELECT @NurseID = UserID FROM dbo.tblUsers WHERE Email = @ChargedBy AND Role = N'Nurse' AND IsActive = 1;
        IF @NurseID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.tblUsers WHERE UserID = @NurseID AND Role = N'Nurse' AND IsActive = 1)
            RAISERROR(N'The selected nurse was not found.', 16, 1);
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

        INSERT INTO dbo.tblAdmissionCharges (AdmissionID, ServiceID, Description, Quantity, UnitPrice, ChargedBy, NurseID)
        VALUES (@AdmissionID, @ServiceID, @Name, @Quantity, @Price, @ChargedBy, @NurseID);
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

CREATE OR ALTER PROCEDURE dbo.usp_tblAdmissionCharges_Void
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

CREATE OR ALTER PROCEDURE dbo.usp_tblAdmissionCharges_GetByAdmission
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

-- usp_tblRoomAssignments
-- Assign a patient to a room (creates open assignment + marks room Occupied)
CREATE OR ALTER PROCEDURE dbo.usp_tblRoomAssignments_Assign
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
CREATE OR ALTER PROCEDURE dbo.usp_tblRoomAssignments_Discharge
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

        -- the bed that assignment used is free again
        UPDATE b SET Status = N'Available', UpdatedAt = SYSUTCDATETIME()
        FROM   dbo.tblBeds b
        JOIN   dbo.tblRoomAssignments ra ON ra.RoomNo = b.RoomNo AND ra.BedNo = b.BedNo
        WHERE  ra.AssignmentID = @TargetID AND b.Status = N'Occupied';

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
CREATE OR ALTER PROCEDURE dbo.usp_tblRoomAssignments_GetOpen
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
CREATE OR ALTER PROCEDURE dbo.usp_tblRoomAssignments_GetHistory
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
CREATE OR ALTER PROCEDURE dbo.usp_tblRoomAssignments_GetActiveByRoom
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

/* ---------- 9. Seed data and backfill of existing rows ---------- */
-- Core seed data and backfill, safe to run any number of times and on a database that already holds data.
--   1. beds for every room            2. beds in use / BedID on existing admissions
--   3. companions, diagnoses and discharge records for existing admissions
--   4. the HospitalName setting       5. the user accounts
-- Runs last in Script.PostDeployment.sql (after the demo data) and at the end of Migration_001_SchemaSupport.sql.
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;

-- 1) One bed per unit of room capacity (Bed-1, Bed-2, ...). New beds are Available by default.
INSERT INTO dbo.tblBeds (RoomNo, BedNo)
SELECT r.RoomNo, N'Bed-' + CAST(n.n AS NVARCHAR(10))
FROM   dbo.tblRooms r
JOIN  (SELECT TOP (500) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n FROM sys.all_objects) n ON n.n <= r.Capacity
WHERE  NOT EXISTS (SELECT 1 FROM dbo.tblBeds b WHERE b.RoomNo = r.RoomNo AND b.BedNo = N'Bed-' + CAST(n.n AS NVARCHAR(10)));

-- 2) Existing admissions get the BedID of the bed their room assignment uses, and beds in use are marked Occupied.
UPDATE a SET a.BedID = b.BedID
FROM   dbo.tblAdmissions a
JOIN   dbo.tblRoomAssignments ra ON ra.AssignmentID = a.AssignmentID
JOIN   dbo.tblBeds b ON b.RoomNo = ra.RoomNo AND b.BedNo = ra.BedNo
WHERE  a.BedID IS NULL;

UPDATE b SET b.Status = N'Occupied', b.UpdatedAt = SYSUTCDATETIME()
FROM   dbo.tblBeds b
WHERE  b.Status = N'Available'
  AND  EXISTS (SELECT 1 FROM dbo.tblRoomAssignments ra
               WHERE ra.RoomNo = b.RoomNo AND ra.BedNo = b.BedNo AND ra.DischargeDate IS NULL);

-- 3a) Companions that were stored on the admission row
INSERT INTO dbo.tblCompanions (AdmissionID, PatientID, FullName, Relation, RelationOther, ContactNumber)
SELECT a.AdmissionID, a.PatientID, LEFT(LTRIM(RTRIM(a.CompanionName)), 200),
       CASE WHEN LTRIM(RTRIM(ISNULL(a.CompanionRelation, N''))) = N'Friend' THEN N'Friend'
            WHEN LTRIM(RTRIM(ISNULL(a.CompanionRelation, N''))) IN (N'', N'Other') THEN N'Other'
            ELSE N'Family' END,
       CASE WHEN LTRIM(RTRIM(ISNULL(a.CompanionRelation, N''))) = N'Friend' THEN NULL
            WHEN LTRIM(RTRIM(ISNULL(a.CompanionRelation, N''))) IN (N'', N'Other')
                 THEN ISNULL(NULLIF(LTRIM(RTRIM(a.CompanionRelationOther)), N''), N'Not specified')
            ELSE LEFT(LTRIM(RTRIM(a.CompanionRelation)), 100) END,
       NULLIF(LTRIM(RTRIM(a.CompanionContact)), N'')
FROM   dbo.tblAdmissions a
WHERE  a.CompanionName IS NOT NULL AND LTRIM(RTRIM(a.CompanionName)) <> N''
  AND  NOT EXISTS (SELECT 1 FROM dbo.tblCompanions c WHERE c.AdmissionID = a.AdmissionID);

-- 3b) Diagnoses that were stored on the admission row
INSERT INTO dbo.tblDiagnoses (AdmissionID, PatientID, DiagnosisCode, Description, IsPrimary, DiagnosedByUserID, DiagnosedBy, DiagnosedAt)
SELECT a.AdmissionID, a.PatientID, NULLIF(LTRIM(RTRIM(a.DiagnosisCode)), N''),
       COALESCE(NULLIF(LTRIM(RTRIM(a.Diagnosis)), N''), dc.Description, LTRIM(RTRIM(a.DiagnosisCode))),
       1, a.DoctorUserID, a.AttendingPhysician, a.AdmitDate
FROM   dbo.tblAdmissions a
LEFT JOIN dbo.tblDiagnosisCodes dc ON dc.Code = a.DiagnosisCode AND dc.IsDeleted = 0
WHERE  ((a.Diagnosis IS NOT NULL AND LTRIM(RTRIM(a.Diagnosis)) <> N'')
     OR (a.DiagnosisCode IS NOT NULL AND LTRIM(RTRIM(a.DiagnosisCode)) <> N''))
  AND  NOT EXISTS (SELECT 1 FROM dbo.tblDiagnoses d WHERE d.AdmissionID = a.AdmissionID);

-- 3c) Discharge records for stays that were discharged before this table existed
INSERT INTO dbo.tblDischargeRecords (AdmissionID, PatientID, DischargeDate, DischargeSummary, BillID, AgreementID, SettledInFull, DischargedBy)
SELECT a.AdmissionID, a.PatientID, ISNULL(a.DischargeDate, ISNULL(a.UpdatedAt, a.AdmitDate)), a.DischargeSummary,
       (SELECT TOP (1) BillID FROM dbo.tblBills WHERE AdmissionID = a.AdmissionID AND Status <> N'Voided' ORDER BY BillID DESC),
       (SELECT TOP (1) AgreementID FROM dbo.tblDischargeAgreements WHERE AdmissionID = a.AdmissionID ORDER BY AgreementID DESC),
       CASE WHEN EXISTS (SELECT 1 FROM dbo.tblBills WHERE AdmissionID = a.AdmissionID AND Status = N'Paid') THEN 1 ELSE 0 END,
       NULL
FROM   dbo.tblAdmissions a
WHERE  a.Status = N'Discharged'
  AND  NOT EXISTS (SELECT 1 FROM dbo.tblDischargeRecords d WHERE d.AdmissionID = a.AdmissionID);

-- 4) Hospital name (change it from the application or with usp_tblSettings_Set)
IF NOT EXISTS (SELECT 1 FROM dbo.tblSettings WHERE SettingKey = N'HospitalName')
    INSERT INTO dbo.tblSettings (SettingKey, SettingValue, UpdatedBy)
    VALUES (N'HospitalName', N'Hospital Management System', N'seed');

-- 5) Accounts. Every account below uses the password  Hospital@123  (BCrypt hashes, the format PasswordHelper checks).
--    Change or delete them before real use. Accounts that already exist are not touched.
DECLARE @Seed TABLE (FullName NVARCHAR(150), Email NVARCHAR(200), PasswordHash NVARCHAR(256),
                     Role NVARCHAR(30), Specialty NVARCHAR(100));
INSERT INTO @Seed (FullName, Email, PasswordHash, Role, Specialty) VALUES
    (N'System Administrator', N'admin@hospital.com', N'$2b$11$dKKYTscvavIjH4ElgECEi.KQzbnAhF5NpomgFvUEZLFnr.UFa3GEy', N'Admin', NULL),
    (N'Dr. Neil Santos', N'neurologist@hospital.com', N'$2b$11$ARjOR.Yo1yWtxfkdBgWuD.iLNadQ7f72acMWTZ282jjSqmuIh1Oza', N'Doctor', N'Neurologist'),
    (N'Dr. Gina Reyes', N'gynecologist@hospital.com', N'$2b$11$Wnpzdr9dEQFA/N694Y1fW.QRP5Cm9xVRuqUsGTSKPsIReUpP1hbz2', N'Doctor', N'Gynecologist'),
    (N'Dr. Paolo Cruz', N'generalist@hospital.com', N'$2b$11$m7cfJ6RX8N3lhTJ38OAEg.raUiBcuyLsYPwcyIar.UUpGVbNkCCLG', N'Doctor', N'General Medicine'),
    (N'Nurse Ana Lopez', N'nurse1@hospital.com', N'$2b$11$ZeO3g/VydR3n.b9ESucOD.MvpsTBLylV3bzE33sJhLDzBonj3b7g.', N'Nurse', NULL),
    (N'Nurse Ben Ramos', N'nurse2@hospital.com', N'$2b$11$iFo/cdRsb.anlaEFK78GA./un7pRng1jEH.1ULNu5FFt71kqBPtjS', N'Nurse', NULL),
    (N'Front Desk Staff', N'staff@hospital.com', N'$2b$11$YrK5EN0stNYy0yn2r8MhJ..mSJ3bX4A0MA4esDWY9BBBaQd5ADYNi', N'Staff', NULL);

INSERT INTO dbo.tblUsers (FullName, Email, PasswordHash, Role, Specialty)
SELECT s.FullName, s.Email, s.PasswordHash, s.Role, s.Specialty
FROM   @Seed s
WHERE  NOT EXISTS (SELECT 1 FROM dbo.tblUsers u WHERE u.Email = s.Email);
GO

/* ---------- Result ---------- */
SELECT N'Rooms' AS Item, COUNT(*) AS [Count] FROM dbo.tblRooms
UNION ALL SELECT N'Beds',                COUNT(*) FROM dbo.tblBeds
UNION ALL SELECT N'Beds Available',      COUNT(*) FROM dbo.tblBeds WHERE Status = N'Available'
UNION ALL SELECT N'Beds Occupied',       COUNT(*) FROM dbo.tblBeds WHERE Status = N'Occupied'
UNION ALL SELECT N'Users',               COUNT(*) FROM dbo.tblUsers
UNION ALL SELECT N'Companions',          COUNT(*) FROM dbo.tblCompanions
UNION ALL SELECT N'Diagnoses',           COUNT(*) FROM dbo.tblDiagnoses
UNION ALL SELECT N'Discharge records',   COUNT(*) FROM dbo.tblDischargeRecords;
SELECT SettingKey, SettingValue FROM dbo.tblSettings;
GO
