using System.Data;
using System.Text.RegularExpressions;
using BusinessLogic.Repositories;
using Microsoft.Data.SqlClient;
using Model;

namespace BusinessLogic.Controllers;

public class PatientController
{
    private static readonly Regex EmailPattern =
        new(@"^[^@\s]+@[^@\s]+\.[^@\s]+$", RegexOptions.Compiled);

    private static readonly Regex PhonePattern =
        new(@"^[0-9+\-\s()]{7,30}$", RegexOptions.Compiled);

    private readonly PatientRepository _repository;

    public PatientController(string connectionString)
    {
        _repository = new PatientRepository(connectionString);
    }

    public DataTable GetAll() => _repository.GetAll();

    public DataTable GetPatients(string? searchTerm = null) =>
        string.IsNullOrWhiteSpace(searchTerm) ? _repository.GetAll() : _repository.Search(searchTerm.Trim());

    public Patient? GetById(int id) => _repository.GetById(id);

    public DataTable Search(string term) => _repository.Search(term);

    public DataTable GetDeleted(string? searchTerm = null) => _repository.GetDeleted(searchTerm ?? "");

    public int Create(Patient p)
    {
        NormalizeAndValidate(p);
        try
        {
            return _repository.Create(p);
        }
        catch (SqlException ex) when (ex.Number == 2627 || ex.Number == 2601)
        {
            throw new InvalidOperationException("Duplicate PatientID. A patient with this ID already exists.");
        }
    }

    public int Update(Patient p)
    {
        if (p.PatientID <= 0)
            throw new ValidationException("Select a valid patient record to update.", "PatientID");

        NormalizeAndValidate(p);
        return _repository.Update(p);
    }

    public int Delete(int id) => _repository.Delete(id);

    public int Restore(int id) => _repository.Restore(id);

    public static void NormalizeAndValidate(Patient p)
    {
        if (p == null)
            throw new ValidationException("Patient details are required.");

        if (p.IsUnknownPatient)
        {
            if (string.IsNullOrWhiteSpace(p.FirstName))
                p.FirstName = "Unknown";
            if (string.IsNullOrWhiteSpace(p.LastName))
                p.LastName = $"Patient-{DateTime.Now:yyyyMMddHHmmss}";
            if (string.IsNullOrWhiteSpace(p.Gender))
                p.Gender = "Unknown";
            return;
        }

        var first = p.FirstName?.Trim();
        var last = p.LastName?.Trim();

        if (string.IsNullOrEmpty(first))
            throw new ValidationException("First name is required.", "First name");
        if (string.IsNullOrEmpty(last))
            throw new ValidationException("Last name is required.", "Last name");
        if (first.Length > 100)
            throw new ValidationException("First name must be 100 characters or fewer.", "First name");
        if (last.Length > 100)
            throw new ValidationException("Last name must be 100 characters or fewer.", "Last name");

        if (p.DateOfBirth.HasValue)
        {
            if (p.DateOfBirth.Value.Date > DateTime.Today)
                throw new ValidationException("Date of birth cannot be in the future.", "Date of birth");
            if (p.DateOfBirth.Value.Date < DateTime.Today.AddYears(-150))
                throw new ValidationException("Date of birth is not valid.", "Date of birth");
        }

        if (!string.IsNullOrWhiteSpace(p.Gender) && p.Gender.Trim().Length > 20)
            throw new ValidationException("Gender must be 20 characters or fewer.", "Gender");

        if (!string.IsNullOrWhiteSpace(p.ContactNumber) && !PhonePattern.IsMatch(p.ContactNumber.Trim()))
            throw new ValidationException("Contact number can only contain digits, spaces, + - ( ) and must be 7 to 30 characters.", "Contact number");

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