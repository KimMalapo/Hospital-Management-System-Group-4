using BusinessLogic;
using Microsoft.Data.SqlClient;

namespace UI
{
    /// <summary>
    /// Start-up database check. It never creates a partial schema: if the database or a required table or
    /// procedure is missing, it shows a clear message and returns false so the app can stop cleanly.
    /// It also makes sure the two demo accounts exist.
    /// </summary>
    internal static class DbInitializer
    {
        /// <summary>The last problem found, or null when the database is ready.</summary>
        public static string? StartupError { get; private set; }

        private static readonly string[] RequiredTables =
        {
            "tblUsers", "tblPatients", "tblRooms", "tblRoomAssignments", "tblRoomTypes", "tblDepartmentTypes",
            "tblDiagnosisCodes", "tblDrugCategories", "tblAuditLog", "tblAdmissions", "tblServices",
            "tblAdmissionCharges", "tblBills", "tblBillItems", "tblPayments",
            "tblBeds", "tblCompanions", "tblDiagnoses", "tblDischargeRecords", "tblSettings"
        };

        private static readonly string[] RequiredProcedures =
        {
            "usp_tblUsers_GetByEmail", "usp_tblPatients_GetAll", "usp_tblRooms_GetAll",
            "usp_tblAdmissions_Admit", "usp_tblServices_GetAll", "usp_tblAdmissionCharges_Add",
            "usp_tblBills_Generate", "usp_tblPayments_Post", "usp_Report_BillingSummary", "usp_Dashboard_Counts",
            "usp_tblBeds_EnsureForRoom", "usp_tblSettings_Get"
        };

        // Demo accounts for the defense. They are created when missing and, if they already exist, their
        // password, role and active flag are reset so these logins always work. Remove them before real use.
        private const string DemoPassword = "Hospital@123";

        private static readonly (string Name, string Email, string Role, string? Specialty)[] DemoUsers =
        {
            ("System Administrator", "admin@hospital.com", "Admin", null),
            ("Front Desk Staff", "staff@hospital.com", "Staff", null),
            ("Dr. Neil Santos", "neurologist@hospital.com", "Doctor", "Neurologist"),
            ("Dr. Gina Reyes", "gynecologist@hospital.com", "Doctor", "Gynecologist"),
            ("Dr. Paolo Cruz", "generalist@hospital.com", "Doctor", "General Medicine"),
            ("Nurse Ana Lopez", "nurse1@hospital.com", "Nurse", null),
            ("Nurse Ben Ramos", "nurse2@hospital.com", "Nurse", null),
            ("System Administrator", "admin@example.com", "Admin", null),
            ("Staff", "staff@example.com", "Staff", null)
        };

        /// <summary>Returns true when the app can start. Shows a message box when it cannot.</summary>
        public static bool EnsureDatabase(bool showMessage = true)
        {
            StartupError = null;
            try
            {
                var connection = Config.GetConnectionString();

                using var conn = new SqlConnection(connection);
                try { conn.Open(); }
                catch (Exception ex)
                {
                    Logger.Error("DbInitializer: cannot connect", ex);
                    return Fail("The application cannot connect to the database.\n\n" + ex.Message +
                                "\n\nCheck HMS_CONNECTION_STRING or appsettings.json, and that SQL Server is running.",
                                showMessage);
                }

                var missing = FindMissing(conn, RequiredTables, "U");
                missing.AddRange(FindMissing(conn, RequiredProcedures, "P"));
                if (missing.Count > 0)
                    return Fail("The database is not fully set up. Missing: " + string.Join(", ", missing.Take(8)) +
                                (missing.Count > 8 ? $" and {missing.Count - 8} more" : "") +
                                ".\n\nFor an existing database run DB\\Migration\\Migration_001_SchemaSupport.sql in SQL Server Management Studio (it keeps all data and can be re-run), or publish the DB project to a new database, then start the app again.", showMessage);

                EnsureDemoUsers(conn);
                return true;
            }
            catch (Exception ex)
            {
                Logger.Error("DbInitializer.EnsureDatabase failed", ex);
                return Fail("Unexpected problem while checking the database: " + ex.Message, showMessage);
            }
        }

        private static bool Fail(string message, bool show)
        {
            StartupError = message;
            if (show) UIHelper.ShowError(message, "Database not ready");
            return false;
        }

        // type is the OBJECT_ID type code: "U" for tables, "P" for stored procedures.
        private static List<string> FindMissing(SqlConnection conn, IEnumerable<string> names, string type)
        {
            var missing = new List<string>();
            foreach (var name in names)
            {
                using var cmd = conn.CreateCommand();
                cmd.CommandText = $"SELECT OBJECT_ID(@n, N'{type}')";
                cmd.Parameters.AddWithValue("@n", "dbo." + name);
                if (cmd.ExecuteScalar() is DBNull or null) missing.Add(name);
            }
            return missing;
        }

        // A problem here is logged but never stops the app: the accounts are a convenience, not a requirement.
        private static void EnsureDemoUsers(SqlConnection conn)
        {
            try
            {
                foreach (var (name, email, role, specialty) in DemoUsers)
                {
                    using var cmd = conn.CreateCommand();
                    cmd.CommandText = @"
                        IF EXISTS (SELECT 1 FROM dbo.tblUsers WHERE Email = @email)
                            UPDATE dbo.tblUsers
                            SET PasswordHash = @hash, Role = @role, Specialty = @specialty, IsActive = 1
                            WHERE Email = @email;
                        ELSE
                            INSERT INTO dbo.tblUsers (FullName, Email, PasswordHash, Role, Specialty)
                            VALUES (@name, @email, @hash, @role, @specialty);";
                    cmd.Parameters.AddWithValue("@name", name);
                    cmd.Parameters.AddWithValue("@email", email);
                    cmd.Parameters.AddWithValue("@hash", PasswordHelper.Hash(DemoPassword));
                    cmd.Parameters.AddWithValue("@role", role);
                    cmd.Parameters.AddWithValue("@specialty", (object?)specialty ?? DBNull.Value);
                    cmd.ExecuteNonQuery();
                }
            }
            catch (Exception ex)
            {
                Logger.Error("DbInitializer.EnsureDemoUsers failed", ex);
            }
        }
    }
}
