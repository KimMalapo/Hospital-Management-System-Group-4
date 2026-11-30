using System.Data;
using BusinessLogic.Repositories;
using Model;

namespace BusinessLogic.Controllers;

public class AdmissionController : ServiceBase
{
    /// <summary>A promissory agreement must be paid within this many months.</summary>
    public const int MaxAgreementMonths = 3;

    private readonly AdmissionRepository _repository;
    private readonly PatientRepository _patients;
    private readonly BedService _beds;
    private readonly LookupService _lookups;

    public AdmissionController(string connectionString) : base(connectionString)
    {
        _repository = new AdmissionRepository(connectionString);
        _patients = new PatientRepository(connectionString);
        _beds = new BedService(connectionString);
        _lookups = new LookupService(connectionString);
    }

    // ---------- Admit ----------

    /// <summary>
    /// Admits a patient. Rules:
    /// a doctor or specialist and a nurse must be appointed from the lists (their IDs, not typed names);
    /// the bed must belong to the room and be free;
    /// symptoms and diagnosis are typed text;
    /// the department is optional;
    /// an unknown (unconscious) patient needs the name, relation and contact number of the person who brought them.
    /// </summary>
    public Admission Admit(Admission request)
    {
        if (request == null)
            throw new ValidationException("Admission details are required.");
        if (request.PatientID <= 0)
            throw new ValidationException("Select a patient to admit.", "Patient");

        request.RoomNo = RequireText(request.RoomNo, "Room", 20);
        request.BedNo = RequireText(request.BedNo, "Bed", 20);
        request.DepartmentCode = OptionalText(request.DepartmentCode, "Department", 50);
        request.Symptoms = RequireText(request.Symptoms, "Symptoms", 1000);
        request.Diagnosis = RequireText(request.Diagnosis, "Diagnosis", 1000);
        request.DiagnosisCode = OptionalText(request.DiagnosisCode, "Diagnosis code", 50);
        request.Reason = OptionalText(request.Reason, "Reason for admission", 500);

        if (request.DoctorUserID is not > 0)
            throw new ValidationException("Appoint a doctor or specialist from the list.", "Attending physician");
        if (request.NurseUserID is not > 0)
            throw new ValidationException("Appoint a nurse for this patient.", "Appointed nurse");

        // The person who brought the patient in (family, friend, or anyone else).
        request.CompanionName = InputRules.OptionalPersonName(request.CompanionName, "Companion name", 200);
        request.CompanionRelation = OptionalText(request.CompanionRelation, "Companion relation", 50);
        request.CompanionRelationOther = OptionalText(request.CompanionRelationOther, "Companion relation details", 100);
        request.CompanionContact = InputRules.OptionalContactNumber(request.CompanionContact, "Companion contact");

        if (request.CompanionName != null && request.CompanionRelation == null)
            throw new ValidationException("Choose how the companion is related to the patient.", "Companion relation");

        var relationIsOther = string.Equals(request.CompanionRelation, "Other", StringComparison.OrdinalIgnoreCase);
        if (relationIsOther && request.CompanionRelationOther == null)
            throw new ValidationException("Specify the companion's relationship.", "Companion relation");
        if (!relationIsOther)
            request.CompanionRelationOther = null;

        if (request.AdmitDate.HasValue && request.AdmitDate.Value > DateTime.Now.AddMinutes(5))
            throw new ValidationException("The admit date cannot be in the future.", "Admit date");

        Permissions.RequireLogin();

        return Run("AdmissionController.Admit", () =>
        {
            var patient = _patients.GetById(request.PatientID)
                ?? throw new ValidationException("The patient was not found.", "Patient");

            // A patient who cannot give information must at least have the person who brought them.
            if (patient.IsUnknownPatient)
            {
                if (request.CompanionName == null)
                    throw new ValidationException(
                        "This patient cannot give information. Enter the name of the person who brought the patient.",
                        "Companion name");
                if (request.CompanionRelation == null)
                    throw new ValidationException(
                        "Choose how the person who brought the patient is related to the patient.", "Companion relation");
                if (request.CompanionContact == null)
                    throw new ValidationException(
                        "Enter the contact number of the person who brought the patient.", "Companion contact");
            }

            if (request.DepartmentCode != null)
                RequireActiveDepartment(request.DepartmentCode);

            // Names come from the chosen staff records, so a typed or outdated name can never be saved.
            var doctor = _repository.GetClinicalStaff("Doctor").Find(s => s.UserID == request.DoctorUserID)
                ?? throw new ValidationException(
                    "The selected doctor was not found. Choose a doctor from the list.", "Attending physician");
            var nurse = _repository.GetClinicalStaff("Nurse").Find(s => s.UserID == request.NurseUserID)
                ?? throw new ValidationException(
                    "The selected nurse was not found. Choose a nurse from the list.", "Appointed nurse");

            request.AttendingPhysician = doctor.FullName;
            request.DoctorSpecialty = doctor.Specialty;
            request.AppointedNurse = nurse.FullName;

            request.BedNo = _beds.RequireAvailableBed(request.RoomNo, request.BedNo);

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

    /// <summary>Promissory agreements that passed their promised date and still have an unpaid balance (oldest first).</summary>
    public List<OverdueAgreement> GetOverdueAgreements() =>
        Run("AdmissionController.GetOverdueAgreements", () =>
        {
            Permissions.RequireLogin();
            return _repository.GetOverdueAgreements();
        });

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

    /// <summary>Doctors and specialists (for example Neurologist, Gynecologist) to choose from, optionally one specialty.</summary>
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

    /// <summary>Every bed of a room with its status and the patient in it (all roles can see this).</summary>
    public List<BedInfo> GetBeds(string roomNo) => _beds.GetBeds(roomNo);

    /// <summary>The beds of a room that are free now. Use this to fill the Bed dropdown.</summary>
    public List<BedInfo> GetAvailableBeds(string roomNo) => _beds.GetAvailableBeds(roomNo);

    // ---------- Room Transfer ----------

    /// <summary>
    /// Moves an admitted patient to another room and bed (for example to the ICU or an operating room when the
    /// condition gets worse). The old bed is freed, the new bed is taken, and the move is logged with the reason.
    /// </summary>
    public int TransferRoom(int admissionId, string toRoomNo, string? toBedNo, string? reason)
    {
        if (admissionId <= 0)
            throw new ValidationException("Select an active admission to transfer.", "Admission");
        var destinationRoom = RequireText(toRoomNo, "Destination room", 20);
        var destinationBed = RequireText(toBedNo, "Destination bed", 20);
        var transferReason = RequireText(reason, "Transfer reason", 500);

        Permissions.RequireLogin();

        return Run("AdmissionController.TransferRoom", () =>
        {
            var bed = _beds.RequireAvailableBed(destinationRoom, destinationBed);
            return _repository.TransferRoom(admissionId, destinationRoom, bed, transferReason, CurrentUser.EmailOrSystem);
        });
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

    /// <summary>The standard terms of the promissory agreement, used when no terms are typed.</summary>
    public static string DefaultAgreementTerms(decimal balance, DateTime promisedPayDate)
    {
        // English text with fixed number and date formats, whatever the language of the computer.
        var culture = System.Globalization.CultureInfo.InvariantCulture;
        var amount = balance.ToString("N2", culture);
        var due = promisedPayDate.ToString("MMMM d, yyyy", culture);

        return $"The guarantor promises to pay the remaining balance of PHP {amount} to the hospital in full " +
               $"on or before {due}, which is within {MaxAgreementMonths} months of the " +
               "patient's discharge. Every payment is recorded against the patient's bill and a receipt is issued. " +
               "By signing, the guarantor confirms that they have read and agreed to these terms.";
    }

    /// <summary>
    /// Saves a promissory agreement for a patient who is leaving with an unpaid balance.
    /// The balance is taken from the bill, not from what was typed. The promised date cannot be in the past
    /// or more than three months away. If no terms are typed, the standard terms are used.
    /// </summary>
    public DischargeAgreement SaveDischargeAgreement(DischargeAgreement agreement)
    {
        if (agreement == null)
            throw new ValidationException("Agreement details are required.");
        if (agreement.AdmissionID <= 0)
            throw new ValidationException("Select an admission first.", "Admission");

        agreement.GuarantorName = InputRules.RequirePersonName(agreement.GuarantorName, "Guarantor name", 200);
        agreement.GuarantorRelation = OptionalText(agreement.GuarantorRelation, "Guarantor relation", 100);
        agreement.GuarantorContact = InputRules.RequireContactNumber(agreement.GuarantorContact, "Guarantor contact");
        agreement.Terms = OptionalText(agreement.Terms, "Agreement terms", 1000);

        var today = DateTime.Today;
        var latest = today.AddMonths(MaxAgreementMonths);
        if (agreement.PromisedPayDate.Date < today)
            throw new ValidationException("Promised payment date cannot be in the past.", "Promised payment date");
        if (agreement.PromisedPayDate.Date > latest)
            throw new ValidationException(
                $"The promised payment date cannot be more than {MaxAgreementMonths} months away " +
                $"(the latest allowed date is {latest:MMM d, yyyy}).", "Promised payment date");

        Permissions.RequireLogin();
        agreement.SignedBy = CurrentUser.EmailOrSystem;

        return Run("AdmissionController.SaveDischargeAgreement", () =>
        {
            var admission = _repository.GetById(agreement.AdmissionID)
                ?? throw new ValidationException("Admission not found.", "Admission");
            if (admission.Status != AdmissionStatus.Admitted)
                throw new ValidationException(
                    "A promissory agreement can only be made while the patient is admitted.", "Admission");

            var billTable = _repository.GetBillByAdmission(agreement.AdmissionID);
            if (billTable.Rows.Count == 0)
                throw new ValidationException("Generate the bill before creating an agreement.", "Bill");

            var bill = Mappers.ToBill(billTable.Rows[0]);
            if (bill.Status == BillStatus.Voided)
                throw new ValidationException("The bill was voided. Generate a new bill first.", "Bill");
            if (bill.Balance <= 0)
                throw new ValidationException("The bill is already fully paid, so no agreement is needed.", "Remaining balance");

            agreement.BillID = bill.BillID;
            agreement.PatientID = admission.PatientID;
            agreement.RemainingBalance = bill.Balance;
            agreement.Terms ??= DefaultAgreementTerms(bill.Balance, agreement.PromisedPayDate);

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

                // Charges added after the agreement was signed are not covered by it.
                if (bill.Balance > agreement.RemainingBalance)
                    return new DischargeCheck(false,
                        $"The balance is now {bill.Balance:N2}, more than the {agreement.RemainingBalance:N2} in the signed agreement. Record a new agreement first.");

                return new DischargeCheck(true,
                    $"Ready for discharge (promissory agreement recorded for ₱{bill.Balance:N2}, due {agreement.PromisedPayDate:MMM d, yyyy}).");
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

    /// <summary>
    /// The discharge form: the final record of the stay with the bill, charges and payments, plus the proof of
    /// payment (the latest receipt) or, for an unpaid balance, the promissory agreement.
    /// </summary>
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

                // The proof of payment is the receipt of the latest payment that was not voided.
                var posted = record.Payments.AsEnumerable()
                    .Where(r => string.Equals(RowReader.Str(r, "Status"), "Posted", StringComparison.OrdinalIgnoreCase))
                    .ToList();
                record.LastReceiptNo = posted.Count == 0 ? null : RowReader.Str(posted[^1], "ReceiptNo");
            }

            record.Agreement = _repository.GetDischargeAgreementByAdmission(admissionId);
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
