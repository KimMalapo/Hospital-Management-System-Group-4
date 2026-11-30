-- Application-wide settings as key/value pairs. HospitalName is the name printed on receipts, statements and certificates.
CREATE TABLE dbo.tblSettings
(
    SettingKey   NVARCHAR(100) NOT NULL,
    SettingValue NVARCHAR(500) NOT NULL,
    UpdatedAt    DATETIME2(0)  NOT NULL CONSTRAINT DF_tblSettings_UpdatedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedBy    NVARCHAR(200) NULL,
    CONSTRAINT PK_tblSettings PRIMARY KEY CLUSTERED (SettingKey)
);
GO
