using System.Data;
using BusinessLogic.Repositories;
using Model;

namespace BusinessLogic;

/// <summary>
/// The patient's medical record: every stay with its symptoms, diagnosis, doctor and nurse, room transfers,
/// services and medicines, bill, payments, agreement and certificates. It is read-only and built from the data
/// the other services already save, so nothing is typed twice.
/// Use it when a patient is admitted again (the earlier history is there) and when a record is requested.
/// </summary>
public class MedicalRecordService : ServiceBase
{
    private readonly AdmissionRepository _admissions;
    private readonly PatientRepository _patients;

    public MedicalRecordService(string connectionString) : base(connectionString)
    {
        _admissions = new AdmissionRepository(connectionString);
        _patients = new PatientRepository(connectionString);
    }

    /// <summary>The full record of a patient, newest stay first. Cancelled admissions are left out.</summary>
    public PatientMedicalRecord GetPatientRecord(int patientId)
    {
        if (patientId <= 0)
            throw new ValidationException("Select a patient first.", "Patient");
        Permissions.RequireLogin();

        return Run("MedicalRecordService.GetPatientRecord", () =>
        {
            var patient = _patients.GetById(patientId)
                ?? throw new ValidationException("Patient not found.", "Patient");

            var record = new PatientMedicalRecord { Patient = patient, GeneratedAt = DateTime.Now };
            var certificates = _admissions.GetMedicalCertificatesByPatient(patientId);

            foreach (DataRow row in _admissions.GetByPatient(patientId).Rows)
            {
                var admissionId = RowReader.Int(row, "AdmissionID");
                var admission = _admissions.GetById(admissionId);
                if (admission == null || admission.Status == AdmissionStatus.Cancelled)
                    continue;

                var stay = new AdmissionHistory { Admission = admission };

                var billTable = _admissions.GetBillByAdmission(admissionId);
                if (billTable.Rows.Count > 0)
                {
                    stay.Bill = Mappers.ToBill(billTable.Rows[0]);
                    stay.Payments = _admissions.GetPaymentsByBill(stay.Bill.BillID);
                }

                stay.Charges = _admissions.GetChargesByAdmission(admissionId, includeVoided: false);
                stay.Transfers = _admissions.GetTransfersByAdmission(admissionId);
                stay.Agreement = _admissions.GetDischargeAgreementByAdmission(admissionId);
                stay.Certificates = certificates.Where(c => c.AdmissionID == admissionId).ToList();
                stay.Medications = MedicationService.Map(
                    Db.QuerySP("usp_tblMedications_GetByAdmission", P("@AdmissionID", admissionId)));
                stay.Doctors = CareTeamService.Map(
                    Db.QuerySP("usp_tblAdmissionDoctors_GetByAdmission", P("@AdmissionID", admissionId)));

                record.Admissions.Add(stay);
            }

            record.Admissions = record.Admissions
                .OrderByDescending(a => a.Admission.AdmitDate)
                .ToList();
            return record;
        });
    }
}
