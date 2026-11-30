using System.Data;
using BusinessLogic;
using BusinessLogic.Controllers;
using Model;

namespace UI;

public partial class PatientMaintenanceUserControl : UserControl
{
    private PatientController? _patientController;
    private AdmissionController? _admissionController;
    private int? _selectedPatientId;

    public event EventHandler<int>? DischargeRecordRequested;

    public PatientMaintenanceUserControl()
    {
        InitializeComponent();
        UITheme.Apply(this);
        txtContactNo.MaxLength = 11;
        txtContactNo.KeyPress += txtContactNo_KeyPress;
    }

    private void PatientMaintenanceUserControl_Load(object? sender, EventArgs e)
    {
        try
        {
            var cs = Config.GetConnectionString();
            _patientController = new PatientController(cs);
            _admissionController = new AdmissionController(cs);
            if (cmbGender.Items.Count > 0) cmbGender.SelectedIndex = 0;
            LoadPatients();
        }
        catch (Exception ex)
        {
            UIHelper.HandleDatabaseError(ex, "loading patient maintenance");
        }
    }

        private void txtContactNo_TextChanged(object sender, EventArgs e)
        {

        }

        private void txtContactNo_KeyPress(object sender, KeyPressEventArgs e)
        {
            if (!char.IsControl(e.KeyChar) && !char.IsDigit(e.KeyChar))
            {
                e.Handled = true;
            }
        }

    private void LoadPatients()
    {
        if (_patientController == null) return;
        try
        {
            var term = txtSearch.Text.Trim();
            var dt = chkShowDeleted.Checked
                ? _patientController.GetDeleted(term)
                : _patientController.GetPatients(term);

            if (!dt.Columns.Contains("Age"))
                dt.Columns.Add("Age", typeof(int));

            foreach (DataRow r in dt.Rows)
            {
                if (r["DateOfBirth"] != DBNull.Value)
                {
                    var dob = Convert.ToDateTime(r["DateOfBirth"]);
                    int age = DateTime.Today.Year - dob.Year;
                    if (dob.Date > DateTime.Today.AddYears(-age)) age--;
                    r["Age"] = Math.Max(0, age);
                }
            }

            dgvPatients.DataSource = dt;
            btnRestore.Enabled = chkShowDeleted.Checked;
        }
        catch (Exception ex)
        {
            UIHelper.HandleDatabaseError(ex, "loading patient list");
        }
    }

    private void chkUnknownPatient_CheckedChanged(object? sender, EventArgs e)
    {
        bool unknown = chkUnknownPatient.Checked;
        txtFirstName.Enabled = !unknown;
        txtLastName.Enabled = !unknown;
        numAge.Enabled = !unknown;
        if (unknown)
        {
            if (string.IsNullOrWhiteSpace(txtFirstName.Text)) txtFirstName.Text = "Unknown";
            if (string.IsNullOrWhiteSpace(txtLastName.Text)) txtLastName.Text = $"Patient-{DateTime.Now:yyyyMMddHHmmss}";
            cmbGender.SelectedItem = "Unknown";
        }
    }

    private void btnAdd_Click(object? sender, EventArgs e)
    {
        if (_patientController == null) return;
        try
        {
            var patient = BuildModelFromInputs();
            int newId = _patientController.Create(patient);
            UIHelper.ShowInfo($"Patient #{newId} added.", "Success");
            ClearForm();
            LoadPatients();
        }
        catch (Exception ex)
        {
            UIHelper.ShowServiceError(this, ex, "adding patient");
        }
    }

    private void btnUpdate_Click(object? sender, EventArgs e)
    {
        if (_patientController == null || !_selectedPatientId.HasValue)
        {
            UIHelper.ShowWarning("Select a patient record to update.", "Selection Required");
            return;
        }

        try
        {
            var patient = BuildModelFromInputs();
            patient.PatientID = _selectedPatientId.Value;
            _patientController.Update(patient);
            UIHelper.ShowInfo("Patient record updated.", "Success");
            ClearForm();
            LoadPatients();
        }
        catch (Exception ex)
        {
            UIHelper.ShowServiceError(this, ex, "updating patient");
        }
    }

    private void btnDelete_Click(object? sender, EventArgs e)
    {
        if (_patientController == null || !_selectedPatientId.HasValue) return;
        if (MessageBox.Show(this, "Deactivate this patient record?", "Confirm", MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes)
            return;

        try
        {
            _patientController.Delete(_selectedPatientId.Value);
            ClearForm();
            LoadPatients();
        }
        catch (Exception ex)
        {
            UIHelper.ShowServiceError(this, ex, "deactivating patient");
        }
    }

    private void btnRestore_Click(object? sender, EventArgs e)
    {
        if (_patientController == null || !_selectedPatientId.HasValue) return;
        try
        {
            _patientController.Restore(_selectedPatientId.Value);
            UIHelper.ShowInfo("Patient record restored.", "Restored");
            ClearForm();
            LoadPatients();
        }
        catch (Exception ex)
        {
            UIHelper.ShowServiceError(this, ex, "restoring patient");
        }
    }

    private void txtSearch_TextChanged(object? sender, EventArgs e) => LoadPatients();

    private void chkShowDeleted_CheckedChanged(object? sender, EventArgs e) => LoadPatients();

    private void dgvPatients_SelectionChanged(object? sender, EventArgs e)
    {
        if (dgvPatients.SelectedRows.Count == 0 || dgvPatients.SelectedRows[0].DataBoundItem is not DataRowView row)
            return;

        _selectedPatientId = Convert.ToInt32(row["PatientID"]);
        txtPatientID.Text = _selectedPatientId.Value.ToString();
        txtFirstName.Text = Convert.ToString(row["FirstName"]) ?? "";
        txtLastName.Text = Convert.ToString(row["LastName"]) ?? "";
        if (row.Row.Table.Columns.Contains("Age") && row["Age"] != DBNull.Value)
            numAge.Value = Math.Clamp(Convert.ToInt32(row["Age"]), 0, 150);
        cmbGender.SelectedItem = Convert.ToString(row["Gender"]) ?? "Male";
        txtAddress.Text = Convert.ToString(row["Address"]) ?? "";
        txtContactNo.Text = Convert.ToString(row["ContactNumber"]) ?? "";
        chkUnknownPatient.Checked = row.Row.Table.Columns.Contains("IsUnknownPatient")
            && row["IsUnknownPatient"] != DBNull.Value
            && Convert.ToBoolean(row["IsUnknownPatient"]);

        LoadAdmissionHistory(_selectedPatientId.Value);
    }

    private void LoadAdmissionHistory(int patientId)
    {
        if (_admissionController == null) return;
        var dt = _admissionController.GetByPatient(patientId);
        dgvAdmissionHistory.DataSource = dt;

        bool hasActive = dt.AsEnumerable().Any(r =>
            string.Equals(Convert.ToString(r["Status"]), "Admitted", StringComparison.OrdinalIgnoreCase));
        lblAdmissionStatusVal.Text = hasActive ? "Currently Admitted" : "Not Admitted";
        lblAdmissionStatusVal.ForeColor = hasActive ? Color.FromArgb(22, 101, 52) : Color.DimGray;
    }

    private void dgvAdmissionHistory_SelectionChanged(object? sender, EventArgs e)
    {
        if (dgvAdmissionHistory.SelectedRows.Count == 0 ||
            dgvAdmissionHistory.SelectedRows[0].DataBoundItem is not DataRowView row)
        {
            btnViewDischargeRecord.Enabled = false;
            return;
        }

        var status = Convert.ToString(row["Status"]);
        btnViewDischargeRecord.Enabled = string.Equals(status, "Discharged", StringComparison.OrdinalIgnoreCase);
    }

    private void dgvAdmissionHistory_CellDoubleClick(object? sender, DataGridViewCellEventArgs e)
    {
        if (btnViewDischargeRecord.Enabled)
            btnViewDischargeRecord_Click(sender, e);
    }

    private void btnViewDischargeRecord_Click(object? sender, EventArgs e)
    {
        if (dgvAdmissionHistory.SelectedRows.Count == 0 ||
            dgvAdmissionHistory.SelectedRows[0].DataBoundItem is not DataRowView row)
            return;

        int admissionId = Convert.ToInt32(row["AdmissionID"]);
        DischargeRecordRequested?.Invoke(this, admissionId);
    }

    private void btnClear_Click(object? sender, EventArgs e) => ClearForm();

    private void ClearForm()
    {
        _selectedPatientId = null;
        chkUnknownPatient.Checked = false;
        txtPatientID.Clear();
        txtFirstName.Clear();
        txtLastName.Clear();
        numAge.Value = 0;
        txtAddress.Clear();
        txtContactNo.Clear();
        lblAdmissionStatusVal.Text = "Not Admitted";
        lblAdmissionStatusVal.ForeColor = Color.DimGray;
        dgvAdmissionHistory.DataSource = null;
        btnViewDischargeRecord.Enabled = false;
    }

    private Patient BuildModelFromInputs() => new()
    {
        FirstName = txtFirstName.Text,
        LastName = txtLastName.Text,
        DateOfBirth = chkUnknownPatient.Checked ? null : DateTime.Today.AddYears(-Convert.ToInt32(numAge.Value)),
        Gender = cmbGender.SelectedItem?.ToString(),
        Address = txtAddress.Text,
        ContactNumber = txtContactNo.Text,
        IsUnknownPatient = chkUnknownPatient.Checked
    };
}