CREATE PROCEDURE dbo.usp_tblSettings_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SELECT SettingKey, SettingValue, UpdatedAt, UpdatedBy FROM dbo.tblSettings ORDER BY SettingKey;
END
GO

CREATE PROCEDURE dbo.usp_tblSettings_Get
    @SettingKey NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT SettingKey, SettingValue, UpdatedAt, UpdatedBy FROM dbo.tblSettings WHERE SettingKey = @SettingKey;
END
GO

-- Creates the setting or changes its value.
CREATE PROCEDURE dbo.usp_tblSettings_Set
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
