namespace Model;

/// <summary>A patient's details.</summary>
public class Patient
{
    public int PatientID { get; set; }
    public string? FirstName { get; set; }
    public string? LastName { get; set; }
    public DateTime? DateOfBirth { get; set; }
    public string? Gender { get; set; }
    public string? ContactNumber { get; set; }
    public string? Address { get; set; }
    public string? Email { get; set; }
    public string? MiddleName { get; set; }
    public string? CivilStatus { get; set; }
    public string? BloodType { get; set; }
    public string? Allergies { get; set; }
    public bool IsUnknownPatient { get; set; }
    /// <summary>Temporary ID of an unknown patient (TMP-000123), set by the database. Null for identified patients.</summary>
    public string? TempID { get; set; }
    public DateTime? CreatedAt { get; set; }
    public bool IsActive { get; set; } = true;
}