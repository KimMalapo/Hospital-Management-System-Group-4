namespace UI;

partial class DischargeUserControl
{
    private System.ComponentModel.IContainer? components = null;

    private System.Windows.Forms.Panel pnlMainHandler = null!;
    private System.Windows.Forms.Label lblTitle = null!;
    private System.Windows.Forms.Label lblSubtitle = null!;
    private System.Windows.Forms.GroupBox grpSelection = null!;
    private System.Windows.Forms.Label lblAdmission = null!;
    private System.Windows.Forms.ComboBox admissions = null!;
    private System.Windows.Forms.Label _eligibilityBanner = null!;
    private System.Windows.Forms.GroupBox grpDischargeAction = null!;
    private System.Windows.Forms.CheckBox _chkUseAgreement = null!;
    private System.Windows.Forms.GroupBox grpAgreement = null!;
    private System.Windows.Forms.Label lblGuarantorName = null!;
    private System.Windows.Forms.TextBox _txtGuarantorName = null!;
    private System.Windows.Forms.Label lblGuarantorRel = null!;
    private System.Windows.Forms.TextBox _txtGuarantorRelation = null!;
    private System.Windows.Forms.Label lblGuarantorContact = null!;
    private System.Windows.Forms.TextBox _txtGuarantorContact = null!;
    private System.Windows.Forms.Label lblPromisedDate = null!;
    private System.Windows.Forms.DateTimePicker _dtpPromisedDate = null!;
    private System.Windows.Forms.Label lblTerms = null!;
    private System.Windows.Forms.TextBox _txtTerms = null!;
    private System.Windows.Forms.Button btnSaveAgreement = null!;
    private System.Windows.Forms.Label lblSummary = null!;
    private System.Windows.Forms.TextBox _summary = null!;
    private System.Windows.Forms.GroupBox grpFinalRecord = null!;
    private System.Windows.Forms.Label _recordDetails = null!;
    private System.Windows.Forms.Label lblCharges = null!;
    private System.Windows.Forms.DataGridView _chargesGrid = null!;
    private System.Windows.Forms.Label lblPayments = null!;
    private System.Windows.Forms.DataGridView _paymentsGrid = null!;
    private System.Windows.Forms.Button btnDischarge = null!;
    private System.Windows.Forms.Button btnPrintRecord = null!;
    private System.Windows.Forms.Button btnMedCert = null!;

    protected override void Dispose(bool disposing)
    {
        if (disposing && (components != null))
            components.Dispose();
        base.Dispose(disposing);
    }

    private void InitializeComponent()
    {
        pnlMainHandler = new System.Windows.Forms.Panel();
        lblTitle = new System.Windows.Forms.Label();
        lblSubtitle = new System.Windows.Forms.Label();
        grpSelection = new System.Windows.Forms.GroupBox();
        lblAdmission = new System.Windows.Forms.Label();
        admissions = new System.Windows.Forms.ComboBox();
        _eligibilityBanner = new System.Windows.Forms.Label();
        grpDischargeAction = new System.Windows.Forms.GroupBox();
        _chkUseAgreement = new System.Windows.Forms.CheckBox();
        grpAgreement = new System.Windows.Forms.GroupBox();
        lblGuarantorName = new System.Windows.Forms.Label();
        _txtGuarantorName = new System.Windows.Forms.TextBox();
        lblGuarantorRel = new System.Windows.Forms.Label();
        _txtGuarantorRelation = new System.Windows.Forms.TextBox();
        lblGuarantorContact = new System.Windows.Forms.Label();
        _txtGuarantorContact = new System.Windows.Forms.TextBox();
        lblPromisedDate = new System.Windows.Forms.Label();
        _dtpPromisedDate = new System.Windows.Forms.DateTimePicker();
        lblTerms = new System.Windows.Forms.Label();
        _txtTerms = new System.Windows.Forms.TextBox();
        btnSaveAgreement = new System.Windows.Forms.Button();
        lblSummary = new System.Windows.Forms.Label();
        _summary = new System.Windows.Forms.TextBox();
        grpFinalRecord = new System.Windows.Forms.GroupBox();
        _recordDetails = new System.Windows.Forms.Label();
        lblCharges = new System.Windows.Forms.Label();
        _chargesGrid = new System.Windows.Forms.DataGridView();
        lblPayments = new System.Windows.Forms.Label();
        _paymentsGrid = new System.Windows.Forms.DataGridView();
        btnDischarge = new System.Windows.Forms.Button();
        btnPrintRecord = new System.Windows.Forms.Button();
        btnMedCert = new System.Windows.Forms.Button();

        pnlMainHandler.SuspendLayout();
        grpSelection.SuspendLayout();
        grpDischargeAction.SuspendLayout();
        grpAgreement.SuspendLayout();
        grpFinalRecord.SuspendLayout();
        ((System.ComponentModel.ISupportInitialize)_chargesGrid).BeginInit();
        ((System.ComponentModel.ISupportInitialize)_paymentsGrid).BeginInit();
        SuspendLayout();

        // pnlMainHandler
        pnlMainHandler.BackColor = System.Drawing.SystemColors.ControlLight;
        pnlMainHandler.Controls.Add(lblTitle);
        pnlMainHandler.Controls.Add(lblSubtitle);
        pnlMainHandler.Controls.Add(grpSelection);
        pnlMainHandler.Controls.Add(grpDischargeAction);
        pnlMainHandler.Controls.Add(grpFinalRecord);
        pnlMainHandler.Controls.Add(btnDischarge);
        pnlMainHandler.Controls.Add(btnPrintRecord);
        pnlMainHandler.Controls.Add(btnMedCert);
        pnlMainHandler.Location = new System.Drawing.Point(1, 2);
        pnlMainHandler.Name = "pnlMainHandler";
        pnlMainHandler.Size = new System.Drawing.Size(1490, 970);

        // lblTitle
        lblTitle.AutoSize = true;
        lblTitle.Font = new System.Drawing.Font("Yu Gothic", 24F, System.Drawing.FontStyle.Bold);
        lblTitle.Location = new System.Drawing.Point(35, 20);
        lblTitle.Text = "Patient Discharge & Final Record";

        // lblSubtitle
        lblSubtitle.AutoSize = true;
        lblSubtitle.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblSubtitle.ForeColor = System.Drawing.Color.FromArgb(100, 116, 139);
        lblSubtitle.Location = new System.Drawing.Point(38, 66);
        lblSubtitle.Text = "Verify billing clearance or record a promissory payment agreement, complete discharge, and print final clinical records.";

        // grpSelection
        grpSelection.BackColor = System.Drawing.Color.WhiteSmoke;
        grpSelection.Controls.Add(lblAdmission);
        grpSelection.Controls.Add(admissions);
        grpSelection.Controls.Add(_eligibilityBanner);
        grpSelection.Font = new System.Drawing.Font("Yu Gothic Medium", 12F, System.Drawing.FontStyle.Bold);
        grpSelection.Location = new System.Drawing.Point(35, 100);
        grpSelection.Size = new System.Drawing.Size(1415, 110);
        grpSelection.TabStop = false;
        grpSelection.Text = "Select Admission";

        lblAdmission.AutoSize = true;
        lblAdmission.Font = new System.Drawing.Font("Yu Gothic", 11F);
        lblAdmission.Location = new System.Drawing.Point(25, 45);
        lblAdmission.Text = "Admission:";

        admissions.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
        admissions.Font = new System.Drawing.Font("Yu Gothic", 11F);
        admissions.Location = new System.Drawing.Point(130, 41);
        admissions.Name = "_admissions";
        admissions.Size = new System.Drawing.Size(520, 27);
        admissions.SelectedIndexChanged += Admissions_SelectedIndexChanged;

        _eligibilityBanner.BackColor = System.Drawing.Color.White;
        _eligibilityBanner.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
        _eligibilityBanner.Font = new System.Drawing.Font("Yu Gothic Medium", 11F, System.Drawing.FontStyle.Bold);
        _eligibilityBanner.Location = new System.Drawing.Point(675, 34);
        _eligibilityBanner.Name = "_eligibilityBanner";
        _eligibilityBanner.Padding = new System.Windows.Forms.Padding(10, 0, 10, 0);
        _eligibilityBanner.Size = new System.Drawing.Size(715, 52);
        _eligibilityBanner.Text = "Select an admission to check discharge eligibility.";
        _eligibilityBanner.TextAlign = System.Drawing.ContentAlignment.MiddleLeft;

        // grpDischargeAction (Left Card)
        grpDischargeAction.BackColor = System.Drawing.Color.WhiteSmoke;
        grpDischargeAction.Controls.Add(_chkUseAgreement);
        grpDischargeAction.Controls.Add(grpAgreement);
        grpDischargeAction.Controls.Add(lblSummary);
        grpDischargeAction.Controls.Add(_summary);
        grpDischargeAction.Font = new System.Drawing.Font("Yu Gothic Medium", 12F, System.Drawing.FontStyle.Bold);
        grpDischargeAction.Location = new System.Drawing.Point(35, 225);
        grpDischargeAction.Size = new System.Drawing.Size(610, 635);
        grpDischargeAction.TabStop = false;
        grpDischargeAction.Text = "Discharge Clearance & Summary";

        _chkUseAgreement.AutoSize = true;
        _chkUseAgreement.Font = new System.Drawing.Font("Yu Gothic Medium", 10.5F, System.Drawing.FontStyle.Bold);
        _chkUseAgreement.ForeColor = System.Drawing.Color.FromArgb(30, 64, 175);
        _chkUseAgreement.Location = new System.Drawing.Point(22, 38);
        _chkUseAgreement.Text = "Enable Promissory Payment Agreement (For Unpaid Balance)";
        _chkUseAgreement.CheckedChanged += ChkUseAgreement_CheckedChanged;

        grpAgreement.BackColor = System.Drawing.Color.White;
        grpAgreement.Controls.Add(lblGuarantorName);
        grpAgreement.Controls.Add(_txtGuarantorName);
        grpAgreement.Controls.Add(lblGuarantorRel);
        grpAgreement.Controls.Add(_txtGuarantorRelation);
        grpAgreement.Controls.Add(lblGuarantorContact);
        grpAgreement.Controls.Add(_txtGuarantorContact);
        grpAgreement.Controls.Add(lblPromisedDate);
        grpAgreement.Controls.Add(_dtpPromisedDate);
        grpAgreement.Controls.Add(lblTerms);
        grpAgreement.Controls.Add(_txtTerms);
        grpAgreement.Controls.Add(btnSaveAgreement);
        grpAgreement.Enabled = false;
        grpAgreement.Font = new System.Drawing.Font("Yu Gothic Medium", 10.5F, System.Drawing.FontStyle.Bold);
        grpAgreement.Location = new System.Drawing.Point(22, 72);
        grpAgreement.Size = new System.Drawing.Size(565, 320);
        grpAgreement.TabStop = false;
        grpAgreement.Text = "Promissory Agreement Details";

        lblGuarantorName.AutoSize = true;
        lblGuarantorName.Font = new System.Drawing.Font("Yu Gothic", 10F);
        lblGuarantorName.Location = new System.Drawing.Point(16, 28);
        lblGuarantorName.Text = "Guarantor Full Name *";

        _txtGuarantorName.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _txtGuarantorName.Location = new System.Drawing.Point(16, 50);
        _txtGuarantorName.MaxLength = 200;
        _txtGuarantorName.Size = new System.Drawing.Size(260, 30);

        lblGuarantorRel.AutoSize = true;
        lblGuarantorRel.Font = new System.Drawing.Font("Yu Gothic", 10F);
        lblGuarantorRel.Location = new System.Drawing.Point(290, 28);
        lblGuarantorRel.Text = "Relationship";

        _txtGuarantorRelation.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _txtGuarantorRelation.Location = new System.Drawing.Point(290, 50);
        _txtGuarantorRelation.MaxLength = 100;
        _txtGuarantorRelation.Size = new System.Drawing.Size(255, 30);

        lblGuarantorContact.AutoSize = true;
        lblGuarantorContact.Font = new System.Drawing.Font("Yu Gothic", 10F);
        lblGuarantorContact.Location = new System.Drawing.Point(16, 90);
        lblGuarantorContact.Text = "Guarantor Contact *";

        _txtGuarantorContact.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _txtGuarantorContact.Location = new System.Drawing.Point(16, 112);
        _txtGuarantorContact.MaxLength = 50;
        _txtGuarantorContact.Size = new System.Drawing.Size(260, 30);

        lblPromisedDate.AutoSize = true;
        lblPromisedDate.Font = new System.Drawing.Font("Yu Gothic", 10F);
        lblPromisedDate.Location = new System.Drawing.Point(290, 90);
        lblPromisedDate.Text = "Promised Pay Date *";

        _dtpPromisedDate.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _dtpPromisedDate.Format = System.Windows.Forms.DateTimePickerFormat.Short;
        _dtpPromisedDate.Location = new System.Drawing.Point(290, 112);
        _dtpPromisedDate.Size = new System.Drawing.Size(255, 30);

        lblTerms.AutoSize = true;
        lblTerms.Font = new System.Drawing.Font("Yu Gothic", 10F);
        lblTerms.Location = new System.Drawing.Point(16, 152);
        lblTerms.Text = "Agreement Terms / Payment Schedule";

        _txtTerms.Font = new System.Drawing.Font("Yu Gothic", 10F);
        _txtTerms.Location = new System.Drawing.Point(16, 174);
        _txtTerms.MaxLength = 1000;
        _txtTerms.Multiline = true;
        _txtTerms.Size = new System.Drawing.Size(529, 82);

        btnSaveAgreement.BackColor = System.Drawing.Color.LightSkyBlue;
        btnSaveAgreement.Font = new System.Drawing.Font("Yu Gothic Medium", 10.5F, System.Drawing.FontStyle.Bold);
        btnSaveAgreement.Location = new System.Drawing.Point(345, 268);
        btnSaveAgreement.Name = "btnSaveAgreement";
        btnSaveAgreement.Size = new System.Drawing.Size(200, 38);
        btnSaveAgreement.Text = "Save Agreement";
        btnSaveAgreement.Click += BtnSaveAgreement_Click;

        lblSummary.AutoSize = true;
        lblSummary.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblSummary.Location = new System.Drawing.Point(22, 408);
        lblSummary.Text = "Final Discharge Summary & Home Instructions (Optional):";

        _summary.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _summary.Location = new System.Drawing.Point(22, 434);
        _summary.MaxLength = 1000;
        _summary.Multiline = true;
        _summary.ScrollBars = System.Windows.Forms.ScrollBars.Vertical;
        _summary.Size = new System.Drawing.Size(565, 180);

        // grpFinalRecord (Right Card)
        grpFinalRecord.BackColor = System.Drawing.Color.WhiteSmoke;
        grpFinalRecord.Controls.Add(_recordDetails);
        grpFinalRecord.Controls.Add(lblCharges);
        grpFinalRecord.Controls.Add(_chargesGrid);
        grpFinalRecord.Controls.Add(lblPayments);
        grpFinalRecord.Controls.Add(_paymentsGrid);
        grpFinalRecord.Font = new System.Drawing.Font("Yu Gothic Medium", 12F, System.Drawing.FontStyle.Bold);
        grpFinalRecord.Location = new System.Drawing.Point(665, 225);
        grpFinalRecord.Size = new System.Drawing.Size(785, 635);
        grpFinalRecord.TabStop = false;
        grpFinalRecord.Text = "Statement & Final Record Preview";

        _recordDetails.BackColor = System.Drawing.Color.White;
        _recordDetails.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
        _recordDetails.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _recordDetails.Location = new System.Drawing.Point(22, 36);
        _recordDetails.Padding = new System.Windows.Forms.Padding(12);
        _recordDetails.Size = new System.Drawing.Size(740, 145);
        _recordDetails.Text = "Admission and billing summary will appear here.";

        lblCharges.AutoSize = true;
        lblCharges.Font = new System.Drawing.Font("Yu Gothic Medium", 10.5F, System.Drawing.FontStyle.Bold);
        lblCharges.Location = new System.Drawing.Point(22, 192);
        lblCharges.Text = "Itemized Charges";

        _chargesGrid.AllowUserToAddRows = false;
        _chargesGrid.AllowUserToDeleteRows = false;
        _chargesGrid.AutoSizeColumnsMode = System.Windows.Forms.DataGridViewAutoSizeColumnsMode.Fill;
        _chargesGrid.BackgroundColor = System.Drawing.Color.White;
        _chargesGrid.Location = new System.Drawing.Point(22, 218);
        _chargesGrid.ReadOnly = true;
        _chargesGrid.RowHeadersVisible = false;
        _chargesGrid.Size = new System.Drawing.Size(740, 190);

        lblPayments.AutoSize = true;
        lblPayments.Font = new System.Drawing.Font("Yu Gothic Medium", 10.5F, System.Drawing.FontStyle.Bold);
        lblPayments.Location = new System.Drawing.Point(22, 420);
        lblPayments.Text = "Recorded Payments";

        _paymentsGrid.AllowUserToAddRows = false;
        _paymentsGrid.AllowUserToDeleteRows = false;
        _paymentsGrid.AutoSizeColumnsMode = System.Windows.Forms.DataGridViewAutoSizeColumnsMode.Fill;
        _paymentsGrid.BackgroundColor = System.Drawing.Color.White;
        _paymentsGrid.Location = new System.Drawing.Point(22, 446);
        _paymentsGrid.ReadOnly = true;
        _paymentsGrid.RowHeadersVisible = false;
        _paymentsGrid.Size = new System.Drawing.Size(740, 170);

        // Bottom Action Buttons
        btnDischarge.BackColor = System.Drawing.Color.LightGreen;
        btnDischarge.Enabled = false;
        btnDischarge.Font = new System.Drawing.Font("Yu Gothic Medium", 12F, System.Drawing.FontStyle.Bold);
        btnDischarge.Location = new System.Drawing.Point(35, 880);
        btnDischarge.Name = "btnSaveDischarge";
        btnDischarge.Size = new System.Drawing.Size(280, 60);
        btnDischarge.Text = "Complete Discharge";
        btnDischarge.Click += BtnDischarge_Click;

        btnPrintRecord.BackColor = System.Drawing.Color.LightSteelBlue;
        btnPrintRecord.Enabled = false;
        btnPrintRecord.Font = new System.Drawing.Font("Yu Gothic Medium", 12F, System.Drawing.FontStyle.Bold);
        btnPrintRecord.Location = new System.Drawing.Point(335, 880);
        btnPrintRecord.Name = "btnPrintRecord";
        btnPrintRecord.Size = new System.Drawing.Size(260, 60);
        btnPrintRecord.Text = "Print Final Record";
        btnPrintRecord.Click += BtnPrintRecord_Click;

        btnMedCert.Font = new System.Drawing.Font("Yu Gothic Medium", 12F, System.Drawing.FontStyle.Bold);
        btnMedCert.Location = new System.Drawing.Point(615, 880);
        btnMedCert.Name = "btnMedCert";
        btnMedCert.Size = new System.Drawing.Size(260, 60);
        btnMedCert.Text = "Issue Medical Certificate";
        btnMedCert.Click += BtnMedCert_Click;

        // DischargeUserControl
        AutoScaleDimensions = new System.Drawing.SizeF(7F, 15F);
        AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
        Controls.Add(pnlMainHandler);
        Name = "DischargeUserControl";
        Size = new System.Drawing.Size(1500, 979);
        Load += DischargeUserControl_Load;

        pnlMainHandler.ResumeLayout(false);
        pnlMainHandler.PerformLayout();
        grpSelection.ResumeLayout(false);
        grpSelection.PerformLayout();
        grpDischargeAction.ResumeLayout(false);
        grpDischargeAction.PerformLayout();
        grpAgreement.ResumeLayout(false);
        grpAgreement.PerformLayout();
        grpFinalRecord.ResumeLayout(false);
        grpFinalRecord.PerformLayout();
        ((System.ComponentModel.ISupportInitialize)_chargesGrid).EndInit();
        ((System.ComponentModel.ISupportInitialize)_paymentsGrid).EndInit();
        ResumeLayout(false);
    }
}