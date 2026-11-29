-- Re-runnable demo accounts for the defense. Run once on HospitalDB (after the tables exist).
-- Every account below uses the password:  Hospital@123
-- Change these (or delete this script's accounts) before using the system for real.
-- The password hashes are BCrypt, the same format PasswordHelper.Verify checks.
SET NOCOUNT ON;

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

SELECT UserID, FullName, Email, Role, Specialty FROM dbo.tblUsers WHERE Email IN (SELECT Email FROM @Seed);
