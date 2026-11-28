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