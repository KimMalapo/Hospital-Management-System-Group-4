namespace UI;

partial class PatientMaintenanceUserControl
{
    private System.ComponentModel.IContainer components = null!;

    protected override void Dispose(bool disposing)
    {
        if (disposing && (components != null))
            components.Dispose();
        base.Dispose(disposing);
    }

    private void InitializeComponent()
    {
        pnlMainHandler = new Panel();
        lblTitle = new Label();
        grpPatientDetails = new GroupBox();
        chkUnknownPatient = new CheckBox();
        lblPatientID = new Label();
        txtPatientID = new TextBox();
        lblFirstName = new Label();
        txtFirstName = new TextBox();
        lblLastName = new Label();
        txtLastName = new TextBox();
        lblAge = new Label();
        numAge = new NumericUpDown();
        lblGender = new Label();
        cmbGender = new ComboBox();
        lblAddress = new Label();
        txtAddress = new TextBox();
        lblContactNo = new Label();
        txtContactNo = new TextBox();
        lblAdmissionStatus = new Label();
        lblAdmissionStatusVal = new Label();
        btnClear = new Button();
        lblAdmissionHistory = new Label();
        dgvAdmissionHistory = new DataGridView();
        colHistAdmissionID = new DataGridViewTextBoxColumn();
        colHistAdmissionNo = new DataGridViewTextBoxColumn();
        colHistRoomNo = new DataGridViewTextBoxColumn();
        colHistAdmitDate = new DataGridViewTextBoxColumn();
        colHistStatus = new DataGridViewTextBoxColumn();
        grpList = new GroupBox();
        txtSearch = new TextBox();
        lblSearch = new Label();
        dgvPatients = new DataGridView();
        colPatientID = new DataGridViewTextBoxColumn();
        colFirstName = new DataGridViewTextBoxColumn();
        colLastName = new DataGridViewTextBoxColumn();
        colAge = new DataGridViewTextBoxColumn();
        colGender = new DataGridViewTextBoxColumn();
        colAddress = new DataGridViewTextBoxColumn();
        colContact = new DataGridViewTextBoxColumn();
        colAdmissionStatus = new DataGridViewTextBoxColumn();
        colAssignedRoom = new DataGridViewTextBoxColumn();
        btnAdd = new Button();
        btnUpdate = new Button();
        btnDelete = new Button();
        btnRestore = new Button();
        btnViewDischargeRecord = new Button();
        chkShowDeleted = new CheckBox();

        pnlMainHandler.SuspendLayout();
        grpPatientDetails.SuspendLayout();
        ((System.ComponentModel.ISupportInitialize)numAge).BeginInit();
        ((System.ComponentModel.ISupportInitialize)dgvAdmissionHistory).BeginInit();
        grpList.SuspendLayout();
        ((System.ComponentModel.ISupportInitialize)dgvPatients).BeginInit();
        SuspendLayout();

        // pnlMainHandler
        pnlMainHandler.BackColor = SystemColors.ControlLight;
        pnlMainHandler.Controls.Add(lblTitle);
        pnlMainHandler.Controls.Add(grpPatientDetails);
        pnlMainHandler.Controls.Add(grpList);
        pnlMainHandler.Controls.Add(btnAdd);
        pnlMainHandler.Controls.Add(btnUpdate);
        pnlMainHandler.Controls.Add(btnDelete);
        pnlMainHandler.Controls.Add(btnRestore);
        pnlMainHandler.Controls.Add(btnViewDischargeRecord);
        pnlMainHandler.Location = new Point(1, 2);
        pnlMainHandler.Name = "pnlMainHandler";
        pnlMainHandler.Size = new Size(1490, 970);

        // lblTitle
        lblTitle.AutoSize = true;
        lblTitle.Font = new Font("Yu Gothic", 24F, FontStyle.Bold);
        lblTitle.Location = new Point(35, 25);
        lblTitle.Name = "lblTitle";
        lblTitle.Size = new Size(535, 42);
        lblTitle.Text = "Patient Information Maintenance";

        // grpPatientDetails
        grpPatientDetails.BackColor = Color.WhiteSmoke;
        grpPatientDetails.Controls.Add(chkUnknownPatient);
        grpPatientDetails.Controls.Add(lblPatientID);
        grpPatientDetails.Controls.Add(txtPatientID);
        grpPatientDetails.Controls.Add(lblFirstName);
        grpPatientDetails.Controls.Add(txtFirstName);
        grpPatientDetails.Controls.Add(lblLastName);
        grpPatientDetails.Controls.Add(txtLastName);
        grpPatientDetails.Controls.Add(lblAge);
        grpPatientDetails.Controls.Add(numAge);
        grpPatientDetails.Controls.Add(lblGender);
        grpPatientDetails.Controls.Add(cmbGender);
        grpPatientDetails.Controls.Add(lblAddress);
        grpPatientDetails.Controls.Add(txtAddress);
        grpPatientDetails.Controls.Add(lblContactNo);
        grpPatientDetails.Controls.Add(txtContactNo);
        grpPatientDetails.Controls.Add(lblAdmissionStatus);
        grpPatientDetails.Controls.Add(lblAdmissionStatusVal);
        grpPatientDetails.Controls.Add(btnClear);
        grpPatientDetails.Controls.Add(lblAdmissionHistory);
        grpPatientDetails.Controls.Add(dgvAdmissionHistory);
        grpPatientDetails.Font = new Font("Yu Gothic Medium", 12F, FontStyle.Bold);
        grpPatientDetails.Location = new Point(35, 85);
        grpPatientDetails.Name = "grpPatientDetails";
        grpPatientDetails.Size = new Size(480, 750);
        grpPatientDetails.TabStop = false;
        grpPatientDetails.Text = "Patient Details";

        chkUnknownPatient.AutoSize = true;
        chkUnknownPatient.Font = new Font("Yu Gothic Medium", 10F, FontStyle.Bold);
        chkUnknownPatient.ForeColor = Color.FromArgb(180, 83, 9);
        chkUnknownPatient.Location = new Point(25, 32);
        chkUnknownPatient.Name = "chkUnknownPatient";
        chkUnknownPatient.Text = "Emergency / Unknown Patient (No ID yet)";
        chkUnknownPatient.CheckedChanged += chkUnknownPatient_CheckedChanged;

        lblPatientID.AutoSize = true;
        lblPatientID.Font = new Font("Yu Gothic", 11F);
        lblPatientID.Location = new Point(25, 68);
        lblPatientID.Text = "Patient ID:";

        txtPatientID.Font = new Font("Yu Gothic", 11F);
        txtPatientID.Location = new Point(150, 63);
        txtPatientID.Name = "txtPatientID";
        txtPatientID.ReadOnly = true;
        txtPatientID.Size = new Size(300, 31);

        lblFirstName.AutoSize = true;
        lblFirstName.Font = new Font("Yu Gothic", 11F);
        lblFirstName.Location = new Point(25, 110);
        lblFirstName.Text = "First Name:";

        txtFirstName.Font = new Font("Yu Gothic", 11F);
        txtFirstName.Location = new Point(150, 105);
        txtFirstName.Name = "txtFirstName";
        txtFirstName.Size = new Size(300, 31);

        lblLastName.AutoSize = true;
        lblLastName.Font = new Font("Yu Gothic", 11F);
        lblLastName.Location = new Point(25, 152);
        lblLastName.Text = "Last Name:";

        txtLastName.Font = new Font("Yu Gothic", 11F);
        txtLastName.Location = new Point(150, 147);
        txtLastName.Name = "txtLastName";
        txtLastName.Size = new Size(300, 31);

        lblAge.AutoSize = true;
        lblAge.Font = new Font("Yu Gothic", 11F);
        lblAge.Location = new Point(25, 194);
        lblAge.Text = "Age:";

        numAge.Font = new Font("Yu Gothic", 11F);
        numAge.Location = new Point(150, 189);
        numAge.Maximum = new decimal(new int[] { 150, 0, 0, 0 });
        numAge.Name = "numAge";
        numAge.Size = new Size(120, 31);

        lblGender.AutoSize = true;
        lblGender.Font = new Font("Yu Gothic", 11F);
        lblGender.Location = new Point(25, 236);
        lblGender.Text = "Gender:";

        cmbGender.DropDownStyle = ComboBoxStyle.DropDownList;
        cmbGender.Font = new Font("Yu Gothic", 11F);
        cmbGender.Items.AddRange(new object[] { "Male", "Female", "Unknown" });
        cmbGender.Location = new Point(150, 231);
        cmbGender.Name = "cmbGender";
        cmbGender.Size = new Size(300, 28);

        lblAddress.AutoSize = true;
        lblAddress.Font = new Font("Yu Gothic", 11F);
        lblAddress.Location = new Point(25, 278);
        lblAddress.Text = "Address:";

        txtAddress.Font = new Font("Yu Gothic", 11F);
        txtAddress.Location = new Point(150, 273);
        txtAddress.Multiline = true;
        txtAddress.Name = "txtAddress";
        txtAddress.Size = new Size(300, 64);

        lblContactNo.AutoSize = true;
        lblContactNo.Font = new Font("Yu Gothic", 11F);
        lblContactNo.Location = new Point(25, 352);
        lblContactNo.Text = "Contact No:";

        txtContactNo.Font = new Font("Yu Gothic", 11F);
        txtContactNo.Location = new Point(150, 347);
        txtContactNo.Name = "txtContactNo";
        txtContactNo.Size = new Size(300, 31);

        lblAdmissionStatus.AutoSize = true;
        lblAdmissionStatus.Font = new Font("Yu Gothic", 11F);
        lblAdmissionStatus.Location = new Point(25, 392);
        lblAdmissionStatus.Text = "Admission Status:";

        lblAdmissionStatusVal.AutoSize = true;
        lblAdmissionStatusVal.Font = new Font("Yu Gothic Medium", 11F, FontStyle.Bold);
        lblAdmissionStatusVal.ForeColor = Color.DimGray;
        lblAdmissionStatusVal.Location = new Point(165, 392);
        lblAdmissionStatusVal.Name = "lblAdmissionStatusVal";
        lblAdmissionStatusVal.Text = "Not Admitted";

        btnClear.Font = new Font("Yu Gothic Medium", 11F, FontStyle.Bold);
        btnClear.Location = new Point(150, 424);
        btnClear.Name = "btnClear";
        btnClear.Size = new Size(300, 38);
        btnClear.Text = "Clear Form";
        btnClear.Click += btnClear_Click;

        lblAdmissionHistory.AutoSize = true;
        lblAdmissionHistory.Font = new Font("Yu Gothic", 11F, FontStyle.Bold);
        lblAdmissionHistory.Location = new Point(25, 474);
        lblAdmissionHistory.Text = "Patient Admission History:";

        dgvAdmissionHistory.AllowUserToAddRows = false;
        dgvAdmissionHistory.AllowUserToDeleteRows = false;
        dgvAdmissionHistory.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
        dgvAdmissionHistory.BackgroundColor = Color.White;
        dgvAdmissionHistory.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
        dgvAdmissionHistory.Columns.AddRange(new DataGridViewColumn[] { colHistAdmissionID, colHistAdmissionNo, colHistRoomNo, colHistAdmitDate, colHistStatus });
        dgvAdmissionHistory.Location = new Point(25, 500);
        dgvAdmissionHistory.MultiSelect = false;
        dgvAdmissionHistory.Name = "dgvAdmissionHistory";
        dgvAdmissionHistory.ReadOnly = true;
        dgvAdmissionHistory.RowHeadersVisible = false;
        dgvAdmissionHistory.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
        dgvAdmissionHistory.Size = new Size(425, 232);
        dgvAdmissionHistory.SelectionChanged += dgvAdmissionHistory_SelectionChanged;
        dgvAdmissionHistory.CellDoubleClick += dgvAdmissionHistory_CellDoubleClick;

        colHistAdmissionID.DataPropertyName = "AdmissionID";
        colHistAdmissionID.HeaderText = "ID";
        colHistAdmissionID.Name = "colHistAdmissionID";
        colHistAdmissionID.Visible = false;

        colHistAdmissionNo.DataPropertyName = "AdmissionNo";
        colHistAdmissionNo.FillWeight = 32F;
        colHistAdmissionNo.HeaderText = "Admission #";
        colHistAdmissionNo.Name = "colHistAdmissionNo";

        colHistRoomNo.DataPropertyName = "RoomNo";
        colHistRoomNo.FillWeight = 18F;
        colHistRoomNo.HeaderText = "Room";
        colHistRoomNo.Name = "colHistRoomNo";

        colHistAdmitDate.DataPropertyName = "AdmitDate";
        colHistAdmitDate.FillWeight = 26F;
        colHistAdmitDate.HeaderText = "Admitted";
        colHistAdmitDate.Name = "colHistAdmitDate";

        colHistStatus.DataPropertyName = "Status";
        colHistStatus.FillWeight = 24F;
        colHistStatus.HeaderText = "Status";
        colHistStatus.Name = "colHistStatus";

        // grpList
        grpList.BackColor = Color.WhiteSmoke;
        grpList.Controls.Add(chkShowDeleted);
        grpList.Controls.Add(txtSearch);
        grpList.Controls.Add(lblSearch);
        grpList.Controls.Add(dgvPatients);
        grpList.Font = new Font("Yu Gothic Medium", 12F, FontStyle.Bold);
        grpList.Location = new Point(530, 85);
        grpList.Name = "grpList";
        grpList.Size = new Size(920, 750);
        grpList.TabStop = false;
        grpList.Text = "Patient Records";

        chkShowDeleted.AutoSize = true;
        chkShowDeleted.Font = new Font("Yu Gothic", 11F);
        chkShowDeleted.Location = new Point(20, 38);
        chkShowDeleted.Name = "chkShowDeleted";
        chkShowDeleted.Text = "Show deactivated patients";
        chkShowDeleted.CheckedChanged += chkShowDeleted_CheckedChanged;

        lblSearch.AutoSize = true;
        lblSearch.Font = new Font("Yu Gothic", 11F);
        lblSearch.Location = new Point(465, 40);
        lblSearch.Text = "Search Patient:";

        txtSearch.Font = new Font("Yu Gothic", 11F);
        txtSearch.Location = new Point(590, 35);
        txtSearch.Name = "txtSearch";
        txtSearch.Size = new Size(305, 31);
        txtSearch.TextChanged += txtSearch_TextChanged;

        dgvPatients.AllowUserToAddRows = false;
        dgvPatients.AllowUserToDeleteRows = false;
        dgvPatients.AutoGenerateColumns = false;
        dgvPatients.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
        dgvPatients.BackgroundColor = Color.White;
        dgvPatients.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
        dgvPatients.Columns.AddRange(new DataGridViewColumn[] { colPatientID, colFirstName, colLastName, colAge, colGender, colAddress, colContact, colAdmissionStatus, colAssignedRoom });
        dgvPatients.Location = new Point(20, 85);
        dgvPatients.MultiSelect = false;
        dgvPatients.Name = "dgvPatients";
        dgvPatients.ReadOnly = true;
        dgvPatients.RowHeadersVisible = false;
        dgvPatients.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
        dgvPatients.Size = new Size(875, 645);
        dgvPatients.SelectionChanged += dgvPatients_SelectionChanged;

        colPatientID.DataPropertyName = "PatientID";
        colPatientID.HeaderText = "Patient ID";
        colPatientID.Name = "colPatientID";

        colFirstName.DataPropertyName = "FirstName";
        colFirstName.HeaderText = "First Name";
        colFirstName.Name = "colFirstName";

        colLastName.DataPropertyName = "LastName";
        colLastName.HeaderText = "Last Name";
        colLastName.Name = "colLastName";

        colAge.DataPropertyName = "Age";
        colAge.HeaderText = "Age";
        colAge.Name = "colAge";

        colGender.DataPropertyName = "Gender";
        colGender.HeaderText = "Gender";
        colGender.Name = "colGender";

        colAddress.DataPropertyName = "Address";
        colAddress.HeaderText = "Address";
        colAddress.Name = "colAddress";

        colContact.DataPropertyName = "ContactNumber";
        colContact.HeaderText = "Contact No";
        colContact.Name = "colContact";

        colAdmissionStatus.DataPropertyName = "AdmissionStatus";
        colAdmissionStatus.HeaderText = "Status";
        colAdmissionStatus.Name = "colAdmissionStatus";

        colAssignedRoom.DataPropertyName = "AssignedRoom";
        colAssignedRoom.HeaderText = "Room/Bed";
        colAssignedRoom.Name = "colAssignedRoom";

        // Bottom Buttons
        btnAdd.BackColor = Color.LightGreen;
        btnAdd.Font = new Font("Yu Gothic Medium", 12F, FontStyle.Bold);
        btnAdd.Location = new Point(35, 855);
        btnAdd.Name = "btnAdd";
        btnAdd.Size = new Size(250, 60);
        btnAdd.Text = "+ Add Patient";
        btnAdd.Click += btnAdd_Click;

        btnUpdate.BackColor = Color.LightSkyBlue;
        btnUpdate.Font = new Font("Yu Gothic Medium", 12F, FontStyle.Bold);
        btnUpdate.Location = new Point(300, 855);
        btnUpdate.Name = "btnUpdate";
        btnUpdate.Size = new Size(250, 60);
        btnUpdate.Text = "Update Record";
        btnUpdate.Click += btnUpdate_Click;

        btnDelete.BackColor = Color.MistyRose;
        btnDelete.Font = new Font("Yu Gothic Medium", 12F, FontStyle.Bold);
        btnDelete.Location = new Point(565, 855);
        btnDelete.Name = "btnDelete";
        btnDelete.Size = new Size(250, 60);
        btnDelete.Text = "Deactivate Patient";
        btnDelete.Click += btnDelete_Click;

        btnRestore.BackColor = Color.Honeydew;
        btnRestore.Enabled = false;
        btnRestore.Font = new Font("Yu Gothic Medium", 12F, FontStyle.Bold);
        btnRestore.Location = new Point(830, 855);
        btnRestore.Name = "btnRestore";
        btnRestore.Size = new Size(250, 60);
        btnRestore.Text = "Restore Patient";
        btnRestore.Click += btnRestore_Click;

        btnViewDischargeRecord.BackColor = Color.LightSteelBlue;
        btnViewDischargeRecord.Enabled = false;
        btnViewDischargeRecord.Font = new Font("Yu Gothic Medium", 12F, FontStyle.Bold);
        btnViewDischargeRecord.Location = new Point(1095, 855);
        btnViewDischargeRecord.Name = "btnViewDischargeRecord";
        btnViewDischargeRecord.Size = new Size(355, 60);
        btnViewDischargeRecord.Text = "View Final Record";
        btnViewDischargeRecord.Click += btnViewDischargeRecord_Click;

        // PatientMaintenanceUserControl
        AutoScaleDimensions = new SizeF(7F, 15F);
        AutoScaleMode = AutoScaleMode.Font;
        Controls.Add(pnlMainHandler);
        Name = "PatientMaintenanceUserControl";
        Size = new Size(1500, 979);
        Load += PatientMaintenanceUserControl_Load;

        pnlMainHandler.ResumeLayout(false);
        pnlMainHandler.PerformLayout();
        grpPatientDetails.ResumeLayout(false);
        grpPatientDetails.PerformLayout();
        ((System.ComponentModel.ISupportInitialize)numAge).EndInit();
        ((System.ComponentModel.ISupportInitialize)dgvAdmissionHistory).EndInit();
        grpList.ResumeLayout(false);
        grpList.PerformLayout();
        ((System.ComponentModel.ISupportInitialize)dgvPatients).EndInit();
        ResumeLayout(false);
    }

    private Panel pnlMainHandler = null!;
    private Label lblTitle = null!;
    private GroupBox grpPatientDetails = null!;
    private CheckBox chkUnknownPatient = null!;
    private Label lblPatientID = null!;
    private TextBox txtPatientID = null!;
    private Label lblFirstName = null!;
    private TextBox txtFirstName = null!;
    private Label lblLastName = null!;
    private TextBox txtLastName = null!;
    private Label lblAge = null!;
    private NumericUpDown numAge = null!;
    private Label lblGender = null!;
    private ComboBox cmbGender = null!;
    private Label lblAddress = null!;
    private TextBox txtAddress = null!;
    private Label lblContactNo = null!;
    private TextBox txtContactNo = null!;
    private Label lblAdmissionStatus = null!;
    private Label lblAdmissionStatusVal = null!;
    private Button btnClear = null!;
    private Label lblAdmissionHistory = null!;
    private DataGridView dgvAdmissionHistory = null!;
    private DataGridViewTextBoxColumn colHistAdmissionID = null!;
    private DataGridViewTextBoxColumn colHistAdmissionNo = null!;
    private DataGridViewTextBoxColumn colHistRoomNo = null!;
    private DataGridViewTextBoxColumn colHistAdmitDate = null!;
    private DataGridViewTextBoxColumn colHistStatus = null!;
    private GroupBox grpList = null!;
    private Label lblSearch = null!;
    private TextBox txtSearch = null!;
    private DataGridView dgvPatients = null!;
    private DataGridViewTextBoxColumn colPatientID = null!;
    private DataGridViewTextBoxColumn colFirstName = null!;
    private DataGridViewTextBoxColumn colLastName = null!;
    private DataGridViewTextBoxColumn colAge = null!;
    private DataGridViewTextBoxColumn colGender = null!;
    private DataGridViewTextBoxColumn colAddress = null!;
    private DataGridViewTextBoxColumn colContact = null!;
    private DataGridViewTextBoxColumn colAdmissionStatus = null!;
    private DataGridViewTextBoxColumn colAssignedRoom = null!;
    private Button btnAdd = null!;
    private Button btnUpdate = null!;
    private Button btnDelete = null!;
    private Button btnRestore = null!;
    private Button btnViewDischargeRecord = null!;
    private CheckBox chkShowDeleted = null!;
}