using System;
using System.Data;
using System.Linq;
using System.Text.RegularExpressions;
using Microsoft.Data.SqlClient;

namespace BusinessLogic
{
    /// <summary>
    /// User accounts: login, register and role changes.
    /// A new account is always Staff. Admin, Doctor and Nurse accounts can only be created or granted by an
    /// Admin who is already signed in, so nobody becomes an Admin just by registering.
    /// </summary>
    public class UserService
    {
        public const string StaffRole = "Staff";

        /// <summary>The roles the database allows (see CK_tblUsers_Role).</summary>
        public static readonly string[] Roles = { "Admin", "Staff", "Doctor", "Nurse" };

        private static readonly Regex EmailPattern =
            new(@"^[^@\s]+@[^@\s]+\.[^@\s]+$", RegexOptions.Compiled);

        private readonly DbExecutor _db;

        public UserService(string connectionString)
        {
            _db = new DbExecutor(connectionString);
        }

        public (bool Success, string Role, string Message) Login(string email, string password)
        {
            var dt = _db.QuerySP("usp_tblUsers_GetByEmail",
                new SqlParameter("@Email", email));

            if (dt.Rows.Count == 0)
                return (false, "", "Invalid email or password");

            var row = dt.Rows[0];
            // The column is PasswordHash (see dbo.tblUsers). Reading "Password" threw an error,
            // so nobody could sign in.
            var hash = RowReader.Str(row, "PasswordHash");
            var role = RowReader.Str(row, "Role") ?? StaffRole;

            if (!PasswordHelper.Verify(password, hash ?? ""))
                return (false, "", "Invalid email or password");

            return (true, role, "Login successful");
        }

        /// <summary>
        /// Creates an account. Staff accounts need no sign-in. Any other role (Admin, Doctor, Nurse) needs a
        /// signed-in Admin. A Doctor needs a specialty (for example Neurologist or Gynecologist).
        /// </summary>
        public int Register(string email, string password, string role = StaffRole,
                            string? fullName = null, string? specialty = null)
        {
            var cleanEmail = (email ?? "").Trim();
            if (!EmailPattern.IsMatch(cleanEmail))
                throw new ValidationException("Enter a valid email address.", "Email");
            if (string.IsNullOrWhiteSpace(password))
                throw new ValidationException("Password is required.", "Password");

            var cleanRole = NormalizeRole(role);
            var name = InputRules.OptionalPersonName(fullName, "Full name", 150);
            var spec = cleanRole == "Doctor"
                ? InputRules.RequirePersonName(specialty, "Specialty", 100)
                : null;

            // Only an Admin can create an account that is more than plain Staff.
            if (cleanRole != StaffRole)
                Permissions.Require(AppAction.ManageUsers);

            var hash = PasswordHelper.Hash(password);

            try
            {
                return CreateAccount(cleanEmail, hash, cleanRole, name, spec);
            }
            catch (SqlException ex) when (ex.Number == 2627 || ex.Number == 2601)
            {
                throw new InvalidOperationException("Email already registered");
            }
        }

        /// <summary>
        /// Sign-up from the Register screen. The account is always Staff.
        /// Returns 1 when the account was created. A duplicate email raises the SQL duplicate-key error
        /// (2601 / 2627), which the Register screen shows as "already exists".
        /// </summary>
        public int CreateUser(string email, string passwordHash, string? fullName = null)
        {
            var name = InputRules.OptionalPersonName(fullName, "Full name", 150);
            return CreateAccount((email ?? "").Trim(), passwordHash, StaffRole, name, null);
        }

        /// <summary>
        /// Changes the role of an existing account (for example Staff to Admin). Admin only.
        /// An Admin cannot change their own role, so the system can never be left without an Admin by accident.
        /// </summary>
        public void SetRole(string email, string role, string? specialty = null)
        {
            var cleanEmail = (email ?? "").Trim();
            if (cleanEmail.Length == 0)
                throw new ValidationException("Select a user first.", "Email");

            var cleanRole = NormalizeRole(role);
            var spec = cleanRole == "Doctor"
                ? InputRules.RequirePersonName(specialty, "Specialty", 100)
                : null;

            Permissions.Require(AppAction.ManageUsers);

            if (string.Equals(cleanEmail, CurrentUser.Email, StringComparison.OrdinalIgnoreCase))
                throw new ValidationException("You cannot change your own role. Ask another Admin.", "Email");

            var result = _db.QuerySP("usp_tblUsers_SetRole",
                new SqlParameter("@Email", cleanEmail),
                new SqlParameter("@Role", cleanRole),
                new SqlParameter("@Specialty", (object?)spec ?? DBNull.Value));

            var affected = result.Rows.Count > 0 ? RowReader.Int(result.Rows[0], "AffectedRows") : 0;
            if (affected == 0)
                throw new ValidationException("No active user with that email was found.", "Email");
        }

        // The stored procedure ends with SELECT SCOPE_IDENTITY() AS UserID, so read it as a scalar.
        private int CreateAccount(string email, string passwordHash, string role, string? fullName, string? specialty)
        {
            var newId = _db.ExecuteScalarSP("usp_tblUsers_Create",
                new SqlParameter("@Email", email),
                new SqlParameter("@Password", passwordHash),
                new SqlParameter("@Role", role),
                new SqlParameter("@FullName", (object?)fullName ?? DBNull.Value),
                new SqlParameter("@Specialty", (object?)specialty ?? DBNull.Value));

            return newId == null || newId == DBNull.Value ? 0 : Convert.ToInt32(newId);
        }

        private static string NormalizeRole(string? role)
        {
            var match = Roles.FirstOrDefault(r => r.Equals(role?.Trim(), StringComparison.OrdinalIgnoreCase));
            return match ?? throw new ValidationException("Role must be Admin, Staff, Doctor or Nurse.", "Role");
        }
    }
}
