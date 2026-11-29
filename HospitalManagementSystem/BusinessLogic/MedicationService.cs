using System.Data;
using BusinessLogic.Repositories;
using Model;

namespace BusinessLogic;

/// <summary>Medicines given to a patient during an admission: add, stop, and list for the medical record.</summary>
public class MedicationService : ServiceBase
{
    private readonly AdmissionRepository _admissions;

    public MedicationService(string connectionString) : base(connectionString)
    {
        _admissions = new AdmissionRepository(connectionString);
    }

    /// <summary>Adds a medicine to an active admission. The prescribing doctor is picked from the doctor list.</summary>
    public int Add(Medication medication)
    {
        if (medication == null)
            throw new ValidationException("Medicine details are required.");
        if (medication.AdmissionID <= 0)
            throw new ValidationException("Select an admission first.", "Admission");

        var drug = RequireText(medication.DrugName, "Medicine", 200);
        var dosage = RequireText(medication.Dosage, "Dosage", 100);
        var frequency = RequireText(medication.Frequency, "Frequency", 100);
        var route = OptionalText(medication.Route, "Route", 50);
        var instructions = OptionalText(medication.Instructions, "Instructions", 500);

        var start = (medication.StartDate == default ? DateTime.Today : medication.StartDate).Date;
        if (medication.EndDate.HasValue && medication.EndDate.Value.Date < start)
            throw new ValidationException("The end date cannot be before the start date.", "End date");

        if (medication.PrescribedByUserID is not > 0)
            throw new ValidationException("Select the doctor who prescribed it.", "Doctor");

        Permissions.RequireLogin();

        return Run("MedicationService.Add", () =>
        {
            var doctor = _admissions.GetClinicalStaff("Doctor", null)
                .FirstOrDefault(d => d.UserID == medication.PrescribedByUserID)
                ?? throw new ValidationException("Select a doctor from the list.", "Doctor");

            var dt = Db.QuerySP("usp_tblMedications_Add",
                P("@AdmissionID", medication.AdmissionID),
                P("@DrugName", drug),
                P("@Dosage", dosage),
                P("@Route", route),
                P("@Frequency", frequency),
                P("@StartDate", start),
                P("@EndDate", medication.EndDate?.Date),
                P("@Instructions", instructions),
                P("@PrescribedByUserID", doctor.UserID),
                P("@PrescribedBy", doctor.FullName),
                P("@CreatedBy", CurrentUser.EmailOrSystem));

            return dt.Rows.Count == 0 ? 0 : RowReader.Int(dt.Rows[0], "MedicationID");
        });
    }

    /// <summary>Stops a medicine. A reason is required; the record stays in the history.</summary>
    public void Stop(int medicationId, string? reason)
    {
        if (medicationId <= 0)
            throw new ValidationException("Select a medicine first.", "Medicine");
        var why = RequireText(reason, "Reason", 300);
        Permissions.RequireLogin();

        RunVoid("MedicationService.Stop", () =>
            Db.ExecuteSP("usp_tblMedications_Stop", P("@MedicationID", medicationId), P("@Reason", why)));
    }

    public List<Medication> GetByAdmission(int admissionId)
    {
        if (admissionId <= 0) return new List<Medication>();
        Permissions.RequireLogin();
        return Run("MedicationService.GetByAdmission", () =>
            Map(Db.QuerySP("usp_tblMedications_GetByAdmission", P("@AdmissionID", admissionId))));
    }

    public List<Medication> GetByPatient(int patientId)
    {
        if (patientId <= 0) return new List<Medication>();
        Permissions.RequireLogin();
        return Run("MedicationService.GetByPatient", () =>
            Map(Db.QuerySP("usp_tblMedications_GetByPatient", P("@PatientID", patientId))));
    }

    internal static List<Medication> Map(DataTable dt) =>
        dt.AsEnumerable().Select(r => new Medication
        {
            MedicationID = RowReader.Int(r, "MedicationID"),
            AdmissionID = RowReader.Int(r, "AdmissionID"),
            PatientID = RowReader.Int(r, "PatientID"),
            DrugName = RowReader.Str(r, "DrugName") ?? string.Empty,
            Dosage = RowReader.Str(r, "Dosage") ?? string.Empty,
            Route = RowReader.Str(r, "Route"),
            Frequency = RowReader.Str(r, "Frequency") ?? string.Empty,
            StartDate = RowReader.Date(r, "StartDate") ?? DateTime.Today,
            EndDate = RowReader.Date(r, "EndDate"),
            Instructions = RowReader.Str(r, "Instructions"),
            PrescribedByUserID = RowReader.NullableInt(r, "PrescribedByUserID"),
            PrescribedBy = RowReader.Str(r, "PrescribedBy") ?? string.Empty,
            Status = RowReader.Str(r, "Status") ?? "Active",
            StoppedReason = RowReader.Str(r, "StoppedReason"),
            StoppedAt = RowReader.Date(r, "StoppedAt"),
            CreatedAt = RowReader.Date(r, "CreatedAt") ?? DateTime.Now
        }).ToList();
}
