using BusinessLogic;
using BusinessLogic.Controllers;
using Model;

namespace HospitalManagementSystem.Tests;

// None of these tests touch a database: every rule checked here fails (or passes) before any SQL runs.
// The connection string is never used.
public class InputRulesTests
{
    [Theory]
    [InlineData("09171234567", true)]
    [InlineData("  09171234567  ", true)]
    [InlineData("02812345678", true)]
    [InlineData("0917123456", false)]       // 10 digits
    [InlineData("091712345678", false)]     // 12 digits
    [InlineData("0917-123-4567", false)]
    [InlineData("+639171234567", false)]
    [InlineData("0917123456a", false)]
    [InlineData("", false)]
    [InlineData("   ", false)]
    public void Contact_number_is_exactly_11_digits(string value, bool valid)
    {
        Assert.Equal(valid, InputRules.IsValidContactNumber(value));
    }

    [Fact]
    public void Required_contact_number_explains_the_rule()
    {
        var ex = Assert.Throws<ValidationException>(() => InputRules.RequireContactNumber("0917", "Contact number"));
        Assert.Equal("Contact number", ex.Field);
        Assert.Contains("11", ex.Message);

        Assert.Equal("09171234567", InputRules.RequireContactNumber(" 09171234567 ", "Contact number"));
    }

    [Fact]
    public void Optional_contact_number_may_be_empty_but_never_wrong()
    {
        Assert.Null(InputRules.OptionalContactNumber("  ", "Contact"));
        Assert.Null(InputRules.OptionalContactNumber(null, "Contact"));
        Assert.Throws<ValidationException>(() => InputRules.OptionalContactNumber("123", "Contact"));
    }

    [Theory]
    [InlineData("Ana", true)]
    [InlineData("Ma. Cristina Dela Cruz-Reyes", true)]
    [InlineData("O'Brien", true)]
    [InlineData("Muñoz", true)]
    [InlineData("Jose Jr.", true)]
    [InlineData("Ana2", false)]
    [InlineData("123", false)]
    [InlineData("Ana_B", false)]
    [InlineData("Ana@", false)]
    [InlineData("-Ana", false)]
    [InlineData("", false)]
    [InlineData("   ", false)]
    public void Names_accept_letters_but_never_numbers(string value, bool valid)
    {
        Assert.Equal(valid, InputRules.IsValidPersonName(value));
    }

    [Fact]
    public void Required_name_reports_the_field_and_trims()
    {
        var ex = Assert.Throws<ValidationException>(() => InputRules.RequirePersonName("Ana 2", "First name"));
        Assert.Equal("First name", ex.Field);
        Assert.Contains("Numbers", ex.Message);

        Assert.Equal("Ana", InputRules.RequirePersonName("  Ana ", "First name"));
        Assert.Throws<ValidationException>(() => InputRules.RequirePersonName(new string('a', 101), "First name"));
    }
}

public class PatientRulesTests
{
    [Theory]
    [InlineData("Ana1", "Reyes", "First name")]
    [InlineData("Ana", "Re7yes", "Last name")]
    [InlineData("4na", "Reyes", "First name")]
    public void Numbers_in_a_patient_name_are_rejected(string first, string last, string field)
    {
        var ex = Assert.Throws<ValidationException>(() =>
            PatientValidator.Validate(new Patient { FirstName = first, LastName = last }));
        Assert.Equal(field, ex.Field);
    }

    [Theory]
    [InlineData("0917123456")]
    [InlineData("091712345678")]
    [InlineData("+63 917 123 4567")]
    public void Patient_contact_number_must_be_11_digits(string contact)
    {
        var ex = Assert.Throws<ValidationException>(() =>
            PatientValidator.Validate(new Patient { FirstName = "Ana", LastName = "Reyes", ContactNumber = contact }));
        Assert.Equal("Contact number", ex.Field);
    }

    [Fact]
    public void Validate_trims_the_values_it_accepts()
    {
        var p = new Patient { FirstName = " Ana ", LastName = " Reyes ", ContactNumber = " 09171234567 " };
        PatientValidator.Validate(p);
        Assert.Equal("Ana", p.FirstName);
        Assert.Equal("Reyes", p.LastName);
        Assert.Equal("09171234567", p.ContactNumber);
    }

    [Fact]
    public void An_unknown_patient_needs_no_name()
    {
        var p = new Patient { IsUnknownPatient = true };
        PatientController.NormalizeAndValidate(p);

        Assert.Equal("Unknown", p.FirstName);
        Assert.StartsWith("Patient-", p.LastName);
        Assert.Equal("Unknown", p.Gender);
    }

    [Fact]
    public void An_unknown_patient_still_cannot_have_a_wrong_contact_number()
    {
        var p = new Patient { IsUnknownPatient = true, ContactNumber = "123" };
        Assert.Throws<ValidationException>(() => PatientController.NormalizeAndValidate(p));
    }

    [Fact]
    public void Completing_an_unknown_patient_needs_the_real_name()
    {
        // The placeholder last name ("Patient-2026...") has digits, so it cannot be kept as a real name.
        var controller = new PatientController("Server=(localdb)\\none;Database=none;");
        var placeholder = new Patient
        {
            PatientID = 5, IsUnknownPatient = true, FirstName = "Unknown", LastName = "Patient-20261129101500"
        };

        var ex = Assert.Throws<ValidationException>(() => controller.CompleteUnknownPatient(placeholder));
        Assert.Equal("Last name", ex.Field);
        Assert.False(placeholder.IsUnknownPatient);
    }
}

public class BedLayoutTests
{
    [Fact]
    public void A_new_room_has_one_available_bed_per_capacity()
    {
        var beds = BedService.BuildBeds("101", 3, Array.Empty<RoomBedAssignment>());

        Assert.Equal(new[] { "Bed-1", "Bed-2", "Bed-3" }, beds.Select(b => b.BedNo));
        Assert.All(beds, b =>
        {
            Assert.False(b.IsOccupied);
            Assert.Equal("Available", b.Status);
            Assert.Equal("101", b.RoomNo);
        });
    }

    [Fact]
    public void A_room_always_has_at_least_one_bed()
    {
        Assert.Single(BedService.BuildBeds("101", 0, Array.Empty<RoomBedAssignment>()));
    }

    [Fact]
    public void An_occupied_bed_shows_which_patient_is_in_it()
    {
        var occupants = new[]
        {
            new RoomBedAssignment { RoomNo = "ICU-1", BedNo = "Bed-2", PatientID = 7, PatientName = "Reyes, Ana", AdmissionID = 12, AdmissionNo = "ADM-000012" }
        };

        var beds = BedService.BuildBeds("ICU-1", 3, occupants);

        Assert.False(beds[0].IsOccupied);
        Assert.True(beds[1].IsOccupied);
        Assert.Equal("Reyes, Ana", beds[1].PatientName);
        Assert.Equal("ADM-000012", beds[1].AdmissionNo);
        Assert.Contains("Occupied by Reyes, Ana", beds[1].Display);
        Assert.False(beds[2].IsOccupied);
    }

    [Fact]
    public void Bed_names_are_matched_without_regard_to_case_or_spaces()
    {
        var occupants = new[] { new RoomBedAssignment { BedNo = " bed-1 ", PatientID = 1, PatientName = "A" } };
        Assert.True(BedService.BuildBeds("101", 2, occupants)[0].IsOccupied);
    }

    [Fact]
    public void A_patient_admitted_before_beds_were_numbered_still_uses_up_a_bed()
    {
        var occupants = new[] { new RoomBedAssignment { BedNo = null, PatientID = 1, PatientName = "Old Record" } };

        var beds = BedService.BuildBeds("101", 2, occupants);

        Assert.Equal(1, beds.Count(b => b.IsOccupied));
        Assert.Equal(1, beds.Count(b => !b.IsOccupied));
    }
}

public class AdmitRulesTests : IDisposable
{
    private readonly AdmissionController _ctrl = new("Server=(localdb)\\none;Database=none;");

    public AdmitRulesTests() => CurrentUser.Clear();
    public void Dispose() => CurrentUser.Clear();

    private static Admission ValidRequest() => new()
    {
        PatientID = 1,
        RoomNo = "101",
        BedNo = "Bed-1",
        Symptoms = "Chest pain",
        Diagnosis = "Suspected angina",
        DoctorUserID = 10,
        NurseUserID = 20
    };

    private ValidationException Fails(Admission request) =>
        Assert.Throws<ValidationException>(() => _ctrl.Admit(request));

    [Fact]
    public void A_bed_is_required()
    {
        var r = ValidRequest(); r.BedNo = " ";
        Assert.Equal("Bed", Fails(r).Field);
    }

    [Fact]
    public void Symptoms_and_diagnosis_must_be_typed()
    {
        var r = ValidRequest(); r.Symptoms = "";
        Assert.Equal("Symptoms", Fails(r).Field);

        r = ValidRequest(); r.Diagnosis = "  ";
        Assert.Equal("Diagnosis", Fails(r).Field);
    }

    [Fact]
    public void A_doctor_must_be_appointed_from_the_list()
    {
        var r = ValidRequest(); r.DoctorUserID = null;
        Assert.Equal("Attending physician", Fails(r).Field);

        // A typed name alone is not enough.
        r = ValidRequest(); r.DoctorUserID = 0; r.AttendingPhysician = "Dr. Typed By Hand";
        Assert.Equal("Attending physician", Fails(r).Field);
    }

    [Fact]
    public void A_nurse_must_be_appointed()
    {
        var r = ValidRequest(); r.NurseUserID = null;
        Assert.Equal("Appointed nurse", Fails(r).Field);

        r = ValidRequest(); r.NurseUserID = 0;
        Assert.Equal("Appointed nurse", Fails(r).Field);
    }

    [Fact]
    public void The_department_is_optional()
    {
        // No department, and the request still gets past validation (it stops at the login check).
        var r = ValidRequest(); r.DepartmentCode = null;
        Assert.Throws<UnauthorizedAccessException>(() => _ctrl.Admit(r));
    }

    [Fact]
    public void A_companion_name_cannot_contain_numbers()
    {
        var r = ValidRequest(); r.CompanionName = "Ana 2"; r.CompanionRelation = "Friend";
        Assert.Equal("Companion name", Fails(r).Field);
    }

    [Fact]
    public void A_companion_contact_must_be_11_digits()
    {
        var r = ValidRequest();
        r.CompanionName = "Ana Cruz"; r.CompanionRelation = "Friend"; r.CompanionContact = "0917123";
        Assert.Equal("Companion contact", Fails(r).Field);
    }

    [Fact]
    public void A_companion_needs_a_relation_and_other_needs_details()
    {
        var r = ValidRequest(); r.CompanionName = "Ana Cruz";
        Assert.Equal("Companion relation", Fails(r).Field);

        r = ValidRequest(); r.CompanionName = "Ana Cruz"; r.CompanionRelation = "Other";
        Assert.Equal("Companion relation", Fails(r).Field);
    }

    [Fact]
    public void A_valid_request_is_refused_only_because_nobody_is_logged_in()
    {
        var r = ValidRequest();
        r.CompanionName = "Ana Cruz"; r.CompanionRelation = "Other"; r.CompanionRelationOther = "Neighbor";
        r.CompanionContact = "09171234567";
        Assert.Throws<UnauthorizedAccessException>(() => _ctrl.Admit(r));
    }

    [Fact]
    public void A_transfer_needs_a_destination_bed_and_a_reason()
    {
        var noBed = Assert.Throws<ValidationException>(() => _ctrl.TransferRoom(1, "ICU-1", " ", "Condition got worse"));
        Assert.Equal("Destination bed", noBed.Field);

        var noReason = Assert.Throws<ValidationException>(() => _ctrl.TransferRoom(1, "ICU-1", "Bed-1", " "));
        Assert.Equal("Transfer reason", noReason.Field);
    }
}

public class DischargeAgreementRulesTests : IDisposable
{
    private readonly AdmissionController _ctrl = new("Server=(localdb)\\none;Database=none;");

    public DischargeAgreementRulesTests() => CurrentUser.Clear();
    public void Dispose() => CurrentUser.Clear();

    private static DischargeAgreement Valid(DateTime promisedPayDate) => new()
    {
        AdmissionID = 1,
        GuarantorName = "Maria Cruz",
        GuarantorRelation = "Mother",
        GuarantorContact = "09171234567",
        PromisedPayDate = promisedPayDate
    };

    [Fact]
    public void The_promised_date_cannot_be_more_than_three_months_away()
    {
        var tooLate = DateTime.Today.AddMonths(AdmissionController.MaxAgreementMonths).AddDays(1);
        var ex = Assert.Throws<ValidationException>(() => _ctrl.SaveDischargeAgreement(Valid(tooLate)));
        Assert.Equal("Promised payment date", ex.Field);
        Assert.Contains("3 months", ex.Message);
    }

    [Fact]
    public void The_promised_date_cannot_be_in_the_past()
    {
        var ex = Assert.Throws<ValidationException>(() =>
            _ctrl.SaveDischargeAgreement(Valid(DateTime.Today.AddDays(-1))));
        Assert.Equal("Promised payment date", ex.Field);
    }

    [Fact]
    public void Exactly_three_months_is_allowed()
    {
        // Passes validation and stops at the login check, before any database call.
        var lastDay = DateTime.Today.AddMonths(AdmissionController.MaxAgreementMonths);
        Assert.Throws<UnauthorizedAccessException>(() => _ctrl.SaveDischargeAgreement(Valid(lastDay)));
    }

    [Fact]
    public void The_guarantor_needs_a_real_name_and_an_11_digit_contact_number()
    {
        var a = Valid(DateTime.Today.AddDays(30)); a.GuarantorName = "Maria 2";
        Assert.Equal("Guarantor name", Assert.Throws<ValidationException>(() => _ctrl.SaveDischargeAgreement(a)).Field);

        a = Valid(DateTime.Today.AddDays(30)); a.GuarantorContact = "0917";
        Assert.Equal("Guarantor contact", Assert.Throws<ValidationException>(() => _ctrl.SaveDischargeAgreement(a)).Field);
    }

    [Fact]
    public void An_admission_is_required()
    {
        var a = Valid(DateTime.Today.AddDays(30)); a.AdmissionID = 0;
        Assert.Equal("Admission", Assert.Throws<ValidationException>(() => _ctrl.SaveDischargeAgreement(a)).Field);
    }

    [Fact]
    public void The_standard_terms_state_the_balance_and_the_due_date()
    {
        var terms = AdmissionController.DefaultAgreementTerms(1250m, new DateTime(2027, 1, 15));
        Assert.Contains("January 15, 2027", terms);
        Assert.Contains("1", terms);
        Assert.Contains("3 months", terms);
        Assert.True(terms.Length <= 1000, "The terms must fit the 1000 character column.");
    }
}

public class DischargeFormTests
{
    [Fact]
    public void A_fully_paid_discharge_shows_proof_of_payment()
    {
        var record = new DischargeRecord
        {
            Bill = new Bill { Status = BillStatus.Paid, TotalAmount = 5000m, AmountPaid = 5000m, Balance = 0m },
            LastReceiptNo = "RCPT-000012"
        };

        Assert.True(record.IsFullyPaid);
        Assert.Contains("PAID IN FULL", record.PaymentStatement);
        Assert.Contains("RCPT-000012", record.PaymentStatement);
    }

    [Fact]
    public void An_unpaid_balance_shows_the_agreement_date()
    {
        var record = new DischargeRecord
        {
            Bill = new Bill { Status = BillStatus.PartiallyPaid, TotalAmount = 5000m, AmountPaid = 4500m, Balance = 500m },
            Agreement = new DischargeAgreement { RemainingBalance = 500m, PromisedPayDate = new DateTime(2027, 1, 15) }
        };

        Assert.False(record.IsFullyPaid);
        Assert.Contains("UNPAID BALANCE", record.PaymentStatement);
        Assert.Contains("500", record.PaymentStatement);
        Assert.Contains("January 15, 2027", record.PaymentStatement);
    }

    [Fact]
    public void A_record_without_a_bill_says_so()
    {
        Assert.False(new DischargeRecord().IsFullyPaid);
        Assert.Contains("No bill", new DischargeRecord().PaymentStatement);
    }
}

public class UserRoleRulesTests : IDisposable
{
    private readonly UserService _users = new("Server=(localdb)\\none;Database=none;");

    public UserRoleRulesTests() => CurrentUser.Clear();
    public void Dispose() => CurrentUser.Clear();

    [Fact]
    public void Nobody_can_register_as_admin_without_being_an_admin()
    {
        Assert.Throws<UnauthorizedAccessException>(() => _users.Register("new@hms.test", "Passw0rd!", "Admin"));

        CurrentUser.Set("staff@hms.test", "Staff");
        var ex = Assert.Throws<UnauthorizedAccessException>(() => _users.Register("new@hms.test", "Passw0rd!", "Admin"));
        Assert.Contains("Admin", ex.Message);
    }

    [Theory]
    [InlineData("Doctor")]
    [InlineData("Nurse")]
    public void Doctor_and_nurse_accounts_also_need_an_admin(string role)
    {
        CurrentUser.Set("staff@hms.test", "Staff");
        Assert.Throws<UnauthorizedAccessException>(() =>
            _users.Register("new@hms.test", "Passw0rd!", role, "Ana Cruz", "Neurologist"));
    }

    [Fact]
    public void A_doctor_needs_a_specialty()
    {
        CurrentUser.Set("admin@hms.test", "Admin");
        var ex = Assert.Throws<ValidationException>(() =>
            _users.Register("doc@hms.test", "Passw0rd!", "Doctor", "Ana Cruz", null));
        Assert.Equal("Specialty", ex.Field);
    }

    [Fact]
    public void Registration_input_is_checked_before_anything_else()
    {
        Assert.Equal("Email", Assert.Throws<ValidationException>(() => _users.Register("not-an-email", "Passw0rd!")).Field);
        Assert.Equal("Password", Assert.Throws<ValidationException>(() => _users.Register("a@b.co", " ")).Field);
        Assert.Equal("Role", Assert.Throws<ValidationException>(() => _users.Register("a@b.co", "Passw0rd!", "Boss")).Field);
        Assert.Equal("Full name", Assert.Throws<ValidationException>(() =>
            _users.Register("a@b.co", "Passw0rd!", "Staff", "Ana 2")).Field);
    }

    [Fact]
    public void Only_an_admin_can_change_a_role()
    {
        Assert.Throws<UnauthorizedAccessException>(() => _users.SetRole("x@hms.test", "Admin"));

        CurrentUser.Set("staff@hms.test", "Staff");
        Assert.Throws<UnauthorizedAccessException>(() => _users.SetRole("x@hms.test", "Admin"));
    }

    [Fact]
    public void An_admin_cannot_change_their_own_role()
    {
        CurrentUser.Set("admin@hms.test", "Admin");
        var ex = Assert.Throws<ValidationException>(() => _users.SetRole("ADMIN@hms.test", "Staff"));
        Assert.Equal("Email", ex.Field);
    }

    [Fact]
    public void SetRole_needs_a_user_and_a_valid_role()
    {
        CurrentUser.Set("admin@hms.test", "Admin");
        Assert.Equal("Email", Assert.Throws<ValidationException>(() => _users.SetRole(" ", "Admin")).Field);
        Assert.Equal("Role", Assert.Throws<ValidationException>(() => _users.SetRole("x@hms.test", "Boss")).Field);
        Assert.Equal("Specialty", Assert.Throws<ValidationException>(() => _users.SetRole("x@hms.test", "Doctor")).Field);
    }
}

public class OverdueAgreementTests
{
    [Theory]
    [InlineData("2026-12-01", "2026-12-01", 0)]
    [InlineData("2026-12-01", "2026-11-20", 0)]
    [InlineData("2026-12-01", "2026-12-11", 10)]
    public void Days_overdue_counts_whole_days_after_the_promised_date(string promised, string today, int expected)
    {
        Assert.Equal(expected, OverdueAgreement.CountDaysOverdue(DateTime.Parse(promised), DateTime.Parse(today)));
    }
}

public class MedicationAndCareTeamTests
{
    private static readonly MedicationService Meds = new("Server=(localdb)\\none;Database=none;");
    private static readonly CareTeamService Team = new("Server=(localdb)\\none;Database=none;");

    private static Medication Valid() => new()
    {
        AdmissionID = 1, DrugName = "Paracetamol", Dosage = "500 mg", Frequency = "3 times a day",
        PrescribedByUserID = 5
    };

    [Fact]
    public void A_medicine_needs_an_admission_name_dosage_and_frequency()
    {
        var m = Valid(); m.AdmissionID = 0;
        Assert.Equal("Admission", Assert.Throws<ValidationException>(() => Meds.Add(m)).Field);

        m = Valid(); m.DrugName = " ";
        Assert.Equal("Medicine", Assert.Throws<ValidationException>(() => Meds.Add(m)).Field);

        m = Valid(); m.Dosage = "";
        Assert.Equal("Dosage", Assert.Throws<ValidationException>(() => Meds.Add(m)).Field);

        m = Valid(); m.Frequency = "";
        Assert.Equal("Frequency", Assert.Throws<ValidationException>(() => Meds.Add(m)).Field);
    }

    [Fact]
    public void A_medicine_needs_a_prescribing_doctor_and_sane_dates()
    {
        var m = Valid(); m.PrescribedByUserID = null;
        Assert.Equal("Doctor", Assert.Throws<ValidationException>(() => Meds.Add(m)).Field);

        m = Valid(); m.StartDate = new DateTime(2026, 12, 10); m.EndDate = new DateTime(2026, 12, 1);
        Assert.Equal("End date", Assert.Throws<ValidationException>(() => Meds.Add(m)).Field);
    }

    [Fact]
    public void Stopping_a_medicine_needs_a_medicine_and_a_reason()
    {
        Assert.Equal("Medicine", Assert.Throws<ValidationException>(() => Meds.Stop(0, "done")).Field);
        Assert.Equal("Reason", Assert.Throws<ValidationException>(() => Meds.Stop(3, " ")).Field);
    }

    [Fact]
    public void A_specialist_needs_an_admission_and_a_doctor_from_the_list()
    {
        Assert.Equal("Admission", Assert.Throws<ValidationException>(() => Team.AddSpecialist(0, 5, null)).Field);
        Assert.Equal("Doctor", Assert.Throws<ValidationException>(() => Team.AddSpecialist(1, 0, null)).Field);
        Assert.Equal("Doctor", Assert.Throws<ValidationException>(() => Team.RemoveSpecialist(0)).Field);
    }

    [Fact]
    public void Empty_ids_return_empty_lists_without_touching_the_database()
    {
        Assert.Empty(Meds.GetByAdmission(0));
        Assert.Empty(Meds.GetByPatient(0));
        Assert.Empty(Team.GetByAdmission(0));
    }
}
