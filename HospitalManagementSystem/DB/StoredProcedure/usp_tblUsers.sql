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
