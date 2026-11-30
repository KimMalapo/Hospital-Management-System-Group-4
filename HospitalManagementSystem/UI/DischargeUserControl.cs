using System.Data;
using System.Drawing.Printing;
using BusinessLogic;
using BusinessLogic.Controllers;
using Model;

namespace UI;

public sealed partial class DischargeUserControl : UserControl
{
    private readonly int? _presetAdmissionId;
    private AdmissionController? _admissions;
    private BillingService? _billing;
    private DischargeRecord? _finalRecord;

    public DischargeUserControl() : this(null) { }

    public DischargeUserControl(int? admissionId)
    {
        _presetAdmissionId = admissionId;
        InitializeComponent();
        UITheme.Apply(this);
    }

    private void DischargeUserControl_Load(object? sender, EventArgs e)
    {
        try
        {
            var cs = Config.GetConnectionString();
            _admissions = new AdmissionController(cs);
            _billing = new BillingService(cs);

            _dtpPromisedDate.MinDate = DateTime.Today;
            _dtpPromisedDate.Value = DateTime.Today.AddDays(14);

            LoadAdmissionsList();
        }
        catch (Exception ex)
        {
            UIHelper.HandleDatabaseError(ex, "loading discharge view");
        }
    }

    private void LoadAdmissionsList()
    {
        if (_admissions == null) return;
        var dt = _admissions.Search("");
        var items = new List<AdmissionOption>();

        foreach (DataRow r in dt.Rows)
        {
            var id = Convert.ToInt32(r["AdmissionID"]);
            var no = Convert.ToString(r["AdmissionNo"]) ?? $"ADM-{id}";
            var pat = Convert.ToString(r["PatientName"]) ?? "Unknown";
            var status = Convert.ToString(r["Status"]) ?? "";
            items.Add(new AdmissionOption(id, $"{no} — {pat} [{status}]"));
        }

        admissions.DataSource = items;
        admissions.DisplayMember = "Label";
        admissions.ValueMember = "AdmissionId";

        if (_presetAdmissionId.HasValue)
            admissions.SelectedValue = _presetAdmissionId.Value;

        RefreshCurrentSelection();
    }

    private void Admissions_SelectedIndexChanged(object? sender, EventArgs e) => RefreshCurrentSelection();

    private void ChkUseAgreement_CheckedChanged(object? sender, EventArgs e)
    {
        grpAgreement.Enabled = _chkUseAgreement.Checked;
    }

    private void RefreshCurrentSelection()
    {
        if (_admissions == null || _billing == null) return;
        if (admissions.SelectedValue is not int admissionId || admissionId <= 0) return;

        try
        {
            _finalRecord = null;
            var adm = _admissions.GetById(admissionId);
            if (adm == null) return;

            var bill = _billing.GetByAdmission(admissionId);

            if (string.Equals(adm.Status, AdmissionStatus.Discharged, StringComparison.OrdinalIgnoreCase))
            {
                _finalRecord = _admissions.GetDischargeRecord(admissionId);
                _eligibilityBanner.Text = $"Discharged on {_finalRecord.Admission.DischargeDate:MMM dd, yyyy HH:mm}. Final record locked.";
                _eligibilityBanner.ForeColor = System.Drawing.Color.FromArgb(30, 64, 175);

                btnDischarge.Enabled = false;
                btnPrintRecord.Enabled = true;
                _chkUseAgreement.Enabled = false;
                grpAgreement.Enabled = false;
                _summary.Text = _finalRecord.Admission.DischargeSummary ?? "";
                _summary.ReadOnly = true;

                _recordDetails.Text =
                    $"Patient: {_finalRecord.Admission.PatientName}   |   Admission: {_finalRecord.Admission.AdmissionNo}\n" +
                    $"Room/Bed: {_finalRecord.Admission.RoomNo} {_finalRecord.Admission.BedNo}   |   Doctor: {_finalRecord.Admission.AttendingPhysician}\n" +
                    $"Diagnosis: {_finalRecord.Admission.Diagnosis}\n" +
                    $"Billed Total: ₱{(_finalRecord.Bill?.TotalAmount ?? 0):N2}   |   Paid: ₱{(_finalRecord.Bill?.AmountPaid ?? 0):N2}   |   Balance: ₱{(_finalRecord.Bill?.Balance ?? 0):N2}";

                _chargesGrid.DataSource = _finalRecord.Charges;
                _paymentsGrid.DataSource = _finalRecord.Payments;
                return;
            }

            // Active admission flow
            _summary.ReadOnly = false;
            _summary.Text = "";
            btnPrintRecord.Enabled = false;
            _chkUseAgreement.Enabled = true;

            var check = _admissions.CheckDischarge(admissionId);
            _eligibilityBanner.Text = check.Message;
            _eligibilityBanner.ForeColor = check.CanDischarge
                ? System.Drawing.Color.FromArgb(22, 101, 52)
                : System.Drawing.Color.FromArgb(153, 27, 27);
            btnDischarge.Enabled = check.CanDischarge;

            var agreement = _admissions.GetDischargeAgreement(admissionId);
            if (agreement != null)
            {
                _chkUseAgreement.Checked = true;
                _txtGuarantorName.Text = agreement.GuarantorName;
                _txtGuarantorRelation.Text = agreement.GuarantorRelation ?? "";
                _txtGuarantorContact.Text = agreement.GuarantorContact;
                if (agreement.PromisedPayDate >= _dtpPromisedDate.MinDate)
                    _dtpPromisedDate.Value = agreement.PromisedPayDate;
                _txtTerms.Text = agreement.Terms ?? "";
            }
            else
            {
                _chkUseAgreement.Checked = false;
                _txtGuarantorName.Clear();
                _txtGuarantorRelation.Clear();
                _txtGuarantorContact.Clear();
                _txtTerms.Clear();
            }

            _recordDetails.Text =
                $"Patient: {adm.PatientName}   |   Admission: {adm.AdmissionNo}\n" +
                $"Room/Bed: {adm.RoomNo} {adm.BedNo}   |   Admitted: {adm.AdmitDate:MMM dd, yyyy HH:mm}\n" +
                $"Diagnosis: {adm.Diagnosis}\n" +
                $"Bill Status: {(bill == null ? "Not Generated" : $"{bill.Status} — Total ₱{bill.TotalAmount:N2}, Paid ₱{bill.AmountPaid:N2}, Balance ₱{bill.Balance:N2}")}";

            _chargesGrid.DataSource = null;
            _paymentsGrid.DataSource = null;
        }
        catch (Exception ex)
        {
            UIHelper.HandleDatabaseError(ex, "loading discharge details");
        }
    }

    private void BtnSaveAgreement_Click(object? sender, EventArgs e)
    {
        if (_admissions == null || _billing == null) return;
        if (admissions.SelectedValue is not int admissionId || admissionId <= 0) return;

        try
        {
            var adm = _admissions.GetById(admissionId) ?? throw new ValidationException("Admission not found.");
            var bill = _billing.GetByAdmission(admissionId) ?? throw new ValidationException("Generate a bill first.");

            if (bill.Status == BillStatus.Voided)
                throw new ValidationException("Cannot create an agreement for a voided bill.");
            if (bill.Balance <= 0)
                throw new ValidationException("This bill already has zero remaining balance.");

            _admissions.SaveDischargeAgreement(new DischargeAgreement
            {
                AdmissionID = admissionId,
                BillID = bill.BillID,
                PatientID = adm.PatientID,
                RemainingBalance = bill.Balance,
                PromisedPayDate = _dtpPromisedDate.Value.Date,
                GuarantorName = _txtGuarantorName.Text,
                GuarantorRelation = _txtGuarantorRelation.Text,
                GuarantorContact = _txtGuarantorContact.Text,
                Terms = _txtTerms.Text
            });

            UIHelper.ShowInfo("Promissory payment agreement recorded.", "Agreement Saved");
            RefreshCurrentSelection();
        }
        catch (Exception ex)
        {
            UIHelper.ShowServiceError(this, ex, "saving promissory agreement");
        }
    }

    private void BtnDischarge_Click(object? sender, EventArgs e)
    {
        if (admissions == null) return;
        if (admissions.SelectedValue is not int admissionId || admissionId <= 0) return;

        if (MessageBox.Show(this, "Complete discharge for this patient? This will free the assigned room/bed.",
                "Confirm Discharge", MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes)
            return;

        try
        {
            _admissions.Discharge(admissionId, _summary.Text);
            UIHelper.ShowInfo("Patient discharged successfully.", "Discharged");
            LoadAdmissionsList();
            admissions.SelectedValue = admissionId;
            RefreshCurrentSelection();
        }
        catch (Exception ex)
        {
            UIHelper.ShowServiceError(this, ex, "discharging patient");
            RefreshCurrentSelection();
        }
    }

    private void BtnMedCert_Click(object? sender, EventArgs e)
    {
        if (admissions.SelectedValue is not int admissionId || admissionId <= 0)
        {
            UIHelper.ShowWarning("Select an admission first.", "Medical Certificate");
            return;
        }

        using var form = new MedicalCertificateForm(admissionId);
        form.ShowDialog(FindForm());
    }

    private void BtnPrintRecord_Click(object? sender, EventArgs e)
    {
        if (_finalRecord == null) return;

        var doc = new PrintDocument { DocumentName = $"DischargeRecord-{_finalRecord.Admission.AdmissionNo}" };
        doc.PrintPage += (_, args) =>
        {
            if (args.Graphics == null) return;
            var g = args.Graphics;
            var hospital = Config.GetHospitalInfo();
            float y = 50, left = 60;

            using var fH1 = new Font("Yu Gothic", 16, FontStyle.Bold);
            using var fH2 = new Font("Yu Gothic", 12, FontStyle.Bold);
            using var fBody = new Font("Yu Gothic", 10);

            g.DrawString(hospital.Name, fH1, Brushes.Black, left, y); y += 30;
            g.DrawString($"{hospital.Address} | {hospital.Contact}", fBody, Brushes.DimGray, left, y); y += 40;
            g.DrawString("PATIENT DISCHARGE SUMMARY & FINAL STATEMENT", fH2, Brushes.Black, left, y); y += 35;

            g.DrawString($"Admission No: {_finalRecord.Admission.AdmissionNo}    Patient: {_finalRecord.Admission.PatientName}", fBody, Brushes.Black, left, y); y += 24;
            g.DrawString($"Room/Bed: {_finalRecord.Admission.RoomNo} {_finalRecord.Admission.BedNo}    Doctor: {_finalRecord.Admission.AttendingPhysician}", fBody, Brushes.Black, left, y); y += 24;
            g.DrawString($"Admitted: {_finalRecord.Admission.AdmitDate:MMM dd, yyyy HH:mm}    Discharged: {_finalRecord.Admission.DischargeDate:MMM dd, yyyy HH:mm}", fBody, Brushes.Black, left, y); y += 28;
            g.DrawString($"Diagnosis: {_finalRecord.Admission.Diagnosis}", fBody, Brushes.Black, left, y); y += 32;

            if (_finalRecord.Bill != null)
            {
                g.DrawString($"Total Billed: ₱{_finalRecord.Bill.TotalAmount:N2}   |   Paid: ₱{_finalRecord.Bill.AmountPaid:N2}   |   Balance: ₱{_finalRecord.Bill.Balance:N2}", fH2, Brushes.Black, left, y);
                y += 32;
            }

            if (!string.IsNullOrWhiteSpace(_finalRecord.Admission.DischargeSummary))
            {
                g.DrawString("Discharge Instructions / Summary:", fH2, Brushes.Black, left, y); y += 24;
                g.DrawString(_finalRecord.Admission.DischargeSummary, fBody, Brushes.Black, new RectangleF(left, y, 700, 120));
            }
        };

        using var preview = new PrintPreviewDialog { Document = doc, Width = 960, Height = 720, StartPosition = FormStartPosition.CenterParent };
        preview.ShowDialog(FindForm());
    }

    private sealed record AdmissionOption(int AdmissionId, string Label);
}