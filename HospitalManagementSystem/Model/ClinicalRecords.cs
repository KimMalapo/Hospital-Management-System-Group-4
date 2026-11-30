using System.Data;

namespace Model;

public class ClinicalStaff
{
    public int UserID { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string Role { get; set; } = string.Empty;
    public string? Specialty { get; set; }
}

public class RoomBedAssignment
{
    public int AssignmentID { get; set; }
    public string RoomNo { get; set; } = string.Empty;
    public string? BedNo { get; set; }
    public int PatientID { get; set; }
    public string PatientName { get; set; } = string.Empty;
    public int? AdmissionID { get; set; }
    public string? AdmissionNo { get; set; }
    public DateTime AdmitDate { get; set; }
}

public class RoomTransfer
{
    public int TransferID { get; set; }
    public int AdmissionID { get; set; }
    public string? AdmissionNo { get; set; }
    public int PatientID { get; set; }
    public string FromRoomNo { get; set; } = string.Empty;
    public string? FromBedNo { get; set; }
    public string ToRoomNo { get; set; } = string.Empty;
    public string? ToBedNo { get; set; }
    public string? Reason { get; set; }
    public string? TransferredBy { get; set; }
    public DateTime TransferDate { get; set; }
}

public class DischargeAgreement
{
    public int AgreementID { get; set; }
    public int AdmissionID { get; set; }
    public int BillID { get; set; }
    public int PatientID { get; set; }
    public decimal RemainingBalance { get; set; }
    public DateTime PromisedPayDate { get; set; }
    public string GuarantorName { get; set; } = string.Empty;
    public string? GuarantorRelation { get; set; }
    public string GuarantorContact { get; set; } = string.Empty;
    public string? Terms { get; set; }
    public string? SignedBy { get; set; }
    public DateTime CreatedAt { get; set; }
}

/// <summary>A promissory agreement past its promised date with a balance still unpaid.</summary>
public class OverdueAgreement
{
    public int AgreementID { get; set; }
    public int AdmissionID { get; set; }
    public string? AdmissionNo { get; set; }
    public int PatientID { get; set; }
    public string PatientName { get; set; } = string.Empty;
    public int BillID { get; set; }
    public decimal PromisedBalance { get; set; }
    public decimal CurrentBalance { get; set; }
    public DateTime PromisedPayDate { get; set; }
    public int DaysOverdue { get; set; }
    public string GuarantorName { get; set; } = string.Empty;
    public string GuarantorContact { get; set; } = string.Empty;

    /// <summary>Whole days between the promised date and today (0 when not yet due).</summary>
    public static int CountDaysOverdue(DateTime promisedPayDate, DateTime today) =>
        Math.Max(0, (int)(today.Date - promisedPayDate.Date).TotalDays);
}

public class MedicalCertificate
{
    public int CertificateID { get; set; }
    public string? CertificateNo { get; set; }
    public int AdmissionID { get; set; }
    public string? AdmissionNo { get; set; }
    public int PatientID { get; set; }
    public string? PatientName { get; set; }
    public DateTime? PatientDateOfBirth { get; set; }
    public string? PatientGender { get; set; }
    public string? PatientAddress { get; set; }
    public string Diagnosis { get; set; } = string.Empty;
    public string? Recommendations { get; set; }
    public int? RestDays { get; set; }
    public string? Purpose { get; set; }
    public string DoctorName { get; set; } = string.Empty;
    public string? DoctorSpecialty { get; set; }
    public DateTime IssuedDate { get; set; }
    public string? IssuedBy { get; set; }
    public DateTime? AdmitDate { get; set; }
    public DateTime? DischargeDate { get; set; }
}

/// <summary>
/// One bed of a room. Every room automatically has one bed per unit of capacity (Bed-1, Bed-2, ...),
/// all Available until a patient is admitted into them.
/// </summary>
public class BedInfo
{
    public string RoomNo { get; set; } = string.Empty;
    public string BedNo { get; set; } = string.Empty;
    public bool IsOccupied { get; set; }
    public int? PatientID { get; set; }
    public string? PatientName { get; set; }
    public int? AdmissionID { get; set; }
    public string? AdmissionNo { get; set; }

    public string Status => IsOccupied ? "Occupied" : "Available";

    /// <summary>Text for a bed list, so a doctor, nurse or staff member sees who is in which bed.</summary>
    public string Display => IsOccupied ? $"{BedNo} - Occupied by {PatientName}" : $"{BedNo} - Available";

    public override string ToString() => BedNo;
}

/// <summary>A medicine given to a patient during an admission.</summary>
public class Medication
{
    public int MedicationID { get; set; }
    public int AdmissionID { get; set; }
    public int PatientID { get; set; }
    public string DrugName { get; set; } = string.Empty;
    public string Dosage { get; set; } = string.Empty;
    public string? Route { get; set; }
    public string Frequency { get; set; } = string.Empty;
    public DateTime StartDate { get; set; }
    public DateTime? EndDate { get; set; }
    public string? Instructions { get; set; }
    public int? PrescribedByUserID { get; set; }
    public string PrescribedBy { get; set; } = string.Empty;
    public string Status { get; set; } = "Active";
    public string? StoppedReason { get; set; }
    public DateTime? StoppedAt { get; set; }
    public DateTime CreatedAt { get; set; }

    public bool IsActive => Status == "Active";
}

/// <summary>A doctor on an admission: the attending doctor, or a specialist called in later.</summary>
public class CareTeamDoctor
{
    /// <summary>0 for the attending doctor (kept on the admission itself).</summary>
    public int AdmissionDoctorID { get; set; }
    public int AdmissionID { get; set; }
    public int DoctorUserID { get; set; }
    public string DoctorName { get; set; } = string.Empty;
    public string? Specialty { get; set; }
    public string DoctorRole { get; set; } = "Specialist";
    public string? Reason { get; set; }
    public DateTime AssignedAt { get; set; }

    public bool IsAttending => DoctorRole == "Attending";
}

/// <summary>One hospital stay inside a patient's medical record.</summary>
public class AdmissionHistory
{
    public Admission Admission { get; set; } = new();
    public Bill? Bill { get; set; }

    /// <summary>Services, medicines and supplies given during the stay (voided lines are left out).</summary>
    public DataTable Charges { get; set; } = new();

    public DataTable Payments { get; set; } = new();
    public List<RoomTransfer> Transfers { get; set; } = new();
    public DischargeAgreement? Agreement { get; set; }
    public List<MedicalCertificate> Certificates { get; set; } = new();
    public List<Medication> Medications { get; set; } = new();
    public List<CareTeamDoctor> Doctors { get; set; } = new();
}

/// <summary>
/// Everything the hospital has on a patient: details and every past stay (symptoms, diagnosis, doctor, nurse,
/// room transfers, services and medicines, bill, payments, agreement, certificates). Newest stay first.
/// Used when the patient comes back, and when the record is requested.
/// </summary>
public class PatientMedicalRecord
{
    public Patient Patient { get; set; } = new();
    public List<AdmissionHistory> Admissions { get; set; } = new();
    public DateTime GeneratedAt { get; set; }

    public bool HasPreviousAdmissions => Admissions.Count > 0;
    public AdmissionHistory? LatestAdmission => Admissions.FirstOrDefault();
}
