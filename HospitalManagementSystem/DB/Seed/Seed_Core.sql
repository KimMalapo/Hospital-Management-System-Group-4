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
