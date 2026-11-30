using System.Data;
using BusinessLogic;
using BusinessLogic.Controllers;

namespace UI;

public sealed partial class RoomTransferForm : Form
{
    private readonly int _admissionId;
    private readonly AdmissionController _admissions;
    private readonly RoomService _rooms;

    public RoomTransferForm(int admissionId)
    {
        _admissionId = admissionId;
        var cs = Config.GetConnectionString();
        _admissions = new AdmissionController(cs);
        _rooms = new RoomService(cs);

        InitializeComponent();
        UITheme.Apply(this);
    }

    private void RoomTransferForm_Load(object? sender, EventArgs e)
    {
        try
        {
            var adm = _admissions.GetById(_admissionId);
            if (adm == null)
            {
                UIHelper.ShowWarning("Admission not found.", "Transfer");
                Close();
                return;
            }

            _lblCurrent.Text = $"Patient: {adm.PatientName} ({adm.AdmissionNo})   |   Current Location: {adm.RoomNo} {adm.BedNo}".Trim();

            var dt = _rooms.GetAll();
            var items = new List<RoomItem>();
            foreach (DataRow r in dt.Rows)
            {
                var roomNo = Convert.ToString(r["RoomNo"]) ?? string.Empty;
                var typeName = r.Table.Columns.Contains("RoomTypeName") ? Convert.ToString(r["RoomTypeName"]) : "";
                var cap = r.Table.Columns.Contains("Capacity") ? Convert.ToInt32(r["Capacity"]) : 1;
                var occ = r.Table.Columns.Contains("OccupiedCount") ? Convert.ToInt32(r["OccupiedCount"]) : 0;
                items.Add(new RoomItem(roomNo, $"{roomNo} — {typeName} ({occ}/{cap})", cap));
            }

            _cmbRoom.DataSource = items;
            _cmbRoom.DisplayMember = "Label";
            _cmbRoom.ValueMember = "RoomNo";

            LoadDestinationBeds();
            LoadHistory();
        }
        catch (Exception ex)
        {
            UIHelper.HandleDatabaseError(ex, "loading room transfer");
        }
    }

    private void CmbRoom_SelectedIndexChanged(object? sender, EventArgs e) => LoadDestinationBeds();

    private void LoadDestinationBeds()
    {
        _cmbBed.Items.Clear();
        if (_cmbRoom.SelectedItem is not RoomItem room) return;

        var occupied = _admissions.GetRoomBedOccupancy(room.RoomNo)
            .Select(b => b.BedNo)
            .Where(b => !string.IsNullOrWhiteSpace(b))
            .ToHashSet(StringComparer.OrdinalIgnoreCase);

        for (int i = 1; i <= Math.Max(1, room.Capacity); i++)
        {
            var code = $"Bed-{i}";
            if (!occupied.Contains(code))
                _cmbBed.Items.Add(code);
        }

        if (_cmbBed.Items.Count > 0)
            _cmbBed.SelectedIndex = 0;
    }

    private void LoadHistory()
    {
        var transfers = _admissions.GetTransfersByAdmission(_admissionId);
        _dgvHistory.DataSource = transfers.Select(t => new
        {
            Date = t.TransferDate.ToString("yyyy-MM-dd HH:mm"),
            From = $"{t.FromRoomNo} {t.FromBedNo}".Trim(),
            To = $"{t.ToRoomNo} {t.ToBedNo}".Trim(),
            t.Reason,
            By = t.TransferredBy
        }).ToList();
    }

    private void BtnTransfer_Click(object? sender, EventArgs e)
    {
        if (_cmbRoom.SelectedItem is not RoomItem target)
        {
            UIHelper.ShowWarning("Select a destination room.", "Validation");
            return;
        }

        try
        {
            _admissions.TransferRoom(_admissionId, target.RoomNo, _cmbBed.SelectedItem?.ToString(), _txtReason.Text);
            UIHelper.ShowInfo($"Transferred patient to {target.RoomNo}.", "Transfer Complete");
            DialogResult = DialogResult.OK;
        }
        catch (Exception ex)
        {
            UIHelper.ShowServiceError(this, ex, "transferring room");
        }
    }

    private sealed record RoomItem(string RoomNo, string Label, int Capacity);
}