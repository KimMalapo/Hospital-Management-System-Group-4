using System.Data;
using BusinessLogic.Repositories;
using Microsoft.Data.SqlClient;
using Model;

namespace BusinessLogic.Controllers;

public class PatientController
{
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

    /// <summary>
    /// Fills in the real details of a patient who was admitted as "Unknown" (for example unconscious).
    /// It is the same record with the same PatientID, so the admission, charges and bill stay linked.
    /// The real first and last name are required here.
    /// </summary>
    public int CompleteUnknownPatient(Patient p)
    {
        if (p == null)
            throw new ValidationException("Patient details are required.");
        p.IsUnknownPatient = false;
        return Update(p);
    }

    public int Delete(int id) => _repository.Delete(id);

    public int Restore(int id) => _repository.Restore(id);

    public static void NormalizeAndValidate(Patient p)
    {
        if (p == null)
            throw new ValidationException("Patient details are required.");

        // Emergency / unconscious patient: the name can come later, so give the record a placeholder.
        if (p.IsUnknownPatient)
        {
            if (string.IsNullOrWhiteSpace(p.FirstName))
                p.FirstName = "Unknown";
            if (string.IsNullOrWhiteSpace(p.LastName))
                p.LastName = $"Patient-{DateTime.Now:yyyyMMddHHmmss}";
            if (string.IsNullOrWhiteSpace(p.Gender))
                p.Gender = "Unknown";
        }

        // One set of rules for both kinds of patient (see PatientValidator and InputRules).
        PatientValidator.Validate(p);
    }
}
