using System.Text.RegularExpressions;
using Model;

namespace BusinessLogic;

/// <summary>
/// Input rules for patient records, shared by PatientService and PatientController
/// (required fields, invalid input). Duplicate detection is done by the database.
/// Names and contact numbers follow <see cref="InputRules"/>; Validate also trims them.
/// </summary>
public static class PatientValidator
{
    private static readonly Regex EmailPattern =
        new(@"^[^@\s]+@[^@\s]+\.[^@\s]+$", RegexOptions.Compiled);

    public static void Validate(Patient p)
    {
        if (p == null) throw new ValidationException("Patient details are required.");

        // A patient admitted as "Unknown" (for example unconscious) has no real name yet.
        // The name is completed later, on the same record.
        if (!p.IsUnknownPatient)
        {
            p.FirstName = InputRules.RequirePersonName(p.FirstName, "First name");
            p.LastName = InputRules.RequirePersonName(p.LastName, "Last name");
        }

        if (p.DateOfBirth.HasValue)
        {
            if (p.DateOfBirth.Value.Date > DateTime.Today)
                throw new ValidationException("Date of birth cannot be in the future.", "Date of birth");
            if (p.DateOfBirth.Value.Date < DateTime.Today.AddYears(-150))
                throw new ValidationException("Date of birth is not valid.", "Date of birth");
        }

        if (!string.IsNullOrWhiteSpace(p.Gender) && p.Gender.Trim().Length > 20)
            throw new ValidationException("Gender must be 20 characters or fewer.", "Gender");

        p.ContactNumber = string.IsNullOrWhiteSpace(p.ContactNumber)
            ? null
            : InputRules.RequireContactNumber(p.ContactNumber, "Contact number");

        if (!string.IsNullOrWhiteSpace(p.Email))
        {
            var e = p.Email.Trim();
            if (e.Length > 200 || !EmailPattern.IsMatch(e))
                throw new ValidationException("Email address is not valid.", "Email");
        }

        if (!string.IsNullOrWhiteSpace(p.Address) && p.Address.Trim().Length > 400)
            throw new ValidationException("Address must be 400 characters or fewer.", "Address");
    }
}
