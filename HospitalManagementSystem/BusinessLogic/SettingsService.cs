namespace BusinessLogic;

/// <summary>
/// Application settings kept in dbo.tblSettings. Today that is the hospital name printed on receipts,
/// statements and medical certificates. Anyone logged in can read; only an Admin can change.
/// </summary>
public class SettingsService : ServiceBase
{
    public const string HospitalNameKey = "HospitalName";
    private const int MaxNameLength = 200;

    public SettingsService(string connectionString) : base(connectionString) { }

    /// <summary>The stored value of a setting, or null when it does not exist.</summary>
    public string? Get(string key)
    {
        var k = RequireText(key, "Setting", 100);
        return Run("SettingsService.Get", () =>
        {
            var dt = Db.QuerySP("usp_tblSettings_Get", P("@SettingKey", k));
            return dt.Rows.Count == 0 ? null : RowReader.Str(dt.Rows[0], "SettingValue");
        });
    }

    /// <summary>The hospital name, or null when none is stored yet.</summary>
    public string? GetHospitalName() => Get(HospitalNameKey);

    /// <summary>Changes the hospital name. Admin only.</summary>
    public void SetHospitalName(string? name)
    {
        var value = RequireText(name, "Hospital name", MaxNameLength);
        Permissions.Require(AppAction.ManageMasterData);
        RunVoid("SettingsService.SetHospitalName", () =>
            Db.QuerySP("usp_tblSettings_Set",
                P("@SettingKey", HospitalNameKey),
                P("@SettingValue", value),
                P("@UpdatedBy", CurrentUser.EmailOrSystem)));
    }
}
