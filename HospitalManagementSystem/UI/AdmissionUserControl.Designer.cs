namespace UI;

partial class AdmissionUserControl
{
    private System.ComponentModel.IContainer? components = null;

    private System.Windows.Forms.Panel pnlMainHandler = null!;
    private System.Windows.Forms.Label lblTitle = null!;
    private System.Windows.Forms.Label lblSubtitle = null!;
    private System.Windows.Forms.GroupBox grpPatient = null!;
    private System.Windows.Forms.CheckBox _chkUnknown = null!;
    private System.Windows.Forms.Label lblSearchPatient = null!;
    private System.Windows.Forms.TextBox _patientSearch = null!;
    private System.Windows.Forms.DataGridView _patientsGrid = null!;
    private System.Windows.Forms.DataGridViewTextBoxColumn colPatId = null!;
    private System.Windows.Forms.DataGridViewTextBoxColumn colPatName = null!;
    private System.Windows.Forms.DataGridViewTextBoxColumn colPatGender = null!;
    private System.Windows.Forms.DataGridViewTextBoxColumn colPatContact = null!;
    private System.Windows.Forms.Label _selectedPatient = null!;
    private System.Windows.Forms.GroupBox grpDetails = null!;
    private System.Windows.Forms.Label lblRoom = null!;
    private System.Windows.Forms.ComboBox _rooms = null!;
    private System.Windows.Forms.Label lblBed = null!;
    private System.Windows.Forms.ComboBox _beds = null!;
    private System.Windows.Forms.Label lblDepartment = null!;
    private System.Windows.Forms.ComboBox _departments = null!;
    private System.Windows.Forms.Label lblAdmitDate = null!;
    private System.Windows.Forms.DateTimePicker _admitDate = null!;
    private System.Windows.Forms.Label lblSpecialty = null!;
    private System.Windows.Forms.ComboBox _specialties = null!;
    private System.Windows.Forms.Label lblDoctor = null!;
    private System.Windows.Forms.ComboBox _doctors = null!;
    private System.Windows.Forms.Label lblNurse = null!;
    private System.Windows.Forms.ComboBox _nurses = null!;
    private System.Windows.Forms.Label lblDiagCode = null!;
    private System.Windows.Forms.ComboBox _diagnoses = null!;
    private System.Windows.Forms.Label lblSymptoms = null!;
    private System.Windows.Forms.TextBox _symptoms = null!;
    private System.Windows.Forms.Label lblDiagnosis = null!;
    private System.Windows.Forms.TextBox _diagnosisText = null!;
    private System.Windows.Forms.GroupBox grpCompanion = null!;
    private System.Windows.Forms.Label lblCompName = null!;
    private System.Windows.Forms.TextBox _compName = null!;
    private System.Windows.Forms.Label lblCompContact = null!;
    private System.Windows.Forms.TextBox _compContact = null!;
    private System.Windows.Forms.Label lblCompRel = null!;
    private System.Windows.Forms.ComboBox _compRelation = null!;
    private System.Windows.Forms.TextBox _compOther = null!;
    private System.Windows.Forms.Label lblReason = null!;
    private System.Windows.Forms.TextBox _reason = null!;
    private System.Windows.Forms.Label _status = null!;
    private System.Windows.Forms.Button btnAdmit = null!;
    private System.Windows.Forms.Button btnClear = null!;
    private System.Windows.Forms.Timer _patientSearchTimer = null!;

    protected override void Dispose(bool disposing)
    {
        if (disposing && (components != null))
            components.Dispose();
        base.Dispose(disposing);
    }

    private void InitializeComponent()
    {
        components = new System.ComponentModel.Container();
        pnlMainHandler = new System.Windows.Forms.Panel();
        lblTitle = new System.Windows.Forms.Label();
        lblSubtitle = new System.Windows.Forms.Label();
        grpPatient = new System.Windows.Forms.GroupBox();
        _chkUnknown = new System.Windows.Forms.CheckBox();
        lblSearchPatient = new System.Windows.Forms.Label();
        _patientSearch = new System.Windows.Forms.TextBox();
        _patientsGrid = new System.Windows.Forms.DataGridView();
        colPatId = new System.Windows.Forms.DataGridViewTextBoxColumn();
        colPatName = new System.Windows.Forms.DataGridViewTextBoxColumn();
        colPatGender = new System.Windows.Forms.DataGridViewTextBoxColumn();
        colPatContact = new System.Windows.Forms.DataGridViewTextBoxColumn();
        _selectedPatient = new System.Windows.Forms.Label();
        grpDetails = new System.Windows.Forms.GroupBox();
        lblRoom = new System.Windows.Forms.Label();
        _rooms = new System.Windows.Forms.ComboBox();
        lblBed = new System.Windows.Forms.Label();
        _beds = new System.Windows.Forms.ComboBox();
        lblDepartment = new System.Windows.Forms.Label();
        _departments = new System.Windows.Forms.ComboBox();
        lblAdmitDate = new System.Windows.Forms.Label();
        _admitDate = new System.Windows.Forms.DateTimePicker();
        lblSpecialty = new System.Windows.Forms.Label();
        _specialties = new System.Windows.Forms.ComboBox();
        lblDoctor = new System.Windows.Forms.Label();
        _doctors = new System.Windows.Forms.ComboBox();
        lblNurse = new System.Windows.Forms.Label();
        _nurses = new System.Windows.Forms.ComboBox();
        lblDiagCode = new System.Windows.Forms.Label();
        _diagnoses = new System.Windows.Forms.ComboBox();
        lblSymptoms = new System.Windows.Forms.Label();
        _symptoms = new System.Windows.Forms.TextBox();
        lblDiagnosis = new System.Windows.Forms.Label();
        _diagnosisText = new System.Windows.Forms.TextBox();
        grpCompanion = new System.Windows.Forms.GroupBox();
        lblCompName = new System.Windows.Forms.Label();
        _compName = new System.Windows.Forms.TextBox();
        lblCompContact = new System.Windows.Forms.Label();
        _compContact = new System.Windows.Forms.TextBox();
        lblCompRel = new System.Windows.Forms.Label();
        _compRelation = new System.Windows.Forms.ComboBox();
        _compOther = new System.Windows.Forms.TextBox();
        lblReason = new System.Windows.Forms.Label();
        _reason = new System.Windows.Forms.TextBox();
        _status = new System.Windows.Forms.Label();
        btnAdmit = new System.Windows.Forms.Button();
        btnClear = new System.Windows.Forms.Button();
        _patientSearchTimer = new System.Windows.Forms.Timer(components);

        pnlMainHandler.SuspendLayout();
        grpPatient.SuspendLayout();
        ((System.ComponentModel.ISupportInitialize)_patientsGrid).BeginInit();
        grpDetails.SuspendLayout();
        grpCompanion.SuspendLayout();
        SuspendLayout();

        // pnlMainHandler
        pnlMainHandler.BackColor = System.Drawing.SystemColors.ControlLight;
        pnlMainHandler.Controls.Add(lblTitle);
        pnlMainHandler.Controls.Add(lblSubtitle);
        pnlMainHandler.Controls.Add(grpPatient);
        pnlMainHandler.Controls.Add(grpDetails);
        pnlMainHandler.Controls.Add(btnAdmit);
        pnlMainHandler.Controls.Add(btnClear);
        pnlMainHandler.Location = new System.Drawing.Point(1, 2);
        pnlMainHandler.Name = "pnlMainHandler";
        pnlMainHandler.Size = new System.Drawing.Size(1490, 970);
        pnlMainHandler.TabIndex = 0;

        // lblTitle
        lblTitle.AutoSize = true;
        lblTitle.Font = new System.Drawing.Font("Yu Gothic", 24F, System.Drawing.FontStyle.Bold);
        lblTitle.Location = new System.Drawing.Point(35, 20);
        lblTitle.Name = "lblTitle";
        lblTitle.Size = new System.Drawing.Size(260, 42);
        lblTitle.Text = "Admit Patient";

        // lblSubtitle
        lblSubtitle.AutoSize = true;
        lblSubtitle.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblSubtitle.ForeColor = System.Drawing.Color.FromArgb(100, 116, 139);
        lblSubtitle.Location = new System.Drawing.Point(38, 66);
        lblSubtitle.Name = "lblSubtitle";
        lblSubtitle.Size = new System.Drawing.Size(600, 19);
        lblSubtitle.Text = "Select a registered patient (or quick-register an emergency patient), assign room/bed, and record clinical details.";

        // grpPatient (Left Card)
        grpPatient.BackColor = System.Drawing.Color.WhiteSmoke;
        grpPatient.Controls.Add(_chkUnknown);
        grpPatient.Controls.Add(lblSearchPatient);
        grpPatient.Controls.Add(_patientSearch);
        grpPatient.Controls.Add(_patientsGrid);
        grpPatient.Controls.Add(_selectedPatient);
        grpPatient.Font = new System.Drawing.Font("Yu Gothic Medium", 12F, System.Drawing.FontStyle.Bold);
        grpPatient.Location = new System.Drawing.Point(35, 100);
        grpPatient.Name = "grpPatient";
        grpPatient.Size = new System.Drawing.Size(510, 760);
        grpPatient.TabStop = false;
        grpPatient.Text = "Step 1: Select Patient";

        _chkUnknown.AutoSize = true;
        _chkUnknown.Font = new System.Drawing.Font("Yu Gothic Medium", 10.5F, System.Drawing.FontStyle.Bold);
        _chkUnknown.ForeColor = System.Drawing.Color.FromArgb(180, 83, 9);
        _chkUnknown.Location = new System.Drawing.Point(20, 38);
        _chkUnknown.Name = "_chkUnknown";
        _chkUnknown.Text = "Emergency / Unknown Patient (Auto-register)";
        _chkUnknown.CheckedChanged += ChkUnknown_CheckedChanged;

        lblSearchPatient.AutoSize = true;
        lblSearchPatient.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblSearchPatient.Location = new System.Drawing.Point(20, 74);
        lblSearchPatient.Name = "lblSearchPatient";
        lblSearchPatient.Text = "Search Patient:";

        _patientSearch.Font = new System.Drawing.Font("Yu Gothic", 11F);
        _patientSearch.Location = new System.Drawing.Point(20, 98);
        _patientSearch.Name = "_patientSearch";
        _patientSearch.PlaceholderText = "Type name, contact number, or Patient ID...";
        _patientSearch.Size = new System.Drawing.Size(470, 31);
        _patientSearch.TextChanged += PatientSearch_TextChanged;

        _patientsGrid.AllowUserToAddRows = false;
        _patientsGrid.AllowUserToDeleteRows = false;
        _patientsGrid.AutoGenerateColumns = false;
        _patientsGrid.AutoSizeColumnsMode = System.Windows.Forms.DataGridViewAutoSizeColumnsMode.Fill;
        _patientsGrid.BackgroundColor = System.Drawing.Color.White;
        _patientsGrid.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
        _patientsGrid.Columns.AddRange(new System.Windows.Forms.DataGridViewColumn[] { colPatId, colPatName, colPatGender, colPatContact });
        _patientsGrid.Location = new System.Drawing.Point(20, 140);
        _patientsGrid.MultiSelect = false;
        _patientsGrid.Name = "_patientsGrid";
        _patientsGrid.ReadOnly = true;
        _patientsGrid.RowHeadersVisible = false;
        _patientsGrid.SelectionMode = System.Windows.Forms.DataGridViewSelectionMode.FullRowSelect;
        _patientsGrid.Size = new System.Drawing.Size(470, 545);
        _patientsGrid.SelectionChanged += PatientsGrid_SelectionChanged;

        colPatId.DataPropertyName = "PatientID";
        colPatId.FillWeight = 20F;
        colPatId.HeaderText = "ID";
        colPatId.Name = "PatientID";

        colPatName.DataPropertyName = "FullName";
        colPatName.FillWeight = 45F;
        colPatName.HeaderText = "Patient Name";
        colPatName.Name = "FullName";

        colPatGender.DataPropertyName = "Gender";
        colPatGender.FillWeight = 20F;
        colPatGender.HeaderText = "Gender";
        colPatGender.Name = "Gender";

        colPatContact.DataPropertyName = "ContactNumber";
        colPatContact.FillWeight = 35F;
        colPatContact.HeaderText = "Contact";
        colPatContact.Name = "ContactNumber";

        _selectedPatient.BackColor = System.Drawing.Color.FromArgb(239, 246, 255);
        _selectedPatient.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
        _selectedPatient.Font = new System.Drawing.Font("Yu Gothic Medium", 11F, System.Drawing.FontStyle.Bold);
        _selectedPatient.ForeColor = System.Drawing.Color.FromArgb(30, 64, 175);
        _selectedPatient.Location = new System.Drawing.Point(20, 698);
        _selectedPatient.Name = "_selectedPatient";
        _selectedPatient.Size = new System.Drawing.Size(470, 44);
        _selectedPatient.Text = "Selected: None";
        _selectedPatient.TextAlign = System.Drawing.ContentAlignment.MiddleLeft;

        // grpDetails (Right Card)
        grpDetails.BackColor = System.Drawing.Color.WhiteSmoke;
        grpDetails.Controls.Add(lblRoom);
        grpDetails.Controls.Add(_rooms);
        grpDetails.Controls.Add(lblBed);
        grpDetails.Controls.Add(_beds);
        grpDetails.Controls.Add(lblDepartment);
        grpDetails.Controls.Add(_departments);
        grpDetails.Controls.Add(lblAdmitDate);
        grpDetails.Controls.Add(_admitDate);
        grpDetails.Controls.Add(lblSpecialty);
        grpDetails.Controls.Add(_specialties);
        grpDetails.Controls.Add(lblDoctor);
        grpDetails.Controls.Add(_doctors);
        grpDetails.Controls.Add(lblNurse);
        grpDetails.Controls.Add(_nurses);
        grpDetails.Controls.Add(lblDiagCode);
        grpDetails.Controls.Add(_diagnoses);
        grpDetails.Controls.Add(lblSymptoms);
        grpDetails.Controls.Add(_symptoms);
        grpDetails.Controls.Add(lblDiagnosis);
        grpDetails.Controls.Add(_diagnosisText);
        grpDetails.Controls.Add(grpCompanion);
        grpDetails.Controls.Add(lblReason);
        grpDetails.Controls.Add(_reason);
        grpDetails.Controls.Add(_status);
        grpDetails.Font = new System.Drawing.Font("Yu Gothic Medium", 12F, System.Drawing.FontStyle.Bold);
        grpDetails.Location = new System.Drawing.Point(565, 100);
        grpDetails.Name = "grpDetails";
        grpDetails.Size = new System.Drawing.Size(885, 760);
        grpDetails.TabStop = false;
        grpDetails.Text = "Step 2: Room Assignment, Clinical Staff & Companion";

        // Row 1: Room & Bed
        lblRoom.AutoSize = true;
        lblRoom.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblRoom.Location = new System.Drawing.Point(25, 38);
        lblRoom.Text = "Room *";

        _rooms.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
        _rooms.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _rooms.Location = new System.Drawing.Point(25, 62);
        _rooms.Name = "_rooms";
        _rooms.Size = new System.Drawing.Size(480, 27);
        _rooms.SelectedIndexChanged += Rooms_SelectedIndexChanged;

        lblBed.AutoSize = true;
        lblBed.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblBed.Location = new System.Drawing.Point(525, 38);
        lblBed.Text = "Bed Number";

        _beds.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
        _beds.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _beds.Location = new System.Drawing.Point(525, 62);
        _beds.Name = "_beds";
        _beds.Size = new System.Drawing.Size(335, 27);

        // Row 2: Department & Admit Date
        lblDepartment.AutoSize = true;
        lblDepartment.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblDepartment.Location = new System.Drawing.Point(25, 102);
        lblDepartment.Text = "Department *";

        _departments.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
        _departments.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _departments.Location = new System.Drawing.Point(25, 126);
        _departments.Name = "_departments";
        _departments.Size = new System.Drawing.Size(480, 27);

        lblAdmitDate.AutoSize = true;
        lblAdmitDate.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblAdmitDate.Location = new System.Drawing.Point(525, 102);
        lblAdmitDate.Text = "Admit Date & Time *";

        _admitDate.CustomFormat = "yyyy-MM-dd HH:mm";
        _admitDate.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _admitDate.Format = System.Windows.Forms.DateTimePickerFormat.Custom;
        _admitDate.Location = new System.Drawing.Point(525, 126);
        _admitDate.Name = "_admitDate";
        _admitDate.Size = new System.Drawing.Size(335, 30);

        // Row 3: Specialty & Doctor
        lblSpecialty.AutoSize = true;
        lblSpecialty.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblSpecialty.Location = new System.Drawing.Point(25, 168);
        lblSpecialty.Text = "Doctor Specialty Filter";

        _specialties.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
        _specialties.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _specialties.Location = new System.Drawing.Point(25, 192);
        _specialties.Name = "_specialties";
        _specialties.Size = new System.Drawing.Size(340, 27);
        _specialties.SelectedIndexChanged += Specialties_SelectedIndexChanged;

        lblDoctor.AutoSize = true;
        lblDoctor.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblDoctor.Location = new System.Drawing.Point(385, 168);
        lblDoctor.Text = "Attending Doctor *";

        _doctors.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
        _doctors.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _doctors.Location = new System.Drawing.Point(385, 192);
        _doctors.Name = "_doctors";
        _doctors.Size = new System.Drawing.Size(475, 27);

        // Row 4: Nurse & ICD Code
        lblNurse.AutoSize = true;
        lblNurse.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblNurse.Location = new System.Drawing.Point(25, 232);
        lblNurse.Text = "Appointed Nurse";

        _nurses.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
        _nurses.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _nurses.Location = new System.Drawing.Point(25, 256);
        _nurses.Name = "_nurses";
        _nurses.Size = new System.Drawing.Size(340, 27);

        lblDiagCode.AutoSize = true;
        lblDiagCode.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblDiagCode.Location = new System.Drawing.Point(385, 232);
        lblDiagCode.Text = "ICD / Diagnosis Code (Optional)";

        _diagnoses.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
        _diagnoses.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _diagnoses.Location = new System.Drawing.Point(385, 256);
        _diagnoses.Name = "_diagnoses";
        _diagnoses.Size = new System.Drawing.Size(475, 27);

        // Row 5: Symptoms & Clinical Diagnosis
        lblSymptoms.AutoSize = true;
        lblSymptoms.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblSymptoms.Location = new System.Drawing.Point(25, 296);
        lblSymptoms.Text = "Presenting Symptoms *";

        _symptoms.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _symptoms.Location = new System.Drawing.Point(25, 320);
        _symptoms.MaxLength = 1000;
        _symptoms.Multiline = true;
        _symptoms.Name = "_symptoms";
        _symptoms.Size = new System.Drawing.Size(405, 68);

        lblDiagnosis.AutoSize = true;
        lblDiagnosis.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblDiagnosis.Location = new System.Drawing.Point(450, 296);
        lblDiagnosis.Text = "Initial Clinical Diagnosis *";

        _diagnosisText.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _diagnosisText.Location = new System.Drawing.Point(450, 320);
        _diagnosisText.MaxLength = 1000;
        _diagnosisText.Multiline = true;
        _diagnosisText.Name = "_diagnosisText";
        _diagnosisText.Size = new System.Drawing.Size(410, 68);

        // Row 6: Companion Sub-card
        grpCompanion.BackColor = System.Drawing.Color.White;
        grpCompanion.Controls.Add(lblCompName);
        grpCompanion.Controls.Add(_compName);
        grpCompanion.Controls.Add(lblCompContact);
        grpCompanion.Controls.Add(_compContact);
        grpCompanion.Controls.Add(lblCompRel);
        grpCompanion.Controls.Add(_compRelation);
        grpCompanion.Controls.Add(_compOther);
        grpCompanion.Font = new System.Drawing.Font("Yu Gothic Medium", 10.5F, System.Drawing.FontStyle.Bold);
        grpCompanion.Location = new System.Drawing.Point(25, 402);
        grpCompanion.Name = "grpCompanion";
        grpCompanion.Size = new System.Drawing.Size(835, 165);
        grpCompanion.TabStop = false;
        grpCompanion.Text = "Guardian / Companion Information";

        lblCompName.AutoSize = true;
        lblCompName.Font = new System.Drawing.Font("Yu Gothic", 10F);
        lblCompName.Location = new System.Drawing.Point(18, 30);
        lblCompName.Text = "Companion Full Name";

        _compName.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _compName.Location = new System.Drawing.Point(18, 52);
        _compName.MaxLength = 200;
        _compName.Name = "_compName";
        _compName.Size = new System.Drawing.Size(390, 30);

        lblCompContact.AutoSize = true;
        lblCompContact.Font = new System.Drawing.Font("Yu Gothic", 10F);
        lblCompContact.Location = new System.Drawing.Point(430, 30);
        lblCompContact.Text = "Companion Contact Number";

        _compContact.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _compContact.Location = new System.Drawing.Point(430, 52);
        _compContact.MaxLength = 50;
        _compContact.Name = "_compContact";
        _compContact.Size = new System.Drawing.Size(385, 30);

        lblCompRel.AutoSize = true;
        lblCompRel.Font = new System.Drawing.Font("Yu Gothic", 10F);
        lblCompRel.Location = new System.Drawing.Point(18, 92);
        lblCompRel.Text = "Relationship to Patient";

        _compRelation.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
        _compRelation.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _compRelation.Location = new System.Drawing.Point(18, 114);
        _compRelation.Name = "_compRelation";
        _compRelation.Size = new System.Drawing.Size(390, 27);
        _compRelation.SelectedIndexChanged += CompRelation_SelectedIndexChanged;

        _compOther.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _compOther.Location = new System.Drawing.Point(430, 114);
        _compOther.MaxLength = 100;
        _compOther.Name = "_compOther";
        _compOther.PlaceholderText = "Specify relationship if 'Other'...";
        _compOther.Size = new System.Drawing.Size(385, 30);
        _compOther.Visible = false;

        // Row 7: Reason & Status
        lblReason.AutoSize = true;
        lblReason.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblReason.Location = new System.Drawing.Point(25, 580);
        lblReason.Text = "Admission Remarks / Chief Complaint (Optional)";

        _reason.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _reason.Location = new System.Drawing.Point(25, 604);
        _reason.MaxLength = 500;
        _reason.Multiline = true;
        _reason.Name = "_reason";
        _reason.Size = new System.Drawing.Size(835, 86);

        _status.Font = new System.Drawing.Font("Yu Gothic Medium", 10.5F, System.Drawing.FontStyle.Bold);
        _status.ForeColor = System.Drawing.Color.FromArgb(22, 101, 52);
        _status.Location = new System.Drawing.Point(25, 704);
        _status.Name = "_status";
        _status.Size = new System.Drawing.Size(835, 36);

        // Action Buttons (Bottom Bar matching PatientMaintenanceUserControl)
        btnAdmit.BackColor = System.Drawing.Color.LightGreen;
        btnAdmit.Font = new System.Drawing.Font("Yu Gothic Medium", 12F, System.Drawing.FontStyle.Bold);
        btnAdmit.Location = new System.Drawing.Point(35, 880);
        btnAdmit.Name = "btnSaveAdmission";
        btnAdmit.Size = new System.Drawing.Size(280, 60);
        btnAdmit.Text = "+ Confirm Admission";
        btnAdmit.Click += BtnAdmit_Click;

        btnClear.Font = new System.Drawing.Font("Yu Gothic Medium", 12F, System.Drawing.FontStyle.Bold);
        btnClear.Location = new System.Drawing.Point(335, 880);
        btnClear.Name = "btnClear";
        btnClear.Size = new System.Drawing.Size(220, 60);
        btnClear.Text = "Reset Form";
        btnClear.Click += BtnClear_Click;

        _patientSearchTimer.Interval = 300;
        _patientSearchTimer.Tick += PatientSearchTimer_Tick;

        // AdmissionUserControl
        AutoScaleDimensions = new System.Drawing.SizeF(7F, 15F);
        AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
        Controls.Add(pnlMainHandler);
        Name = "AdmissionUserControl";
        Size = new System.Drawing.Size(1500, 979);
        Load += AdmissionUserControl_Load;

        pnlMainHandler.ResumeLayout(false);
        pnlMainHandler.PerformLayout();
        grpPatient.ResumeLayout(false);
        grpPatient.PerformLayout();
        ((System.ComponentModel.ISupportInitialize)_patientsGrid).EndInit();
        grpDetails.ResumeLayout(false);
        grpDetails.PerformLayout();
        grpCompanion.ResumeLayout(false);
        grpCompanion.PerformLayout();
        ResumeLayout(false);
    }
}