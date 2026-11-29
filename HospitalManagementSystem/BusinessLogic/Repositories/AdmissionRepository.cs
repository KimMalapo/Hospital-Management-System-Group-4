using System.Data;
using Microsoft.Data.SqlClient;
using Model;

namespace BusinessLogic.Repositories;

public class AdmissionRepository
{
    private readonly DbExecutor _db;

    public AdmissionRepository(string connectionString)
    {
        _db = new DbExecutor(connectionString);
    }

    public int Admit(Admission admission, string createdBy)
    {
        var dt = _db.QuerySP("usp_tblAdmissions_Admit",
            P("@PatientID", admission.PatientID),
            P("@RoomNo", admission.RoomNo),
            P("@BedNo", admission.BedNo),
            P("@DepartmentCode", admission.DepartmentCode),
            P("@DiagnosisCode", admission.DiagnosisCode),
            P("@Symptoms", admission.Symptoms),
            P("@Diagnosis", admission.Diagnosis),
            P("@DoctorUserID", admission.DoctorUserID),
            P("@AttendingPhysician", admission.AttendingPhysician),
            P("@DoctorSpecialty", admission.DoctorSpecialty),
            P("@NurseUserID", admission.NurseUserID),
            P("@AppointedNurse", admission.AppointedNurse),
            P("@CompanionName", admission.CompanionName),
            P("@CompanionRelation", admission.CompanionRelation),
            P("@CompanionRelationOther", admission.CompanionRelationOther),
            P("@CompanionContact", admission.CompanionContact),
            P("@Reason", admission.Reason),
            P("@AdmitDate", TimeConversion.ToUtc(admission.AdmitDate)),
            P("@CreatedBy", createdBy));

        return dt.Rows.Count == 0 ? 0 : RowReader.Int(dt.Rows[0], "AdmissionID");
    }

    public DataTable GetActive() => _db.QuerySP("usp_tblAdmissions_GetActive");

    public DataTable Search(string? term) =>
        _db.QuerySP("usp_tblAdmissions_Search", P("@SearchTerm", term?.Trim() ?? ""));

    public Admission? GetById(int admissionId)
    {
        var dt = _db.QuerySP("usp_tblAdmissions_GetById", P("@AdmissionID", admissionId));
        return dt.Rows.Count == 0 ? null : MapAdmission(dt.Rows[0]);
    }

    public DataTable GetByPatient(int patientId) =>
        _db.QuerySP("usp_tblAdmissions_GetByPatient", P("@PatientID", patientId));

    public void Cancel(int admissionId, string cancelledBy) =>
        _db.ExecuteSP("usp_tblAdmissions_Cancel",
            P("@AdmissionID", admissionId),
            P("@CancelledBy", cancelledBy));

    public void Discharge(int admissionId, string? summary, string dischargedBy) =>
        _db.ExecuteSP("usp_tblAdmissions_Discharge",
            P("@AdmissionID", admissionId),
            P("@DischargeSummary", summary),
            P("@DischargedBy", dischargedBy));

    public DataTable GetBillByAdmission(int admissionId) =>
        _db.QuerySP("usp_tblBills_GetByAdmission", P("@AdmissionID", admissionId));

    public DataTable GetPaymentsByBill(int billId) =>
        _db.QuerySP("usp_tblPayments_GetByBill", P("@BillID", billId));

    public DataTable GetChargesByAdmission(int admissionId, bool includeVoided = false) =>
        _db.QuerySP("usp_tblAdmissionCharges_GetByAdmission",
            P("@AdmissionID", admissionId),
            P("@IncludeVoided", includeVoided));

    public int TransferRoom(int admissionId, string toRoomNo, string? toBedNo, string? reason, string transferredBy)
    {
        var dt = _db.QuerySP("usp_tblAdmissions_TransferRoom",
            P("@AdmissionID", admissionId),
            P("@ToRoomNo", toRoomNo),
            P("@ToBedNo", toBedNo),
            P("@Reason", reason),
            P("@TransferredBy", transferredBy));

        return dt.Rows.Count == 0 ? 0 : RowReader.Int(dt.Rows[0], "TransferID");
    }

    public List<RoomTransfer> GetTransfersByAdmission(int admissionId)
    {
        var dt = _db.QuerySP("usp_tblRoomTransfers_GetByAdmission", P("@AdmissionID", admissionId));
        return dt.AsEnumerable().Select(MapTransfer).ToList();
    }

    public List<RoomTransfer> GetTransfersByPatient(int patientId)
    {
        var dt = _db.QuerySP("usp_tblRoomTransfers_GetByPatient", P("@PatientID", patientId));
        return dt.AsEnumerable().Select(MapTransfer).ToList();
    }

    public List<RoomBedAssignment> GetActiveBedsByRoom(string roomNo)
    {
        var dt = _db.QuerySP("usp_tblRoomAssignments_GetActiveByRoom", P("@RoomNo", roomNo));
        return dt.AsEnumerable().Select(r => new RoomBedAssignment
        {
            AssignmentID = RowReader.Int(r, "AssignmentID"),
            RoomNo = RowReader.Str(r, "RoomNo") ?? string.Empty,
            BedNo = RowReader.Str(r, "BedNo"),
            PatientID = RowReader.Int(r, "PatientID"),
            PatientName = RowReader.Str(r, "PatientName") ?? string.Empty,
            AdmissionID = RowReader.NullableInt(r, "AdmissionID"),
            AdmissionNo = RowReader.Str(r, "AdmissionNo"),
            AdmitDate = RowReader.Date(r, "AdmitDate") ?? DateTime.MinValue
        }).ToList();
    }

    public int CreateDischargeAgreement(DischargeAgreement agreement)
    {
        var dt = _db.QuerySP("usp_tblDischargeAgreements_Create",
            P("@AdmissionID", agreement.AdmissionID),
            P("@BillID", agreement.BillID),
            P("@PatientID", agreement.PatientID),
            P("@RemainingBalance", agreement.RemainingBalance),
            P("@PromisedPayDate", agreement.PromisedPayDate.Date),
            P("@GuarantorName", agreement.GuarantorName),
            P("@GuarantorRelation", agreement.GuarantorRelation),
            P("@GuarantorContact", agreement.GuarantorContact),
            P("@Terms", agreement.Terms),
            P("@SignedBy", agreement.SignedBy));

        return dt.Rows.Count == 0 ? 0 : RowReader.Int(dt.Rows[0], "AgreementID");
    }

    public DischargeAgreement? GetDischargeAgreementByAdmission(int admissionId)
    {
        var dt = _db.QuerySP("usp_tblDischargeAgreements_GetByAdmission", P("@AdmissionID", admissionId));
        if (dt.Rows.Count == 0) return null;
        var r = dt.Rows[0];
        return new DischargeAgreement
        {
            AgreementID = RowReader.Int(r, "AgreementID"),
            AdmissionID = RowReader.Int(r, "AdmissionID"),
            BillID = RowReader.Int(r, "BillID"),
            PatientID = RowReader.Int(r, "PatientID"),
            RemainingBalance = RowReader.Decimal(r, "RemainingBalance"),
            PromisedPayDate = RowReader.Date(r, "PromisedPayDate") ?? DateTime.Today,
            GuarantorName = RowReader.Str(r, "GuarantorName") ?? string.Empty,
            GuarantorRelation = RowReader.Str(r, "GuarantorRelation"),
            GuarantorContact = RowReader.Str(r, "GuarantorContact") ?? string.Empty,
            Terms = RowReader.Str(r, "Terms"),
            SignedBy = RowReader.Str(r, "SignedBy"),
            CreatedAt = RowReader.Date(r, "CreatedAt") ?? DateTime.Now
        };
    }

    public List<OverdueAgreement> GetOverdueAgreements(DateTime? asOf = null)
    {
        var dt = _db.QuerySP("usp_tblDischargeAgreements_GetOverdue",
            P("@AsOf", (asOf ?? DateTime.Today).Date));
        return dt.AsEnumerable().Select(r => new OverdueAgreement
        {
            AgreementID = RowReader.Int(r, "AgreementID"),
            AdmissionID = RowReader.Int(r, "AdmissionID"),
            AdmissionNo = RowReader.Str(r, "AdmissionNo"),
            PatientID = RowReader.Int(r, "PatientID"),
            PatientName = RowReader.Str(r, "PatientName") ?? string.Empty,
            BillID = RowReader.Int(r, "BillID"),
            PromisedBalance = RowReader.Decimal(r, "PromisedBalance"),
            CurrentBalance = RowReader.Decimal(r, "CurrentBalance"),
            PromisedPayDate = RowReader.Date(r, "PromisedPayDate") ?? DateTime.Today,
            DaysOverdue = RowReader.Int(r, "DaysOverdue"),
            GuarantorName = RowReader.Str(r, "GuarantorName") ?? string.Empty,
            GuarantorContact = RowReader.Str(r, "GuarantorContact") ?? string.Empty
        }).ToList();
    }

    public int CreateMedicalCertificate(MedicalCertificate cert)
    {
        var dt = _db.QuerySP("usp_tblMedicalCertificates_Create",
            P("@AdmissionID", cert.AdmissionID),
            P("@PatientID", cert.PatientID),
            P("@Diagnosis", cert.Diagnosis),
            P("@Recommendations", cert.Recommendations),
            P("@RestDays", cert.RestDays),
            P("@Purpose", cert.Purpose),
            P("@DoctorName", cert.DoctorName),
            P("@DoctorSpecialty", cert.DoctorSpecialty),
            P("@IssuedBy", cert.IssuedBy));

        return dt.Rows.Count == 0 ? 0 : RowReader.Int(dt.Rows[0], "CertificateID");
    }

    public MedicalCertificate? GetMedicalCertificateById(int certificateId)
    {
        var dt = _db.QuerySP("usp_tblMedicalCertificates_GetById", P("@CertificateID", certificateId));
        return dt.Rows.Count == 0 ? null : MapCertificate(dt.Rows[0]);
    }

    public List<MedicalCertificate> GetMedicalCertificatesByPatient(int patientId)
    {
        var dt = _db.QuerySP("usp_tblMedicalCertificates_GetByPatient", P("@PatientID", patientId));
        return dt.AsEnumerable().Select(MapCertificate).ToList();
    }

    public List<ClinicalStaff> GetClinicalStaff(string? role = null, string? specialty = null)
    {
        var dt = _db.QuerySP("usp_tblUsers_GetClinicalStaff",
            P("@Role", role),
            P("@Specialty", specialty));

        return dt.AsEnumerable().Select(r => new ClinicalStaff
        {
            UserID = RowReader.Int(r, "UserID"),
            FullName = RowReader.Str(r, "FullName") ?? string.Empty,
            Email = RowReader.Str(r, "Email") ?? string.Empty,
            Role = RowReader.Str(r, "Role") ?? string.Empty,
            Specialty = RowReader.Str(r, "Specialty")
        }).ToList();
    }

    public List<string> GetDoctorSpecialties()
    {
        var dt = _db.QuerySP("usp_tblUsers_GetDoctorSpecialties");
        return dt.AsEnumerable()
            .Select(r => RowReader.Str(r, "Specialty"))
            .Where(s => !string.IsNullOrWhiteSpace(s))
            .Cast<string>()
            .ToList();
    }

    private static SqlParameter P(string name, object? value) =>
        new(name, value ?? DBNull.Value);

    private static Admission MapAdmission(DataRow r) => new()
    {
        AdmissionID = RowReader.Int(r, "AdmissionID"),
        AdmissionNo = RowReader.Str(r, "AdmissionNo"),
        PatientID = RowReader.Int(r, "PatientID"),
        PatientName = RowReader.Str(r, "PatientName"),
        AssignmentID = RowReader.Int(r, "AssignmentID"),
        RoomNo = RowReader.Str(r, "RoomNo"),
        BedNo = RowReader.Str(r, "BedNo"),
        DepartmentCode = RowReader.Str(r, "DepartmentCode"),
        DiagnosisCode = RowReader.Str(r, "DiagnosisCode"),
        Symptoms = RowReader.Str(r, "Symptoms"),
        Diagnosis = RowReader.Str(r, "Diagnosis"),
        DoctorUserID = RowReader.NullableInt(r, "DoctorUserID"),
        AttendingPhysician = RowReader.Str(r, "AttendingPhysician"),
        DoctorSpecialty = RowReader.Str(r, "DoctorSpecialty"),
        NurseUserID = RowReader.NullableInt(r, "NurseUserID"),
        AppointedNurse = RowReader.Str(r, "AppointedNurse"),
        CompanionName = RowReader.Str(r, "CompanionName"),
        CompanionRelation = RowReader.Str(r, "CompanionRelation"),
        CompanionRelationOther = RowReader.Str(r, "CompanionRelationOther"),
        CompanionContact = RowReader.Str(r, "CompanionContact"),
        Reason = RowReader.Str(r, "Reason"),
        HasPaymentAgreement = r.Table.Columns.Contains("HasPaymentAgreement") && r["HasPaymentAgreement"] != DBNull.Value
            && Convert.ToBoolean(r["HasPaymentAgreement"]),
        Status = RowReader.Str(r, "Status") ?? AdmissionStatus.Admitted,
        AdmitDate = RowReader.Date(r, "AdmitDate"),
        DischargeDate = RowReader.Date(r, "DischargeDate"),
        DischargeSummary = RowReader.Str(r, "DischargeSummary"),
        CreatedBy = RowReader.Str(r, "CreatedBy")
    };

    private static RoomTransfer MapTransfer(DataRow r) => new()
    {
        TransferID = RowReader.Int(r, "TransferID"),
        AdmissionID = RowReader.Int(r, "AdmissionID"),
        AdmissionNo = r.Table.Columns.Contains("AdmissionNo") ? RowReader.Str(r, "AdmissionNo") : null,
        PatientID = RowReader.Int(r, "PatientID"),
        FromRoomNo = RowReader.Str(r, "FromRoomNo") ?? string.Empty,
        FromBedNo = RowReader.Str(r, "FromBedNo"),
        ToRoomNo = RowReader.Str(r, "ToRoomNo") ?? string.Empty,
        ToBedNo = RowReader.Str(r, "ToBedNo"),
        Reason = RowReader.Str(r, "Reason"),
        TransferredBy = RowReader.Str(r, "TransferredBy"),
        TransferDate = RowReader.Date(r, "TransferDate") ?? DateTime.Now
    };

    private static MedicalCertificate MapCertificate(DataRow r) => new()
    {
        CertificateID = RowReader.Int(r, "CertificateID"),
        CertificateNo = RowReader.Str(r, "CertificateNo"),
        AdmissionID = RowReader.Int(r, "AdmissionID"),
        AdmissionNo = r.Table.Columns.Contains("AdmissionNo") ? RowReader.Str(r, "AdmissionNo") : null,
        PatientID = RowReader.Int(r, "PatientID"),
        PatientName = r.Table.Columns.Contains("PatientName") ? RowReader.Str(r, "PatientName") : null,
        PatientDateOfBirth = r.Table.Columns.Contains("DateOfBirth") ? RowReader.Date(r, "DateOfBirth") : null,
        PatientGender = r.Table.Columns.Contains("Gender") ? RowReader.Str(r, "Gender") : null,
        PatientAddress = r.Table.Columns.Contains("Address") ? RowReader.Str(r, "Address") : null,
        Diagnosis = RowReader.Str(r, "Diagnosis") ?? string.Empty,
        Recommendations = RowReader.Str(r, "Recommendations"),
        RestDays = RowReader.NullableInt(r, "RestDays"),
        Purpose = RowReader.Str(r, "Purpose"),
        DoctorName = RowReader.Str(r, "DoctorName") ?? string.Empty,
        DoctorSpecialty = RowReader.Str(r, "DoctorSpecialty"),
        IssuedDate = RowReader.Date(r, "IssuedDate") ?? DateTime.Now,
        IssuedBy = RowReader.Str(r, "IssuedBy"),
        AdmitDate = r.Table.Columns.Contains("AdmitDate") ? RowReader.Date(r, "AdmitDate") : null,
        DischargeDate = r.Table.Columns.Contains("DischargeDate") ? RowReader.Date(r, "DischargeDate") : null
    };
}