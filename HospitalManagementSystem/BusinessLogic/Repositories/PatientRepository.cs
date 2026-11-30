using System.Data;
using Microsoft.Data.SqlClient;
using Model;

namespace BusinessLogic.Repositories;

public class PatientRepository
{
    private readonly DbExecutor _db;

    public PatientRepository(string connectionString)
    {
        _db = new DbExecutor(connectionString);
    }

    public DataTable GetAll() => _db.QuerySP("usp_tblPatients_GetAll");

    public DataTable Search(string term) =>
        _db.QuerySP("usp_tblPatients_Search", new SqlParameter("@SearchTerm", term ?? ""));

    public DataTable GetDeleted(string term) =>
        _db.QuerySP("usp_tblPatients_GetDeleted", new SqlParameter("@SearchTerm", term ?? ""));

    public Patient? GetById(int id)
    {
        var dt = _db.QuerySP("usp_tblPatients_GetById", new SqlParameter("@PatientID", id));
        return dt.Rows.Count == 0 ? null : MapPatient(dt.Rows[0]);
    }

    public int Create(Patient p)
    {
        var result = _db.ExecuteScalarSP("usp_tblPatients_Create", BuildParameters(p));
        return result == null ? 0 : Convert.ToInt32(result);
    }

    public int Update(Patient p)
    {
        var parameters = BuildParameters(p)
            .Prepend(new SqlParameter("@PatientID", p.PatientID))
            .ToArray();
        var dt = _db.QuerySP("usp_tblPatients_Update", parameters);
        return dt.Rows.Count > 0 ? Convert.ToInt32(dt.Rows[0]["AffectedRows"]) : 0;
    }

    public int Delete(int id)
    {
        var dt = _db.QuerySP("usp_tblPatients_Delete", new SqlParameter("@PatientID", id));
        return dt.Rows.Count > 0 ? Convert.ToInt32(dt.Rows[0]["AffectedRows"]) : 0;
    }

    public int Restore(int id)
    {
        var dt = _db.QuerySP("usp_tblPatients_Restore", new SqlParameter("@PatientID", id));
        return dt.Rows.Count > 0 ? Convert.ToInt32(dt.Rows[0]["AffectedRows"]) : 0;
    }

    private static SqlParameter[] BuildParameters(Patient p) => new[]
    {
        new SqlParameter("@FirstName", p.FirstName ?? (object)DBNull.Value),
        new SqlParameter("@LastName", p.LastName ?? (object)DBNull.Value),
        new SqlParameter("@DateOfBirth", p.DateOfBirth ?? (object)DBNull.Value),
        new SqlParameter("@Gender", p.Gender ?? (object)DBNull.Value),
        new SqlParameter("@ContactNumber", p.ContactNumber ?? (object)DBNull.Value),
        new SqlParameter("@Address", p.Address ?? (object)DBNull.Value),
        new SqlParameter("@Email", p.Email ?? (object)DBNull.Value),
        new SqlParameter("@IsUnknownPatient", p.IsUnknownPatient),
        new SqlParameter("@MiddleName", p.MiddleName ?? (object)DBNull.Value),
        new SqlParameter("@CivilStatus", p.CivilStatus ?? (object)DBNull.Value),
        new SqlParameter("@BloodType", p.BloodType ?? (object)DBNull.Value),
        new SqlParameter("@Allergies", p.Allergies ?? (object)DBNull.Value)
    };

    public static Patient MapPatient(DataRow row) => new()
    {
        PatientID = Convert.ToInt32(row["PatientID"]),
        FirstName = row["FirstName"] as string,
        LastName = row["LastName"] as string,
        DateOfBirth = row["DateOfBirth"] as DateTime?,
        Gender = row["Gender"] as string,
        ContactNumber = row["ContactNumber"] as string,
        Address = row["Address"] as string,
        Email = row["Email"] as string,
        IsUnknownPatient = row.Table.Columns.Contains("IsUnknownPatient") && row["IsUnknownPatient"] != DBNull.Value
            && Convert.ToBoolean(row["IsUnknownPatient"]),
        MiddleName = Text(row, "MiddleName"),
        CivilStatus = Text(row, "CivilStatus"),
        BloodType = Text(row, "BloodType"),
        Allergies = Text(row, "Allergies"),
        TempID = Text(row, "TempID"),
        IsActive = !row.Table.Columns.Contains("IsActive") || row["IsActive"] == DBNull.Value
            || Convert.ToBoolean(row["IsActive"])
    };

    // Optional columns: missing from older result sets, or NULL
    private static string? Text(DataRow row, string column) =>
        row.Table.Columns.Contains(column) && row[column] != DBNull.Value ? row[column] as string : null;
}
