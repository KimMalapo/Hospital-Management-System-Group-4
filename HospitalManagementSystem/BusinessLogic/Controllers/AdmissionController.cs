using System.Data;
using BusinessLogic.Repositories;
using Model;

namespace BusinessLogic.Controllers;

public class AdmissionController : ServiceBase
{
    private readonly AdmissionRepository _repository;
    private readonly LookupService _lookups;

    public AdmissionController(string connectionString) : base(connectionString)
    {
        _repository = new AdmissionRepository(connectionString);
        _lookups = new LookupService(connectionString);
    }

    // ---------- Admit ----------

    public Admission Admit(Admission request)
    {
        if (request == null)
            throw new ValidationException("Admission details are required.");
        if (request.PatientID <= 0)
            throw new ValidationException("Select a patient to admit.", "Patient");

        request.RoomNo = RequireText(request.RoomNo, "Room", 20);
        request.BedNo = OptionalText(request.BedNo, "Bed", 20);
        request.DepartmentCode = RequireText(request.DepartmentCode, "Department", 50);
        request.Symptoms = RequireText(request.Symptoms, "Symptoms", 1000);
        request.Diagnosis = RequireText(request.Diagnosis, "Diagnosis", 1000);
        request.DiagnosisCode = OptionalText(request.DiagnosisCode, "Diagnosis code", 50);
        request.AttendingPhysician = RequireText(request.AttendingPhysician, "Attending physician", 200);
        request.DoctorSpecialty = OptionalText(request.DoctorSpecialty, "Doctor specialty", 100);
        request.AppointedNurse = OptionalText(request.AppointedNurse, "Appointed nurse", 200);
        request.CompanionName = OptionalText(request.CompanionName, "Companion name", 200);
        request.CompanionRelation = OptionalText(request.CompanionRelation, "Companion relation", 50);
        request.CompanionRelationOther = OptionalText(request.CompanionRelationOther, "Companion relation details", 100);
        request.CompanionContact = OptionalText(request.CompanionContact, "Companion contact", 50);
        request.Reason = OptionalText(request.Reason, "Reason for admission", 500);

        if (string.Equals(request.CompanionRelation, "Other", StringComparison.OrdinalIgnoreCase) &&
            string.IsNullOrWhiteSpace(request.CompanionRelationOther))
        {
            throw new ValidationException("Specify the companion's relationship.", "Companion relation");
        }

        if (request.AdmitDate.HasValue && request.AdmitDate.Value > DateTime.Now.AddMinutes(5))
            throw new ValidationException("The admit date cannot be in the future.", "Admit date");

        Permissions.RequireLogin();

        return Run("AdmissionController.Admit", () =>
        {
            RequireActiveDepartment(request.DepartmentCode!);

            var admissionId = _repository.Admit(request, CurrentUser.EmailOrSystem);
            if (admissionId <= 0)
                throw new ValidationException("The admission could not be saved.");

            return GetById(admissionId)
                ?? throw new ValidationException("The admission was saved but could not be loaded.");
        });
    }

    private void RequireActiveDepartment(string code)
    {
        var item = _lookups.GetAll("DepartmentTypes").Find(i =>
            i.Code != null && i.Code.Equals(code, StringComparison.OrdinalIgnoreCase));

        if (item == null || item.IsDeleted ||
            !string.Equals(item.Status, "Active", StringComparison.OrdinalIgnoreCase))
        {
            throw new ValidationException($"Department '{code}' does not exist or is not active.", "Department");
        }
    }

    // ---------- Read ----------

    public DataTable GetActive() =>
        Run("AdmissionController.GetActive", () => _repository.GetActive());

    public DataTable Search(string? term) =>
        Run("AdmissionController.Search", () => _repository.Search(term));

    public Admission? GetById(int admissionId)
    {
        if (admissionId <= 0) return null;
        return Run("AdmissionController.GetById", () => _repository.GetById(admissionId));
    }

    public DataTable GetByPatient(int patientId) =>
        Run("AdmissionController.GetByPatient", () => _repository.GetByPatient(patientId));

    public List<ClinicalStaff> GetDoctors(string? specialty = null) =>
        Run("AdmissionController.GetDoctors", () => _repository.GetClinicalStaff("Doctor", specialty));

    public List<ClinicalStaff> GetNurses() =>
        Run("AdmissionController.GetNurses", () => _repository.GetClinicalStaff("Nurse", null));

    public List<string> GetDoctorSpecialties() =>
        Run("AdmissionController.GetDoctorSpecialties", () => _repository.GetDoctorSpecialties());

    public List<RoomBedAssignment> GetRoomBedOccupancy(string roomNo)
    {
        var room = RequireText(roomNo, "Room", 20);
        return Run("AdmissionController.GetRoomBedOccupancy", () => _repository.GetActiveBedsByRoom(room));
    }

    // ---------- Room Transfer ----------

    public int TransferRoom(int admissionId, string toRoomNo, string? toBedNo, string? reason)
    {
        if (admissionId <= 0)
            throw new ValidationException("Select an active admission to transfer.", "Admission");
        var destinationRoom = RequireText(toRoomNo, "Destination room", 20);
        var destinationBed = OptionalText(toBedNo, "Destination bed", 20);
        var transferReason = RequireText(reason, "Transfer reason", 500);

        Permissions.RequireLogin();

        return Run("AdmissionController.TransferRoom", () =>
            _repository.TransferRoom(admissionId, destinationRoom, destinationBed, transferReason, CurrentUser.EmailOrSystem));
    }

    public List<RoomTransfer> GetTransfersByAdmission(int admissionId) =>
        admissionId <= 0
            ? new List<RoomTransfer>()
            : Run("AdmissionController.GetTransfersByAdmission", () => _repository.GetTransfersByAdmission(admissionId));

    public List<RoomTransfer> GetTransfersByPatient(int patientId) =>
        patientId <= 0
            ? new List<RoomTransfer>()
            : Run("AdmissionController.GetTransfersByPatient", () => _repository.GetTransfersByPatient(patientId));

    // ---------- Cancel ----------

    public void Cancel(int admissionId)
    {
        if (admissionId <= 0)
            throw new ValidationException("Select an admission to cancel.", "Admission");
        Permissions.RequireLogin();

        RunVoid("AdmissionController.Cancel", () =>
            _repository.Cancel(admissionId, CurrentUser.EmailOrSystem));
    }

    // ---------- Discharge & Payment Agreement ----------

    public DischargeAgreement SaveDischargeAgreement(DischargeAgreement agreement)
    {
        if (agreement == null)
            throw new ValidationException("Agreement details are required.");
        if (agreement.AdmissionID <= 0)
            throw new ValidationException("Select an admission first.", "Admission");
        if (agreement.BillID <= 0)
            throw new ValidationException("A generated bill is required before creating an agreement.", "Bill");

        agreement.RemainingBalance = RequireMoney(agreement.RemainingBalance, "Remaining balance");
        agreement.GuarantorName = RequireText(agreement.GuarantorName, "Guarantor name", 200);
        agreement.GuarantorRelation = OptionalText(agreement.GuarantorRelation, "Guarantor relation", 100);
        agreement.GuarantorContact = RequireText(agreement.GuarantorContact, "Guarantor contact", 50);
        agreement.Terms = OptionalText(agreement.Terms, "Agreement terms", 1000);

        if (agreement.PromisedPayDate.Date < DateTime.Today)
            throw new ValidationException("Promised payment date cannot be in the past.", "Promised payment date");

        Permissions.RequireLogin();
        agreement.SignedBy = CurrentUser.EmailOrSystem;

        return Run("AdmissionController.SaveDischargeAgreement", () =>
        {
            var id = _repository.CreateDischargeAgreement(agreement);
            agreement.AgreementID = id;
            agreement.CreatedAt = DateTime.Now;
            return agreement;
        });
    }

    public DischargeAgreement? GetDischargeAgreement(int admissionId) =>
        admissionId <= 0
            ? null
            : Run("AdmissionController.GetDischargeAgreement", () => _repository.GetDischargeAgreementByAdmission(admissionId));

    public DischargeCheck CheckDischarge(int admissionId)
    {
        if (admissionId <= 0)
            return new DischargeCheck(false, "Select an admission first.");

        return Run("AdmissionController.CheckDischarge", () =>
        {
            var admission = GetById(admissionId);
            if (admission == null)
                return new DischargeCheck(false, "Admission not found.");
            if (admission.Status != AdmissionStatus.Admitted)
                return new DischargeCheck(false, $"This admission is already {admission.Status.ToLowerInvariant()}.");

            var billTable = _repository.GetBillByAdmission(admissionId);
            if (billTable.Rows.Count == 0)
                return new DischargeCheck(false, "No bill has been generated yet. Generate the bill first.");

            var bill = Mappers.ToBill(billTable.Rows[0]);
            if (bill.Status == BillStatus.Voided)
                return new DischargeCheck(false, "The bill was voided. Generate a new bill first.");

            if (bill.Status != BillStatus.Paid || bill.Balance > 0)
            {
                var agreement = _repository.GetDischargeAgreementByAdmission(admissionId);
                if (agreement == null)
                    return new DischargeCheck(false, $"A balance of {bill.Balance:N2} is still unpaid. Settle the bill or record a promissory agreement first.");

                return new DischargeCheck(true, $"Ready for discharge (Promissory agreement recorded for ₱{bill.Balance:N2}).");
            }

            return new DischargeCheck(true, "Ready for discharge.");
        });
    }

    public void Discharge(int admissionId, string? summary)
    {
        var note = OptionalText(summary, "Discharge summary", 1000);
        Permissions.RequireLogin();

        var check = CheckDischarge(admissionId);
        if (!check.CanDischarge)
            throw new ValidationException(check.Message, "Discharge");

        RunVoid("AdmissionController.Discharge", () =>
            _repository.Discharge(admissionId, note, CurrentUser.EmailOrSystem));
    }

    public DischargeRecord GetDischargeRecord(int admissionId)
    {
        var admission = GetById(admissionId)
            ?? throw new ValidationException("Admission not found.", "Admission");
        if (admission.Status != AdmissionStatus.Discharged)
            throw new ValidationException("The final record is available after the patient is discharged.", "Admission");

        return Run("AdmissionController.GetDischargeRecord", () =>
        {
            var record = new DischargeRecord { Admission = admission };

            var billTable = _repository.GetBillByAdmission(admissionId);
            if (billTable.Rows.Count > 0)
            {
                record.Bill = Mappers.ToBill(billTable.Rows[0]);
                record.Payments = _repository.GetPaymentsByBill(record.Bill.BillID);
            }

            record.Charges = _repository.GetChargesByAdmission(admissionId, includeVoided: false);
            return record;
        });
    }

    // ---------- Medical Certificates ----------

    public MedicalCertificate IssueMedicalCertificate(MedicalCertificate cert)
    {
        if (cert == null)
            throw new ValidationException("Medical certificate details are required.");
        if (cert.AdmissionID <= 0)
            throw new ValidationException("Select an admission first.", "Admission");
        if (cert.PatientID <= 0)
            throw new ValidationException("Patient is required.", "Patient");

        cert.Diagnosis = RequireText(cert.Diagnosis, "Diagnosis", 1000);
        cert.DoctorName = RequireText(cert.DoctorName, "Doctor name", 200);
        cert.DoctorSpecialty = OptionalText(cert.DoctorSpecialty, "Doctor specialty", 100);
        cert.Recommendations = OptionalText(cert.Recommendations, "Recommendations", 1000);
        cert.Purpose = OptionalText(cert.Purpose, "Purpose", 300);

        if (cert.RestDays.HasValue && (cert.RestDays.Value < 0 || cert.RestDays.Value > 365))
            throw new ValidationException("Recommended rest days must be between 0 and 365.", "Rest days");

        Permissions.RequireLogin();
        cert.IssuedBy = CurrentUser.EmailOrSystem;

        return Run("AdmissionController.IssueMedicalCertificate", () =>
        {
            var id = _repository.CreateMedicalCertificate(cert);
            return _repository.GetMedicalCertificateById(id)
                ?? throw new ValidationException("Medical certificate was saved but could not be loaded.");
        });
    }

    public MedicalCertificate? GetMedicalCertificateById(int certificateId) =>
        certificateId <= 0
            ? null
            : Run("AdmissionController.GetMedicalCertificateById", () => _repository.GetMedicalCertificateById(certificateId));

    public List<MedicalCertificate> GetMedicalCertificatesByPatient(int patientId) =>
        patientId <= 0
            ? new List<MedicalCertificate>()
            : Run("AdmissionController.GetMedicalCertificatesByPatient", () => _repository.GetMedicalCertificatesByPatient(patientId));
}