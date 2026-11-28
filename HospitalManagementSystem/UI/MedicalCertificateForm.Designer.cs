namespace UI;

partial class MedicalCertificateForm
{
    private System.ComponentModel.IContainer? components = null;

    private System.Windows.Forms.Panel pnlMain = null!;
    private System.Windows.Forms.Label lblTitle = null!;
    private System.Windows.Forms.Label _lblPatientInfo = null!;
    private System.Windows.Forms.GroupBox grpCert = null!;
    private System.Windows.Forms.Label lblDiag = null!;
    private System.Windows.Forms.TextBox _txtDiagnosis = null!;
    private System.Windows.Forms.Label lblRec = null!;
    private System.Windows.Forms.TextBox _txtRecommendations = null!;
    private System.Windows.Forms.Label lblRest = null!;
    private System.Windows.Forms.NumericUpDown _numRestDays = null!;
    private System.Windows.Forms.Label lblPurpose = null!;
    private System.Windows.Forms.TextBox _txtPurpose = null!;
    private System.Windows.Forms.Label lblDoc = null!;
    private System.Windows.Forms.TextBox _txtDoctorName = null!;
    private System.Windows.Forms.Label lblSpec = null!;
    private System.Windows.Forms.TextBox _txtDoctorSpecialty = null!;
    private System.Windows.Forms.Button _btnIssue = null!;
    private System.Windows.Forms.Button _btnPrint = null!;
    private System.Windows.Forms.Button _btnClose = null!;

    protected override void Dispose(bool disposing)
    {
        if (disposing && (components != null))
            components.Dispose();
        base.Dispose(disposing);
    }

    private void InitializeComponent()
    {
        pnlMain = new System.Windows.Forms.Panel();
        lblTitle = new System.Windows.Forms.Label();
        _lblPatientInfo = new System.Windows.Forms.Label();
        grpCert = new System.Windows.Forms.GroupBox();
        lblDiag = new System.Windows.Forms.Label();
        _txtDiagnosis = new System.Windows.Forms.TextBox();
        lblRec = new System.Windows.Forms.Label();
        _txtRecommendations = new System.Windows.Forms.TextBox();
        lblRest = new System.Windows.Forms.Label();
        _numRestDays = new System.Windows.Forms.NumericUpDown();
        lblPurpose = new System.Windows.Forms.Label();
        _txtPurpose = new System.Windows.Forms.TextBox();
        lblDoc = new System.Windows.Forms.Label();
        _txtDoctorName = new System.Windows.Forms.TextBox();
        lblSpec = new System.Windows.Forms.Label();
        _txtDoctorSpecialty = new System.Windows.Forms.TextBox();
        _btnIssue = new System.Windows.Forms.Button();
        _btnPrint = new System.Windows.Forms.Button();
        _btnClose = new System.Windows.Forms.Button();

        pnlMain.SuspendLayout();
        grpCert.SuspendLayout();
        ((System.ComponentModel.ISupportInitialize)_numRestDays).BeginInit();
        SuspendLayout();

        pnlMain.BackColor = System.Drawing.SystemColors.ControlLight;
        pnlMain.Controls.Add(lblTitle);
        pnlMain.Controls.Add(_lblPatientInfo);
        pnlMain.Controls.Add(grpCert);
        pnlMain.Controls.Add(_btnIssue);
        pnlMain.Controls.Add(_btnPrint);
        pnlMain.Controls.Add(_btnClose);
        pnlMain.Dock = System.Windows.Forms.DockStyle.Fill;
        pnlMain.Size = new System.Drawing.Size(740, 620);

        lblTitle.AutoSize = true;
        lblTitle.Font = new System.Drawing.Font("Yu Gothic", 18F, System.Drawing.FontStyle.Bold);
        lblTitle.Location = new System.Drawing.Point(25, 18);
        lblTitle.Text = "Issue Medical Certificate";

        _lblPatientInfo.BackColor = System.Drawing.Color.FromArgb(239, 246, 255);
        _lblPatientInfo.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
        _lblPatientInfo.Font = new System.Drawing.Font("Yu Gothic Medium", 10.5F, System.Drawing.FontStyle.Bold);
        _lblPatientInfo.ForeColor = System.Drawing.Color.FromArgb(30, 64, 175);
        _lblPatientInfo.Location = new System.Drawing.Point(25, 62);
        _lblPatientInfo.Padding = new System.Windows.Forms.Padding(10, 0, 10, 0);
        _lblPatientInfo.Size = new System.Drawing.Size(690, 38);
        _lblPatientInfo.TextAlign = System.Drawing.ContentAlignment.MiddleLeft;

        grpCert.BackColor = System.Drawing.Color.WhiteSmoke;
        grpCert.Controls.Add(lblDiag);
        grpCert.Controls.Add(_txtDiagnosis);
        grpCert.Controls.Add(lblRec);
        grpCert.Controls.Add(_txtRecommendations);
        grpCert.Controls.Add(lblRest);
        grpCert.Controls.Add(_numRestDays);
        grpCert.Controls.Add(lblPurpose);
        grpCert.Controls.Add(_txtPurpose);
        grpCert.Controls.Add(lblDoc);
        grpCert.Controls.Add(_txtDoctorName);
        grpCert.Controls.Add(lblSpec);
        grpCert.Controls.Add(_txtDoctorSpecialty);
        grpCert.Font = new System.Drawing.Font("Yu Gothic Medium", 11F, System.Drawing.FontStyle.Bold);
        grpCert.Location = new System.Drawing.Point(25, 112);
        grpCert.Size = new System.Drawing.Size(690, 425);
        grpCert.TabStop = false;
        grpCert.Text = "Clinical Findings & Certification";

        lblDiag.AutoSize = true;
        lblDiag.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblDiag.Location = new System.Drawing.Point(20, 34);
        lblDiag.Text = "Final Diagnosis *";

        _txtDiagnosis.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _txtDiagnosis.Location = new System.Drawing.Point(20, 58);
        _txtDiagnosis.MaxLength = 1000;
        _txtDiagnosis.Multiline = true;
        _txtDiagnosis.Size = new System.Drawing.Size(650, 74);

        lblRec.AutoSize = true;
        lblRec.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblRec.Location = new System.Drawing.Point(20, 144);
        lblRec.Text = "Medical Recommendations / Remarks";

        _txtRecommendations.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _txtRecommendations.Location = new System.Drawing.Point(20, 168);
        _txtRecommendations.MaxLength = 1000;
        _txtRecommendations.Multiline = true;
        _txtRecommendations.Size = new System.Drawing.Size(650, 74);

        lblRest.AutoSize = true;
        lblRest.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblRest.Location = new System.Drawing.Point(20, 256);
        lblRest.Text = "Recommended Rest Days";

        _numRestDays.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _numRestDays.Location = new System.Drawing.Point(20, 280);
        _numRestDays.Maximum = 365;
        _numRestDays.Minimum = 0;
        _numRestDays.Size = new System.Drawing.Size(220, 30);
        _numRestDays.Value = 3;

        lblPurpose.AutoSize = true;
        lblPurpose.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblPurpose.Location = new System.Drawing.Point(260, 256);
        lblPurpose.Text = "Purpose of Issuance";

        _txtPurpose.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _txtPurpose.Location = new System.Drawing.Point(260, 280);
        _txtPurpose.MaxLength = 300;
        _txtPurpose.PlaceholderText = "e.g., Employment / School / Insurance Claim";
        _txtPurpose.Size = new System.Drawing.Size(410, 30);

        lblDoc.AutoSize = true;
        lblDoc.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblDoc.Location = new System.Drawing.Point(20, 326);
        lblDoc.Text = "Certifying Physician *";

        _txtDoctorName.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _txtDoctorName.Location = new System.Drawing.Point(20, 350);
        _txtDoctorName.MaxLength = 200;
        _txtDoctorName.Size = new System.Drawing.Size(340, 30);

        lblSpec.AutoSize = true;
        lblSpec.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblSpec.Location = new System.Drawing.Point(380, 326);
        lblSpec.Text = "Physician Specialty";

        _txtDoctorSpecialty.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _txtDoctorSpecialty.Location = new System.Drawing.Point(380, 350);
        _txtDoctorSpecialty.MaxLength = 100;
        _txtDoctorSpecialty.Size = new System.Drawing.Size(290, 30);

        _btnIssue.BackColor = System.Drawing.Color.LightGreen;
        _btnIssue.Font = new System.Drawing.Font("Yu Gothic Medium", 11F, System.Drawing.FontStyle.Bold);
        _btnIssue.Location = new System.Drawing.Point(25, 555);
        _btnIssue.Name = "btnSaveCertificate";
        _btnIssue.Size = new System.Drawing.Size(220, 46);
        _btnIssue.Text = "Issue Certificate";
        _btnIssue.Click += BtnIssue_Click;

        _btnPrint.BackColor = System.Drawing.Color.LightSteelBlue;
        _btnPrint.Enabled = false;
        _btnPrint.Font = new System.Drawing.Font("Yu Gothic Medium", 11F, System.Drawing.FontStyle.Bold);
        _btnPrint.Location = new System.Drawing.Point(260, 555);
        _btnPrint.Name = "btnPrintCertificate";
        _btnPrint.Size = new System.Drawing.Size(200, 46);
        _btnPrint.Text = "Print Preview";
        _btnPrint.Click += BtnPrint_Click;

        _btnClose.DialogResult = System.Windows.Forms.DialogResult.Cancel;
        _btnClose.Font = new System.Drawing.Font("Yu Gothic Medium", 11F, System.Drawing.FontStyle.Bold);
        _btnClose.Location = new System.Drawing.Point(475, 555);
        _btnClose.Name = "btnCancel";
        _btnClose.Size = new System.Drawing.Size(140, 46);
        _btnClose.Text = "Close";

        AutoScaleDimensions = new System.Drawing.SizeF(7F, 15F);
        AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
        CancelButton = _btnClose;
        ClientSize = new System.Drawing.Size(740, 620);
        Controls.Add(pnlMain);
        FormBorderStyle = System.Windows.Forms.FormBorderStyle.FixedDialog;
        MaximizeBox = false;
        MinimizeBox = false;
        Name = "MedicalCertificateForm";
        StartPosition = System.Windows.Forms.FormStartPosition.CenterParent;
        Text = "Medical Certificate";
        Load += MedicalCertificateForm_Load;

        pnlMain.ResumeLayout(false);
        pnlMain.PerformLayout();
        grpCert.ResumeLayout(false);
        grpCert.PerformLayout();
        ((System.ComponentModel.ISupportInitialize)_numRestDays).EndInit();
        ResumeLayout(false);
    }
}