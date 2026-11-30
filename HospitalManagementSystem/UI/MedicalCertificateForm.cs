using System.Drawing.Printing;
using BusinessLogic;
using BusinessLogic.Controllers;
using Model;

namespace UI;

public sealed partial class MedicalCertificateForm : Form
{
    private readonly int _admissionId;
    private readonly AdmissionController _admissions;
    private MedicalCertificate? _currentCertificate;

    public MedicalCertificateForm(int admissionId)
    {
        _admissionId = admissionId;
        _admissions = new AdmissionController(Config.GetConnectionString());

        InitializeComponent();
        UITheme.Apply(this);
    }

    private void MedicalCertificateForm_Load(object? sender, EventArgs e)
    {
        try
        {
            var adm = _admissions.GetById(_admissionId);
            if (adm == null)
            {
                UIHelper.ShowWarning("Admission not found.", "Medical Certificate");
                Close();
                return;
            }

            _lblPatientInfo.Text = $"Patient: {adm.PatientName}   |   Admission No: {adm.AdmissionNo}";
            _txtDiagnosis.Text = adm.Diagnosis ?? string.Empty;
            _txtDoctorName.Text = adm.AttendingPhysician ?? string.Empty;
            _txtDoctorSpecialty.Text = adm.DoctorSpecialty ?? string.Empty;
        }
        catch (Exception ex)
        {
            UIHelper.HandleDatabaseError(ex, "loading admission details");
        }
    }

    private void BtnIssue_Click(object? sender, EventArgs e)
    {
        try
        {
            var adm = _admissions.GetById(_admissionId)
                ?? throw new ValidationException("Admission not found.");

            var cert = new MedicalCertificate
            {
                AdmissionID = _admissionId,
                PatientID = adm.PatientID,
                Diagnosis = _txtDiagnosis.Text,
                Recommendations = _txtRecommendations.Text,
                RestDays = Convert.ToInt32(_numRestDays.Value),
                Purpose = _txtPurpose.Text,
                DoctorName = _txtDoctorName.Text,
                DoctorSpecialty = _txtDoctorSpecialty.Text
            };

            _currentCertificate = _admissions.IssueMedicalCertificate(cert);
            _btnPrint.Enabled = true;
            UIHelper.ShowInfo($"Medical Certificate {_currentCertificate.CertificateNo} issued.", "Issued");
        }
        catch (Exception ex)
        {
            UIHelper.ShowServiceError(this, ex, "issuing medical certificate");
        }
    }

    private void BtnPrint_Click(object? sender, EventArgs e)
    {
        if (_currentCertificate == null) return;

        var doc = new PrintDocument { DocumentName = $"MedCert-{_currentCertificate.CertificateNo}" };
        doc.PrintPage += (_, args) =>
        {
            if (args.Graphics == null) return;
            var g = args.Graphics;
            var hospital = Config.GetHospitalInfo();
            float y = 60, left = 70;

            using var fHeader = new Font("Yu Gothic", 16, FontStyle.Bold);
            using var fSub = new Font("Yu Gothic", 10);
            using var fTitle = new Font("Yu Gothic", 14, FontStyle.Bold);
            using var fBody = new Font("Yu Gothic", 11);
            using var fBold = new Font("Yu Gothic", 11, FontStyle.Bold);

            g.DrawString(hospital.Name, fHeader, Brushes.Black, left, y); y += 28;
            g.DrawString($"{hospital.Address} | {hospital.Contact}", fSub, Brushes.DimGray, left, y); y += 45;

            g.DrawString("MEDICAL CERTIFICATE", fTitle, Brushes.Black, left + 180, y); y += 40;
            g.DrawString($"Certificate No: {_currentCertificate.CertificateNo}", fBold, Brushes.Black, left, y);
            g.DrawString($"Date Issued: {_currentCertificate.IssuedDate:MMMM dd, yyyy}", fBody, Brushes.Black, left + 380, y); y += 36;

            var bodyText =
                $"This is to certify that {_currentCertificate.PatientName} (Admission No: {_currentCertificate.AdmissionNo}) " +
                $"was examined and treated at this facility from {_currentCertificate.AdmitDate:MMM dd, yyyy} " +
                $"to {(_currentCertificate.DischargeDate.HasValue ? _currentCertificate.DischargeDate.Value.ToString("MMM dd, yyyy") : "Present")}.";

            g.DrawString(bodyText, fBody, Brushes.Black, new RectangleF(left, y, 680, 80)); y += 90;

            g.DrawString("Clinical Diagnosis:", fBold, Brushes.Black, left, y); y += 24;
            g.DrawString(_currentCertificate.Diagnosis, fBody, Brushes.Black, new RectangleF(left + 15, y, 665, 70)); y += 80;

            if (!string.IsNullOrWhiteSpace(_currentCertificate.Recommendations))
            {
                g.DrawString("Recommendations / Remarks:", fBold, Brushes.Black, left, y); y += 24;
                g.DrawString(_currentCertificate.Recommendations, fBody, Brushes.Black, new RectangleF(left + 15, y, 665, 70)); y += 80;
            }

            if (_currentCertificate.RestDays > 0)
            {
                g.DrawString($"Recommended Rest Period: {_currentCertificate.RestDays} day(s)", fBold, Brushes.Black, left, y); y += 30;
            }

            if (!string.IsNullOrWhiteSpace(_currentCertificate.Purpose))
            {
                g.DrawString($"Issued upon request for: {_currentCertificate.Purpose}", fBody, Brushes.Black, left, y); y += 50;
            }

            y += 50;
            g.DrawString($"Dr. {_currentCertificate.DoctorName}", fBold, Brushes.Black, left + 400, y); y += 22;
            if (!string.IsNullOrWhiteSpace(_currentCertificate.DoctorSpecialty))
                g.DrawString(_currentCertificate.DoctorSpecialty, fSub, Brushes.DimGray, left + 400, y);
        };

        using var preview = new PrintPreviewDialog { Document = doc, Width = 900, Height = 700, StartPosition = FormStartPosition.CenterParent };
        preview.ShowDialog(this);
    }
}