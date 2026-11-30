using System;
using System.Data;
using System.Windows.Forms;
using BusinessLogic;
using BusinessLogic.Controllers;

namespace UI;

public sealed partial class ActiveAdmissionsUserControl : UserControl
{
    private AdmissionController? _admissionController;

    private const string LoadFailedText = "Admissions could not be loaded. Check the database connection and try again.";

    public event EventHandler<ActiveAdmissionActionEventArgs>? ActionRequested;

    public ActiveAdmissionsUserControl()
    {
        InitializeComponent();
        EnsureExtendedColumns();
        UITheme.Apply(this);
        if (_status.Items.Count > 0)
            _status.SelectedIndex = 0;
    }

    private void EnsureExtendedColumns()
    {
        var btnStyle = new DataGridViewCellStyle
        {
            Alignment = DataGridViewContentAlignment.MiddleCenter,
            BackColor = Color.FromArgb(239, 246, 255),
            ForeColor = Color.FromArgb(37, 99, 235),
            SelectionBackColor = Color.FromArgb(219, 234, 254),
            SelectionForeColor = Color.FromArgb(30, 64, 175)
        };

        if (!_admissionsGrid.Columns.Contains("BedNo") && _admissionsGrid.Columns.Contains("colRoomNo"))
        {
            var bedCol = new DataGridViewTextBoxColumn
            {
                Name = "colBedNo",
                HeaderText = "Bed",
                DataPropertyName = "BedNo",
                FillWeight = 45F,
                ReadOnly = true
            };
            _admissionsGrid.Columns.Insert(_admissionsGrid.Columns["colRoomNo"]!.Index + 1, bedCol);
        }

        if (!_admissionsGrid.Columns.Contains("TransferRoom"))
        {
            _admissionsGrid.Columns.Add(new DataGridViewButtonColumn
            {
                Name = "TransferRoom",
                HeaderText = "",
                Text = "Transfer",
                UseColumnTextForButtonValue = true,
                FlatStyle = FlatStyle.Flat,
                DefaultCellStyle = btnStyle,
                FillWeight = 60F,
                ReadOnly = true
            });
        }

        if (!_admissionsGrid.Columns.Contains("MedCert"))
        {
            _admissionsGrid.Columns.Add(new DataGridViewButtonColumn
            {
                Name = "MedCert",
                HeaderText = "",
                Text = "Med Cert",
                UseColumnTextForButtonValue = true,
                FlatStyle = FlatStyle.Flat,
                DefaultCellStyle = btnStyle,
                FillWeight = 60F,
                ReadOnly = true
            });
        }
    }

    public void RefreshAdmissions()
    {
        if (_admissionController == null) return;

        try
        {
            var term = _search.Text.Trim();
            var statusFilter = _status.SelectedItem?.ToString() ?? "Admitted";
            var rows = string.IsNullOrEmpty(term) && statusFilter == "Admitted"
                ? _admissionController.GetActive()
                : _admissionController.Search(term);
            var filtered = rows.Clone();

            foreach (DataRow row in rows.Rows)
            {
                var status = Convert.ToString(row["Status"]);
                if (statusFilter != "All statuses" &&
                    !string.Equals(status, statusFilter, StringComparison.OrdinalIgnoreCase))
                    continue;
                filtered.ImportRow(row);
            }

            _admissionsGrid.DataSource = filtered;
            var hasRows = filtered.Rows.Count > 0;
            _admissionsGrid.Visible = hasRows;
            _emptyStatePanel.Visible = !hasRows;
            _emptyState.Text = statusFilter == "Admitted" && string.IsNullOrWhiteSpace(term)
                ? "No active admissions yet."
                : "No admissions match your search and status filter.";
        }
        catch (Exception ex)
        {
            Logger.Error("ActiveAdmissionsUserControl.RefreshAdmissions failed", ex);
            _admissionsGrid.DataSource = null;
            _admissionsGrid.Visible = false;
            _emptyStatePanel.Visible = true;
            _emptyState.Text = LoadFailedText;
        }
    }

    private void ActiveAdmissionsUserControl_Load(object? sender, EventArgs e)
    {
        try
        {
            _admissionController = new AdmissionController(Config.GetConnectionString());
            RefreshAdmissions();
        }
        catch (Exception ex)
        {
            Logger.Error("ActiveAdmissionsUserControl.Load failed", ex);
            _admissionsGrid.Visible = false;
            _emptyStatePanel.Visible = true;
            _emptyState.Text = LoadFailedText;
        }
    }

    private void Search_TextChanged(object? sender, EventArgs e)
    {
        _searchTimer.Stop();
        _searchTimer.Start();
    }

    private void SearchTimer_Tick(object? sender, EventArgs e)
    {
        _searchTimer.Stop();
        RefreshAdmissions();
    }

    private void Status_SelectedIndexChanged(object? sender, EventArgs e) => RefreshAdmissions();

    private void AdmissionsGrid_CellContentClick(object? sender, DataGridViewCellEventArgs e)
    {
        if (e.RowIndex < 0 || _admissionsGrid.Rows[e.RowIndex].DataBoundItem is not DataRowView row)
            return;

        var admissionId = Convert.ToInt32(row["AdmissionID"]);
        var admissionNo = Convert.ToString(row["AdmissionNo"]) ?? string.Empty;
        var status = Convert.ToString(row["Status"]) ?? string.Empty;
        var colName = _admissionsGrid.Columns[e.ColumnIndex].Name;

        if (colName == "TransferRoom")
        {
            if (!string.Equals(status, "Admitted", StringComparison.OrdinalIgnoreCase))
            {
                UIHelper.ShowWarning("Only active admissions can be transferred.", "Transfer");
                return;
            }
            using var dlg = new RoomTransferForm(admissionId);
            if (dlg.ShowDialog(FindForm()) == DialogResult.OK)
                RefreshAdmissions();
            return;
        }

        if (colName == "MedCert")
        {
            using var form = new MedicalCertificateForm(admissionId);
            form.ShowDialog(FindForm());
            return;
        }

        var action = colName switch
        {
            "AddCharges" => ActiveAdmissionAction.AddCharges,
            "ViewBill" => ActiveAdmissionAction.ViewBill,
            "Discharge" => ActiveAdmissionAction.Discharge,
            _ => (ActiveAdmissionAction?)null
        };
        if (action is null) return;

        ActionRequested?.Invoke(this, new ActiveAdmissionActionEventArgs(
            admissionId,
            admissionNo,
            action.Value));
    }
}

public enum ActiveAdmissionAction
{
    AddCharges,
    ViewBill,
    Discharge
}

public sealed class ActiveAdmissionActionEventArgs(int admissionId, string admissionNo, ActiveAdmissionAction action) : EventArgs
{
    public int AdmissionId { get; } = admissionId;
    public string AdmissionNo { get; } = admissionNo;
    public ActiveAdmissionAction Action { get; } = action;
}