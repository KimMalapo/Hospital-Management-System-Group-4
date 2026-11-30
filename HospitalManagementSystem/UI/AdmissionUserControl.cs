
using System.Data;
using BusinessLogic;
using BusinessLogic.Controllers;
using Model;

namespace UI;

public sealed partial class AdmissionUserControl : UserControl
{
    private AdmissionController? _admissionController;
    private PatientController? _patientController;
    private RoomService? _roomService;
    private LookupService? _lookupService;

    private int? _selectedPatientId;
    private bool _loadingPatients;
    private bool _bindingDoctors;

    public event EventHandler<AdmissionCreatedEventArgs>? AdmissionCreated;

    public AdmissionUserControl()
    {
        InitializeComponent();
        UITheme.Apply(this);
    }

    private void AdmissionUserControl_Load(object? sender, EventArgs e)
    {
        try
        {
            var cs = Config.GetConnectionString();
            _admissionController = new AdmissionController(cs);
            _patientController = new PatientController(cs);
            _roomService = new RoomService(cs);
            _lookupService = new LookupService(cs);

            _admitDate.Value = DateTime.Now;
            _compRelation.Items.Clear();
            _compRelation.Items.AddRange(new object[]
            {
                "", "Spouse", "Parent", "Child", "Sibling", "Relative", "Friend", "Guardian", "Other"
            });
            _compRelation.SelectedIndex = 0;

            LoadPatients();
            LoadRooms();
            LoadLookups();
            LoadClinicalStaff();
        }
        catch (Exception ex)
        {
            UIHelper.HandleDatabaseError(ex, "loading admission screen");
        }
    }

    public void FocusPatient(int? patientId)
    {
        _selectedPatientId = patientId;
        if (_patientController == null) return;
        LoadPatients();
    }

    private void LoadPatients(string? term = null)
    {
        if (_patientController == null) return;
        try
        {
            _loadingPatients = true;
            var dt = _patientController.GetPatients(term);
            if (!dt.Columns.Contains("FullName"))
            {
                dt.Columns.Add("FullName", typeof(string));
                foreach (DataRow r in dt.Rows)
                    r["FullName"] = $"{r["LastName"]}, {r["FirstName"]}";
            }

            _patientsGrid.DataSource = dt;

            if (_selectedPatientId.HasValue)
            {
                foreach (DataGridViewRow row in _patientsGrid.Rows)
                {
                    if (row.DataBoundItem is DataRowView drv &&
                        Convert.ToInt32(drv["PatientID"]) == _selectedPatientId.Value)
                    {
                        row.Selected = true;
                        _patientsGrid.CurrentCell = row.Cells[1];
                        break;
                    }
                }
            }
        }
        catch (Exception ex)
        {
            UIHelper.HandleDatabaseError(ex, "loading patients");
        }
        finally
        {
            _loadingPatients = false;
            UpdateSelectedPatientBanner();
        }
    }

    private void LoadRooms()
    {
        if (_roomService == null) return;
        var dt = _roomService.GetAll();
        var items = new List<RoomOption>();
        foreach (DataRow r in dt.Rows)
        {
            var roomNo = Convert.ToString(r["RoomNo"]) ?? string.Empty;
            var typeName = r.Table.Columns.Contains("RoomTypeName") ? Convert.ToString(r["RoomTypeName"]) : "";
            var cap = r.Table.Columns.Contains("Capacity") ? Convert.ToInt32(r["Capacity"]) : 1;
            var occ = r.Table.Columns.Contains("OccupiedCount") ? Convert.ToInt32(r["OccupiedCount"]) : 0;
            items.Add(new RoomOption(roomNo, $"{roomNo} — {typeName} ({occ}/{cap} occupied)", cap));
        }

        _rooms.DataSource = items;
        _rooms.DisplayMember = "Label";
        _rooms.ValueMember = "RoomNo";
        LoadBedsForSelectedRoom();
    }

    private void LoadBedsForSelectedRoom()
    {
        _beds.Items.Clear();
        if (_rooms.SelectedItem is not RoomOption selected || _admissionController == null) return;

        try
        {
            var occupiedBeds = _admissionController.GetRoomBedOccupancy(selected.RoomNo)
                .Select(b => b.BedNo)
                .Where(b => !string.IsNullOrWhiteSpace(b))
                .ToHashSet(StringComparer.OrdinalIgnoreCase);

            for (int i = 1; i <= Math.Max(1, selected.Capacity); i++)
            {
                var bedCode = $"Bed-{i}";
                if (!occupiedBeds.Contains(bedCode))
                    _beds.Items.Add(bedCode);
            }

            if (_beds.Items.Count > 0)
                _beds.SelectedIndex = 0;
        }
        catch
        {
            _beds.Items.Add("Bed-1");
            _beds.SelectedIndex = 0;
        }
    }

    private void LoadLookups()
    {
        if (_lookupService == null) return;
        var depts = _lookupService.GetAll("DepartmentTypes")
            .Where(d => !d.IsDeleted && string.Equals(d.Status, "Active", StringComparison.OrdinalIgnoreCase))
            .ToList();
        _departments.DataSource = depts;
        _departments.DisplayMember = "Name";
        _departments.ValueMember = "Code";

        var diags = _lookupService.GetAll("DiagnosisCodes")
            .Where(d => !d.IsDeleted && string.Equals(d.Status, "Active", StringComparison.OrdinalIgnoreCase))
            .ToList();
        diags.Insert(0, new LookupItem { Code = "", Name = "(None / Free-text diagnosis)" });
        _diagnoses.DataSource = diags;
        _diagnoses.DisplayMember = "DisplayText";
        _diagnoses.ValueMember = "Code";
    }

    private void LoadClinicalStaff()
    {
        if (_admissionController == null) return;
        var specs = _admissionController.GetDoctorSpecialties();
        _bindingDoctors = true;
        _specialties.Items.Clear();
        _specialties.Items.Add("All Specialties");
        foreach (var s in specs)
            _specialties.Items.Add(s);
        _specialties.SelectedIndex = 0;
        _bindingDoctors = false;

        FilterDoctors();

        var nurses = _admissionController.GetNurses();
        nurses.Insert(0, new ClinicalStaff { UserID = 0, FullName = "(None assigned)" });
        _nurses.DataSource = nurses;
        _nurses.DisplayMember = "FullName";
        _nurses.ValueMember = "UserID";
    }

    private void FilterDoctors()
    {
        if (_bindingDoctors || _admissionController == null) return;
        var spec = _specialties.SelectedIndex > 0 ? _specialties.SelectedItem?.ToString() : null;
        _doctors.DataSource = _admissionController.GetDoctors(spec);
        _doctors.DisplayMember = "FullName";
        _doctors.ValueMember = "UserID";
    }

    private void PatientSearch_TextChanged(object? sender, EventArgs e)
    {
        _patientSearchTimer.Stop();
        _patientSearchTimer.Start();
    }

    private void PatientSearchTimer_Tick(object? sender, EventArgs e)
    {
        _patientSearchTimer.Stop();
        LoadPatients(_patientSearch.Text.Trim());
    }

    private void PatientsGrid_SelectionChanged(object? sender, EventArgs e)
    {
        if (_loadingPatients) return;
        UpdateSelectedPatientBanner();
    }

    private void UpdateSelectedPatientBanner()
    {
        if (_chkUnknown.Checked)
        {
            _selectedPatientId = null;
            _selectedPatient.Text = "Selected: Emergency / Unknown Patient (Auto-generated ID)";
            return;
        }

        if (_patientsGrid.SelectedRows.Count > 0 && _patientsGrid.SelectedRows[0].DataBoundItem is DataRowView row)
        {
            _selectedPatientId = Convert.ToInt32(row["PatientID"]);
            _selectedPatient.Text = $"Selected: #{_selectedPatientId} — {row["FullName"]}";
        }
        else
        {
            _selectedPatientId = null;
            _selectedPatient.Text = "Selected: None";
        }
    }

    private void ChkUnknown_CheckedChanged(object? sender, EventArgs e)
    {
        _patientsGrid.Enabled = !_chkUnknown.Checked;
        _patientSearch.Enabled = !_chkUnknown.Checked;
        UpdateSelectedPatientBanner();
    }

    private void Rooms_SelectedIndexChanged(object? sender, EventArgs e) => LoadBedsForSelectedRoom();

    private void Specialties_SelectedIndexChanged(object? sender, EventArgs e) => FilterDoctors();

    private void CompRelation_SelectedIndexChanged(object? sender, EventArgs e)
    {
        _compOther.Visible = string.Equals(_compRelation.SelectedItem?.ToString(), "Other", StringComparison.OrdinalIgnoreCase);
    }

    private void BtnAdmit_Click(object? sender, EventArgs e)
    {
        if (_admissionController == null || _patientController == null) return;

        try
        {
            int patientId;
            if (_chkUnknown.Checked)
            {
                patientId = _patientController.Create(new Patient { IsUnknownPatient = true });
            }
            else
            {
                if (!_selectedPatientId.HasValue || _selectedPatientId.Value <= 0)
                {
                    UIHelper.ShowWarning("Select a patient from the list or check Emergency / Unknown Patient.", "Patient Required");
                    return;
                }
                patientId = _selectedPatientId.Value;
            }

            if (_rooms.SelectedItem is not RoomOption selectedRoom)
            {
                UIHelper.ShowWarning("Select an available room.", "Room Required");
                return;
            }

            if (_doctors.SelectedItem is not ClinicalStaff doctor)
            {
                UIHelper.ShowWarning("Select an attending doctor.", "Doctor Required");
                return;
            }

            var nurse = _nurses.SelectedItem as ClinicalStaff;
            var diagCode = _diagnoses.SelectedValue?.ToString();

            var request = new Admission
            {
                PatientID = patientId,
                RoomNo = selectedRoom.RoomNo,
                BedNo = _beds.SelectedItem?.ToString(),
                DepartmentCode = _departments.SelectedValue?.ToString(),
                DiagnosisCode = string.IsNullOrWhiteSpace(diagCode) ? null : diagCode,
                Symptoms = _symptoms.Text,
                Diagnosis = _diagnosisText.Text,
                DoctorUserID = doctor.UserID,
                AttendingPhysician = doctor.FullName,
                DoctorSpecialty = doctor.Specialty ?? (_specialties.SelectedIndex > 0 ? _specialties.SelectedItem?.ToString() : null),
                NurseUserID = nurse is { UserID: > 0 } ? nurse.UserID : null,
                AppointedNurse = nurse is { UserID: > 0 } ? nurse.FullName : null,
                CompanionName = _compName.Text,
                CompanionRelation = _compRelation.SelectedItem?.ToString(),
                CompanionRelationOther = _compOther.Text,
                CompanionContact = _compContact.Text,
                Reason = _reason.Text,
                AdmitDate = _admitDate.Value
            };

            var saved = _admissionController.Admit(request);
            _status.Text = $"Admitted successfully: {saved.AdmissionNo} ({saved.PatientName})";
            UIHelper.ShowInfo($"Patient admitted under {saved.AdmissionNo}.", "Admission Confirmed");

            ResetInputs();
            LoadRooms();
            LoadPatients();
            AdmissionCreated?.Invoke(this, new AdmissionCreatedEventArgs(saved.AdmissionID, saved.AdmissionNo ?? string.Empty));
        }
        catch (Exception ex)
        {
            UIHelper.ShowServiceError(this, ex, "admitting patient");
        }
    }

    private void BtnClear_Click(object? sender, EventArgs e) => ResetInputs();

    private void ResetInputs()
    {
        _chkUnknown.Checked = false;
        _symptoms.Clear();
        _diagnosisText.Clear();
        _compName.Clear();
        _compContact.Clear();
        _compOther.Clear();
        _reason.Clear();
        _admitDate.Value = DateTime.Now;

        _status.Text = string.Empty;
        LoadPatients(string.Empty);

        if (_compRelation.Items.Count > 0)
            _compRelation.SelectedIndex = 0;
    }

    private sealed record RoomOption(string RoomNo, string Label, int Capacity);
}

public sealed class AdmissionCreatedEventArgs(int admissionId, string admissionNo) : EventArgs
{
    public int AdmissionId { get; } = admissionId;
    public string AdmissionNo { get; } = admissionNo;
}

      