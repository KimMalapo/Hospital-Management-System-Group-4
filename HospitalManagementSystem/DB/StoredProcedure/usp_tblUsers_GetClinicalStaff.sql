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
