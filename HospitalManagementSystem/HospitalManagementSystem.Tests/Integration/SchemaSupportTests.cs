using BusinessLogic;
using BusinessLogic.Controllers;
using BusinessLogic.Repositories;
using Microsoft.Data.SqlClient;
using Model;
using Xunit;

namespace HospitalManagementSystem.Tests.Integration;

/// <summary>
/// The database support for the new features: roles, beds, unknown patients, companions, diagnoses,
/// discharge records, settings and seed data, plus the migration script for existing databases.
/// </summary>
[Collection("LocalDb")]
public class SchemaSupportTests : IDisposable
{
    private readonly LocalDbFixture _db;

    public SchemaSupportTests(LocalDbFixture db)
    {
        _db = db;
        CurrentUser.Clear();
    }

    public void Dispose() => CurrentUser.Clear();

    [SkippableFact]
    public void Role_defaults_to_Staff_and_new_beds_default_to_Available()
    {
        Skip.IfNot(_db.LocalDbAvailable, _db.SkipReason);
        Assert.Contains("Staff", Text("SELECT definition FROM sys.default_constraints WHERE name = N'DF_tblUsers_Role'"));
        Assert.Contains("Available", Text("SELECT definition FROM sys.default_constraints WHERE name = N'DF_tblBeds_Status'"));
    }

    [SkippableFact]
    public void Seed_data_has_accounts_beds_and_hospital_name()
    {
        Skip.IfNot(_db.LocalDbAvailable, _db.SkipReason);
        Assert.Equal("Admin", Text("SELECT Role FROM dbo.tblUsers WHERE Email = N'admin@hospital.com'"));
        Assert.Equal("Nurse", Text("SELECT Role FROM dbo.tblUsers WHERE Email = N'nurse1@hospital.com'"));
        Assert.Equal("Neurologist", Text("SELECT Specialty FROM dbo.tblUsers WHERE Email = N'neurologist@hospital.com'"));
        Assert.False(string.IsNullOrWhiteSpace(Text("SELECT SettingValue FROM dbo.tblSettings WHERE SettingKey = N'HospitalName'")));
        Assert.True(Scalar("SELECT COUNT(*) FROM dbo.tblBeds") > 0);
        Assert.Equal(0, Scalar(
            "SELECT COUNT(*) FROM dbo.tblRooms r WHERE (SELECT COUNT(*) FROM dbo.tblBeds b WHERE b.RoomNo = r.RoomNo AND b.IsActive = 1) < r.Capacity"));
    }

    [SkippableFact]
    public void Migration_script_can_be_run_again_without_errors_or_duplicates()
    {
        Skip.IfNot(_db.LocalDbAvailable, _db.SkipReason);
        var before = _db.ScriptErrors.Count;
        var counts = Counts();

        _db.RunMigration();
        _db.RunMigration();

        Assert.True(_db.ScriptErrors.Count == before, string.Join(Environment.NewLine, _db.ScriptErrors.Skip(before)));
        Assert.Equal(counts, Counts());
    }

    [SkippableFact]
    public void Admission_takes_a_bed_keeps_companion_and_diagnosis_and_unknown_patient_gets_a_temporary_id()
    {
        Skip.IfNot(_db.LocalDbAvailable, _db.SkipReason);
        Assert.True(_db.ScriptErrors.Count == 0, "Fix the script errors first: " + string.Join("; ", _db.ScriptErrors));

        CurrentUser.Set("admin@test.hms", "Admin");
        var cs = _db.ConnectionString;
        var suffix = Guid.NewGuid().ToString("N")[..8];
        var roomNo = "SS-" + suffix;
        new RoomService(cs).Create(roomNo, "GEN", 900m, capacity: 2);

        // an unknown (unconscious) patient gets a temporary ID
        var unknownId = new PatientController(cs).Create(new Patient { IsUnknownPatient = true });
        var unknown = new PatientRepository(cs).GetById(unknownId)!;
        Assert.True(unknown.IsUnknownPatient);
        Assert.StartsWith("TMP-", unknown.TempID);

        var nurseId = Scalar("SELECT UserID FROM dbo.tblUsers WHERE Email = N'nurse1@hospital.com'");
        var admissionId = Scalar(
            "EXEC dbo.usp_tblAdmissions_Admit @PatientID = @p, @RoomNo = @r, @BedNo = N'Bed-2', @Symptoms = N'Chest pain', " +
            "@Diagnosis = N'Observation', @NurseUserID = @n, @CompanionName = N'Maria Cruz', @CompanionRelation = N'Other', " +
            "@CompanionRelationOther = N'Neighbour', @CompanionContact = N'0917', @CreatedBy = N'test'",
            new SqlParameter("@p", unknownId), new SqlParameter("@r", roomNo), new SqlParameter("@n", nurseId));

        // the bed is taken and stored on the admission; the other bed stays Available
        Assert.Equal("Occupied", Text("SELECT Status FROM dbo.tblBeds WHERE RoomNo = @r AND BedNo = N'Bed-2'", new SqlParameter("@r", roomNo)));
        Assert.Equal("Available", Text("SELECT Status FROM dbo.tblBeds WHERE RoomNo = @r AND BedNo = N'Bed-1'", new SqlParameter("@r", roomNo)));
        Assert.Equal(1, Scalar(
            "SELECT COUNT(*) FROM dbo.tblAdmissions a JOIN dbo.tblBeds b ON b.BedID = a.BedID " +
            "WHERE a.AdmissionID = @a AND b.BedNo = N'Bed-2' AND a.AppointedNurseID = @n AND a.Symptoms = N'Chest pain'",
            new SqlParameter("@a", admissionId), new SqlParameter("@n", nurseId)));

        // the companion (Other + specify) and the diagnosis were saved
        Assert.Equal("Other|Neighbour", Text("SELECT Relation + N'|' + RelationOther FROM dbo.tblCompanions WHERE AdmissionID = @a", new SqlParameter("@a", admissionId)));
        Assert.Equal(1, Scalar("SELECT COUNT(*) FROM dbo.tblDiagnoses WHERE AdmissionID = @a AND Description = N'Observation'", new SqlParameter("@a", admissionId)));

        // a taken bed cannot be used again
        var otherPatient = new PatientService(cs).Create(new Patient
        {
            FirstName = "Bed", LastName = "Test" + suffix, DateOfBirth = new DateTime(1991, 2, 3), Gender = "Male"
        });
        Assert.Throws<SqlException>(() => Scalar(
            "EXEC dbo.usp_tblAdmissions_Admit @PatientID = @p, @RoomNo = @r, @BedNo = N'Bed-2', @CreatedBy = N'test'",
            new SqlParameter("@p", otherPatient), new SqlParameter("@r", roomNo)));

        // closing the room assignment frees the bed, and the admission keeps its BedID (records are kept)
        Exec("EXEC dbo.usp_tblRoomAssignments_Discharge @RoomNo = @r", new SqlParameter("@r", roomNo));
        Assert.Equal("Available", Text("SELECT Status FROM dbo.tblBeds WHERE RoomNo = @r AND BedNo = N'Bed-2'", new SqlParameter("@r", roomNo)));
        Assert.Equal(1, Scalar("SELECT COUNT(*) FROM dbo.tblAdmissions WHERE AdmissionID = @a AND BedID IS NOT NULL", new SqlParameter("@a", admissionId)));
    }

    [SkippableFact]
    public void Hospital_name_can_be_read_and_only_an_admin_can_change_it()
    {
        Skip.IfNot(_db.LocalDbAvailable, _db.SkipReason);
        var settings = new SettingsService(_db.ConnectionString);

        CurrentUser.Set("staff@test.hms", "Staff");
        Assert.Throws<UnauthorizedAccessException>(() => settings.SetHospitalName("Hacked General"));

        CurrentUser.Set("admin@test.hms", "Admin");
        var original = settings.GetHospitalName();
        try
        {
            settings.SetHospitalName("St. Luke Test Hospital");
            Assert.Equal("St. Luke Test Hospital", settings.GetHospitalName());
            Assert.Throws<ValidationException>(() => settings.SetHospitalName("   "));
        }
        finally
        {
            if (original != null) settings.SetHospitalName(original);
        }
    }

    private List<int> Counts() => new()
    {
        Scalar("SELECT COUNT(*) FROM dbo.tblBeds"),
        Scalar("SELECT COUNT(*) FROM dbo.tblUsers"),
        Scalar("SELECT COUNT(*) FROM dbo.tblSettings"),
        Scalar("SELECT COUNT(*) FROM dbo.tblCompanions"),
        Scalar("SELECT COUNT(*) FROM dbo.tblDiagnoses"),
        Scalar("SELECT COUNT(*) FROM dbo.tblDischargeRecords"),
        Scalar("SELECT COUNT(*) FROM dbo.tblAdmissions")
    };

    private string Text(string sql, params SqlParameter[] parameters)
    {
        using var conn = new SqlConnection(_db.ConnectionString);
        conn.Open();
        using var cmd = new SqlCommand(sql, conn);
        cmd.Parameters.AddRange(parameters);
        return Convert.ToString(cmd.ExecuteScalar()) ?? "";
    }

    private int Scalar(string sql, params SqlParameter[] parameters)
    {
        using var conn = new SqlConnection(_db.ConnectionString);
        conn.Open();
        using var cmd = new SqlCommand(sql, conn);
        cmd.Parameters.AddRange(parameters);
        return Convert.ToInt32(cmd.ExecuteScalar());
    }

    private void Exec(string sql, params SqlParameter[] parameters)
    {
        using var conn = new SqlConnection(_db.ConnectionString);
        conn.Open();
        using var cmd = new SqlCommand(sql, conn);
        cmd.Parameters.AddRange(parameters);
        cmd.ExecuteNonQuery();
    }
}
