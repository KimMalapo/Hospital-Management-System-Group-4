using System.Data;
using BusinessLogic.Repositories;
using Model;

namespace BusinessLogic;

/// <summary>
/// The doctors on an admission. The attending doctor is chosen when the patient is admitted; a specialist
/// (for example a neurologist or gynecologist) can be added later from the doctor list.
/// </summary>
public class CareTeamService : ServiceBase
{
    private readonly AdmissionRepository _admissions;

    public CareTeamService(string connectionString) : base(connectionString)
    {
        _admissions = new AdmissionRepository(connectionString);
    }

    /// <summary>Adds a specialist to an active admission. Returns the new AdmissionDoctorID.</summary>
    public int AddSpecialist(int admissionId, int doctorUserId, string? reason)
    {
        if (admissionId <= 0)
            throw new ValidationException("Select an admission first.", "Admission");
        if (doctorUserId <= 0)
            throw new ValidationException("Select a doctor from the list.", "Doctor");
        var why = OptionalText(reason, "Reason", 300);
        Permissions.RequireLogin();

        return Run("CareTeamService.AddSpecialist", () =>
        {
            var doctor = _admissions.GetClinicalStaff("Doctor", null)
                .FirstOrDefault(d => d.UserID == doctorUserId)
                ?? throw new ValidationException("Select a doctor from the list.", "Doctor");

            var dt = Db.QuerySP("usp_tblAdmissionDoctors_Add",
                P("@AdmissionID", admissionId),
                P("@DoctorUserID", doctor.UserID),
                P("@DoctorName", doctor.FullName),
                P("@Specialty", doctor.Specialty),
                P("@Reason", why),
                P("@AssignedBy", CurrentUser.EmailOrSystem));

            return dt.Rows.Count == 0 ? 0 : RowReader.Int(dt.Rows[0], "AdmissionDoctorID");
        });
    }

    /// <summary>Removes a specialist from the admission. The attending doctor (id 0) cannot be removed here.</summary>
    public void RemoveSpecialist(int admissionDoctorId)
    {
        if (admissionDoctorId <= 0)
            throw new ValidationException("Select a specialist to remove. The attending doctor cannot be removed here.", "Doctor");
        Permissions.RequireLogin();

        RunVoid("CareTeamService.RemoveSpecialist", () =>
            Db.ExecuteSP("usp_tblAdmissionDoctors_Remove", P("@AdmissionDoctorID", admissionDoctorId)));
    }

    /// <summary>The attending doctor first, then the specialists.</summary>
    public List<CareTeamDoctor> GetByAdmission(int admissionId)
    {
        if (admissionId <= 0) return new List<CareTeamDoctor>();
        Permissions.RequireLogin();
        return Run("CareTeamService.GetByAdmission", () =>
            Map(Db.QuerySP("usp_tblAdmissionDoctors_GetByAdmission", P("@AdmissionID", admissionId))));
    }

    internal static List<CareTeamDoctor> Map(DataTable dt) =>
        dt.AsEnumerable().Select(r => new CareTeamDoctor
        {
            AdmissionDoctorID = RowReader.Int(r, "AdmissionDoctorID"),
            AdmissionID = RowReader.Int(r, "AdmissionID"),
            DoctorUserID = RowReader.Int(r, "DoctorUserID"),
            DoctorName = RowReader.Str(r, "DoctorName") ?? string.Empty,
            Specialty = RowReader.Str(r, "Specialty"),
            DoctorRole = RowReader.Str(r, "DoctorRole") ?? "Specialist",
            Reason = RowReader.Str(r, "Reason"),
            AssignedAt = RowReader.Date(r, "AssignedAt") ?? DateTime.Now
        }).ToList();
}
