
namespace UI;

partial class PatientMaintenanceUserControl
{
    private System.ComponentModel.IContainer components = null!;

    protected override void Dispose(bool disposing)
    {
        if (disposing && (components != null))
        {
            components.Dispose();
        }

        base.Dispose(disposing);
    }

    #region Component Designer generated code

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
        chkShowDeleted = new CheckBox();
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
        pnlMainHandler.Location = new Point(1, 3);
        pnlMainHandler.Margin = new Padding(3, 4, 3, 4);
        pnlMainHandler.Name = "pnlMainHandler";
        pnlMainHandler.Size = new Size(1703, 1293);
        pnlMainHandler.TabIndex = 0;

        // lblTitle
        lblTitle.AutoSize = true;
        lblTitle.Font = new Font("Yu Gothic", 24F, FontStyle.Bold);
        lblTitle.Location = new Point(40, 33);
        lblTitle.Name = "lblTitle";
        lblTitle.Size = new Size(666, 52);
        lblTitle.TabIndex = 0;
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
        grpPatientDetails.Location = new Point(40, 113);
        grpPatientDetails.Margin = new Padding(3, 4, 3, 4);
        grpPatientDetails.Name = "grpPatientDetails";
        grpPatientDetails.Padding = new Padding(3, 4, 3, 4);
        grpPatientDetails.Size = new Size(549, 1000);
        grpPatientDetails.TabIndex = 1;
        grpPatientDetails.TabStop = false;
        grpPatientDetails.Text = "Patient Details";

        // chkUnknownPatient
        chkUnknownPatient.AutoSize = true;
        chkUnknownPatient.Font = new Font("Yu Gothic Medium", 10F, FontStyle.Bold);
        chkUnknownPatient.ForeColor = Color.FromArgb(180, 83, 9);
        chkUnknownPatient.Location = new Point(29, 40);
        chkUnknownPatient.Name = "chkUnknownPatient";
        chkUnknownPatient.Size = new Size(430, 25);
        chkUnknownPatient.TabIndex = 0;
        chkUnknownPatient.Text = "Emergency / Unknown Patient (No ID yet)";
        chkUnknownPatient.CheckedChanged += chkUnknownPatient_CheckedChanged;

        // lblPatientID
        lblPatientID.AutoSize = true;
        lblPatientID.Font = new Font("Yu Gothic", 11F);
        lblPatientID.Location = new Point(29, 90);
        lblPatientID.Name = "lblPatientID";
        lblPatientID.Size = new Size(107, 25);
        lblPatientID.TabIndex = 1;
        lblPatientID.Text = "Patient ID:";

        // txtPatientID
        txtPatientID.Font = new Font("Yu Gothic", 11F);
        txtPatientID.Location = new Point(171, 83);
        txtPatientID.Margin = new Padding(3, 4, 3, 4);
        txtPatientID.Name = "txtPatientID";
        txtPatientID.ReadOnly = true;
        txtPatientID.Size = new Size(342, 37);
        txtPatientID.TabIndex = 2;

        // lblFirstName
        lblFirstName.AutoSize = true;
        lblFirstName.Font = new Font("Yu Gothic", 11F);
        lblFirstName.Location = new Point(29, 157);
        lblFirstName.Name = "lblFirstName";
        lblFirstName.Size = new Size(115, 25);
        lblFirstName.TabIndex = 3;
        lblFirstName.Text = "First Name:";

        // txtFirstName
        txtFirstName.Font = new Font("Yu Gothic", 11F);
        txtFirstName.Location = new Point(171, 150);
        txtFirstName.Margin = new Padding(3, 4, 3, 4);
        txtFirstName.Name = "txtFirstName";
        txtFirstName.Size = new Size(342, 37);
        txtFirstName.TabIndex = 4;

        // lblLastName
        lblLastName.AutoSize = true;
        lblLastName.Font = new Font("Yu Gothic", 11F);
        lblLastName.Location = new Point(29, 223);
        lblLastName.Name = "lblLastName";
        lblLastName.Size = new Size(113, 25);
        lblLastName.TabIndex = 5;
        lblLastName.Text = "Last Name:";

        // txtLastName
        txtLastName.Font = new Font("Yu Gothic", 11F);
        txtLastName.Location = new Point(171, 217);
        txtLastName.Margin = new Padding(3, 4, 3, 4);
        txtLastName.Name = "txtLastName";
        txtLastName.Size = new Size(342, 37);
        txtLastName.TabIndex = 6;

        // lblAge
        lblAge.AutoSize = true;
        lblAge.Font = new Font("Yu Gothic", 11F);
        lblAge.Location = new Point(29, 290);
        lblAge.Name = "lblAge";
        lblAge.Size = new Size(50, 25);
        lblAge.TabIndex = 7;
        lblAge.Text = "Age:";

        // numAge
        numAge.Font = new Font("Yu Gothic", 11F);
        numAge.Location = new Point(171, 283);
        numAge.Margin = new Padding(3, 4, 3, 4);
        numAge.Maximum = new decimal(new int[] { 150, 0, 0, 0 });
        numAge.Name = "numAge";
        numAge.Size = new Size(137, 37);
        numAge.TabIndex = 8;

        // lblGender
        lblGender.AutoSize = true;
        lblGender.Font = new Font("Yu Gothic", 11F);
        lblGender.Location = new Point(29, 357);
        lblGender.Name = "lblGender";
        lblGender.Size = new Size(82, 25);
        lblGender.TabIndex = 9;
        lblGender.Text = "Gender:";

        // cmbGender
        cmbGender.DropDownStyle = ComboBoxStyle.DropDownList;
        cmbGender.Font = new Font("Yu Gothic", 11F);
        cmbGender.FormattingEnabled = true;
        cmbGender.Items.AddRange(new object[] { "Male", "Female", "Unknown" });
        cmbGender.Location = new Point(171, 350);
        cmbGender.Margin = new Padding(3, 4, 3, 4);
        cmbGender.Name = "cmbGender";
        cmbGender.Size = new Size(342, 31);
        cmbGender.TabIndex = 10;

        // lblAddress
        lblAddress.AutoSize = true;
        lblAddress.Font = new Font("Yu Gothic", 11F);
        lblAddress.Location = new Point(29, 423);
        lblAddress.Name = "lblAddress";
        lblAddress.Size = new Size(89, 25);
        lblAddress.TabIndex = 11;
        lblAddress.Text = "Address:";

        // txtAddress
        txtAddress.Font = new Font("Yu Gothic", 11F);
        txtAddress.Location = new Point(171, 417);
        txtAddress.Margin = new Padding(3, 4, 3, 4);
        txtAddress.Multiline = true;
        txtAddress.Name = "txtAddress";
        txtAddress.Size = new Size(342, 132);
        txtAddress.TabIndex = 12;

        // lblContactNo
        lblContactNo.AutoSize = true;
        lblContactNo.Font = new Font("Yu Gothic", 11F);
        lblContactNo.Location = new Point(29, 583);
        lblContactNo.Name = "lblContactNo";
        lblContactNo.Size = new Size(117, 25);
        lblContactNo.TabIndex = 13;
        lblContactNo.Text = "Contact No:";

        // txtContactNo
        txtContactNo.Font = new Font("Yu Gothic", 11F);
        txtContactNo.Location = new Point(171, 577);
        txtContactNo.Margin = new Padding(3, 4, 3, 4);
        txtContactNo.Name = "txtContactNo";
        txtContactNo.Size = new Size(342, 37);
        txtContactNo.TabIndex = 14;

        // lblAdmissionStatus
        lblAdmissionStatus.AutoSize = true;
        lblAdmissionStatus.Font = new Font("Yu Gothic", 11F);
        lblAdmissionStatus.Location = new Point(29, 657);
        lblAdmissionStatus.Name = "lblAdmissionStatus";
        lblAdmissionStatus.Size = new Size(171, 25);
        lblAdmissionStatus.TabIndex = 15;
        lblAdmissionStatus.Text = "Admission Status:";

        // lblAdmissionStatusVal
        lblAdmissionStatusVal.AutoSize = true;
        lblAdmissionStatusVal.Font = new Font("Yu Gothic Medium", 11F, FontStyle.Bold);
        lblAdmissionStatusVal.ForeColor = Color.DimGray;
        lblAdmissionStatusVal.Location = new Point(189, 657);
        lblAdmissionStatusVal.Name = "lblAdmissionStatusVal";
        lblAdmissionStatusVal.Size = new Size(141, 25);
        lblAdmissionStatusVal.TabIndex = 16;
        lblAdmissionStatusVal.Text = "Not Admitted";

        // btnClear
        btnClear.Font = new Font("Yu Gothic Medium", 11F, FontStyle.Bold);
        btnClear.Location = new Point(171, 723);
        btnClear.Margin = new Padding(3, 4, 3, 4);
        btnClear.Name = "btnClear";
        btnClear.Size = new Size(343, 60);
        btnClear.TabIndex = 17;
        btnClear.Text = "Clear Form";
        btnClear.UseVisualStyleBackColor = true;
        btnClear.Click += btnClear_Click;

        // lblAdmissionHistory
        lblAdmissionHistory.AutoSize = true;
        lblAdmissionHistory.Font = new Font("Yu Gothic", 11F, FontStyle.Bold);
        lblAdmissionHistory.Location = new Point(29, 805);
        lblAdmissionHistory.Name = "lblAdmissionHistory";
        lblAdmissionHistory.Size = new Size(250, 25);
        lblAdmissionHistory.TabIndex = 18;
        lblAdmissionHistory.Text = "Patient Admission History:";

        // dgvAdmissionHistory
        dgvAdmissionHistory.AllowUserToAddRows = false;
        dgvAdmissionHistory.AllowUserToDeleteRows = false;
        dgvAdmissionHistory.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
        dgvAdmissionHistory.BackgroundColor = Color.White;
        dgvAdmissionHistory.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
        dgvAdmissionHistory.Columns.AddRange(new DataGridViewColumn[]
        {
            colHistAdmissionID,
            colHistAdmissionNo,
            colHistRoomNo,
            colHistAdmitDate,
            colHistStatus
        });
        dgvAdmissionHistory.Location = new Point(29, 840);
        dgvAdmissionHistory.MultiSelect = false;
        dgvAdmissionHistory.Name = "dgvAdmissionHistory";
        dgvAdmissionHistory.ReadOnly = true;
        dgvAdmissionHistory.RowHeadersVisible = false;
        dgvAdmissionHistory.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
        dgvAdmissionHistory.Size = new Size(485, 140);
        dgvAdmissionHistory.TabIndex = 19;
        dgvAdmissionHistory.SelectionChanged += dgvAdmissionHistory_SelectionChanged;
        dgvAdmissionHistory.CellDoubleClick += dgvAdmissionHistory_CellDoubleClick;

        // Admission history columns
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
        grpList.Location = new Point(595, 113);
        grpList.Margin = new Padding(3, 4, 3, 4);
        grpList.Name = "grpList";
        grpList.Padding = new Padding(3, 4, 3, 4);
        grpList.Size = new Size(1104, 1000);
        grpList.TabIndex = 2;
        grpList.TabStop = false;
        grpList.Text = "Patient Records";

        // chkShowDeleted
        chkShowDeleted.AutoSize = true;
        chkShowDeleted.Font = new Font("Yu Gothic", 11F);
        chkShowDeleted.Location = new Point(29, 47);
        chkShowDeleted.Name = "chkShowDeleted";
        chkShowDeleted.Size = new Size(280, 25);
        chkShowDeleted.TabIndex = 0;
        chkShowDeleted.Text = "Show deactivated patients";
        chkShowDeleted.CheckedChanged += chkShowDeleted_CheckedChanged;

        // txtSearch
        txtSearch.Font = new Font("Yu Gothic", 11F);
        txtSearch.Location = new Point(697, 47);
        txtSearch.Margin = new Padding(3, 4, 3, 4);
        txtSearch.Name = "txtSearch";
        txtSearch.Size = new Size(319, 37);
        txtSearch.TabIndex = 1;
        txtSearch.TextChanged += txtSearch_TextChanged;

        // lblSearch
        lblSearch.AutoSize = true;
        lblSearch.Font = new Font("Yu Gothic", 11F);
        lblSearch.Location = new Point(554, 53);
        lblSearch.Name = "lblSearch";
        lblSearch.Size = new Size(149, 25);
        lblSearch.TabIndex = 2;
        lblSearch.Text = "Search Patient:";

        // dgvPatients
        dgvPatients.AllowUserToAddRows = false;
        dgvPatients.AllowUserToDeleteRows = false;
        dgvPatients.AutoGenerateColumns = false;
        dgvPatients.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
        dgvPatients.BackgroundColor = Color.White;
        dgvPatients.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
        dgvPatients.Columns.AddRange(new DataGridViewColumn[]
        {
            colPatientID,
            colFirstName,
            colLastName,
            colAge,
            colGender,
            colAddress,
            colContact,
            colAdmissionStatus,
            colAssignedRoom
        });
        dgvPatients.Location = new Point(20, 120);
        dgvPatients.Margin = new Padding(3, 4, 3, 4);
        dgvPatients.MultiSelect = false;
        dgvPatients.Name = "dgvPatients";
        dgvPatients.ReadOnly = true;
        dgvPatients.RowHeadersVisible = false;
        dgvPatients.RowHeadersWidth = 51;
        dgvPatients.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
        dgvPatients.Size = new Size(1060, 860);
        dgvPatients.TabIndex = 3;
        dgvPatients.SelectionChanged += dgvPatients_SelectionChanged;

        // Patient grid columns
        colPatientID.DataPropertyName = "PatientID";
        colPatientID.HeaderText = "Patient ID";
        colPatientID.MinimumWidth = 6;
        colPatientID.Name = "colPatientID";
        colPatientID.ReadOnly = true;

        colFirstName.DataPropertyName = "FirstName";
        colFirstName.HeaderText = "First Name";
        colFirstName.MinimumWidth = 6;
        colFirstName.Name = "colFirstName";
        colFirstName.ReadOnly = true;

        colLastName.DataPropertyName = "LastName";
        colLastName.HeaderText = "Last Name";
        colLastName.MinimumWidth = 6;
        colLastName.Name = "colLastName";
        colLastName.ReadOnly = true;

        colAge.DataPropertyName = "Age";
        colAge.HeaderText = "Age";
        colAge.MinimumWidth = 6;
        colAge.Name = "colAge";
        colAge.ReadOnly = true;

        colGender.DataPropertyName = "Gender";
        colGender.HeaderText = "Gender";
        colGender.MinimumWidth = 6;
        colGender.Name = "colGender";
        colGender.ReadOnly = true;

        colAddress.DataPropertyName = "Address";
        colAddress.HeaderText = "Address";
        colAddress.MinimumWidth = 6;
        colAddress.Name = "colAddress";
        colAddress.ReadOnly = true;

        colContact.DataPropertyName = "ContactNumber";
        colContact.HeaderText = "Contact No";
        colContact.MinimumWidth = 6;
        colContact.Name = "colContact";
        colContact.ReadOnly = true;

        colAdmissionStatus.DataPropertyName = "AdmissionStatus";
        colAdmissionStatus.HeaderText = "Status";
        colAdmissionStatus.MinimumWidth = 6;
        colAdmissionStatus.Name = "colAdmissionStatus";
        colAdmissionStatus.ReadOnly = true;

        colAssignedRoom.DataPropertyName = "AssignedRoom";
        colAssignedRoom.HeaderText = "Room/Bed";
        colAssignedRoom.MinimumWidth = 6;
        colAssignedRoom.Name = "colAssignedRoom";
        colAssignedRoom.ReadOnly = true;

        // btnAdd
        btnAdd.BackColor = Color.LightGreen;
        btnAdd.Font = new Font("Yu Gothic Medium", 12F, FontStyle.Bold);
        btnAdd.Location = new Point(40, 1140);
        btnAdd.Margin = new Padding(3, 4, 3, 4);
        btnAdd.Name = "btnAdd";
        btnAdd.Size = new Size(250, 80);
        btnAdd.TabIndex = 3;
        btnAdd.Text = "+ Add Patient";
        btnAdd.UseVisualStyleBackColor = false;
        btnAdd.Click += btnAdd_Click;

        // btnUpdate
        btnUpdate.BackColor = Color.LightSkyBlue;
        btnUpdate.Font = new Font("Yu Gothic Medium", 12F, FontStyle.Bold);
        btnUpdate.Location = new Point(305, 1140);
        btnUpdate.Margin = new Padding(3, 4, 3, 4);
        btnUpdate.Name = "btnUpdate";
        btnUpdate.Size = new Size(250, 80);
        btnUpdate.TabIndex = 4;
        btnUpdate.Text = "Update Record";
        btnUpdate.UseVisualStyleBackColor = false;
        btnUpdate.Click += btnUpdate_Click;

        // btnDelete
        btnDelete.BackColor = Color.MistyRose;
        btnDelete.Font = new Font("Yu Gothic Medium", 12F, FontStyle.Bold);
        btnDelete.Location = new Point(570, 1140);
        btnDelete.Margin = new Padding(3, 4, 3, 4);
        btnDelete.Name = "btnDelete";
        btnDelete.Size = new Size(250, 80);
        btnDelete.TabIndex = 5;
        btnDelete.Text = "Deactivate Patient";
        btnDelete.UseVisualStyleBackColor = false;
        btnDelete.Click += btnDelete_Click;

        // btnRestore
        btnRestore.BackColor = Color.Honeydew;
        btnRestore.Enabled = false;
        btnRestore.Font = new Font("Yu Gothic Medium", 12F, FontStyle.Bold);
        btnRestore.Location = new Point(835, 1140);
        btnRestore.Margin = new Padding(3, 4, 3, 4);
        btnRestore.Name = "btnRestore";
        btnRestore.Size = new Size(250, 80);
        btnRestore.TabIndex = 6;
        btnRestore.Text = "Restore Patient";
        btnRestore.UseVisualStyleBackColor = false;
        btnRestore.Click += btnRestore_Click;

        // btnViewDischargeRecord
        btnViewDischargeRecord.BackColor = Color.LightSteelBlue;
        btnViewDischargeRecord.Enabled = false;
        btnViewDischargeRecord.Font = new Font("Yu Gothic Medium", 12F, FontStyle.Bold);
        btnViewDischargeRecord.Location = new Point(1100, 1140);
        btnViewDischargeRecord.Margin = new Padding(3, 4, 3, 4);
        btnViewDischargeRecord.Name = "btnViewDischargeRecord";
        btnViewDischargeRecord.Size = new Size(355, 80);
        btnViewDischargeRecord.TabIndex = 7;
        btnViewDischargeRecord.Text = "View Final Record";
        btnViewDischargeRecord.UseVisualStyleBackColor = false;
        btnViewDischargeRecord.Click += btnViewDischargeRecord_Click;

        // PatientMaintenanceUserControl
        AutoScaleDimensions = new SizeF(8F, 20F);
        AutoScaleMode = AutoScaleMode.Font;
        Controls.Add(pnlMainHandler);
        Margin = new Padding(3, 4, 3, 4);
        Name = "PatientMaintenanceUserControl";
        Size = new Size(1714, 1305);
        TabIndex = 0;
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

    #endregion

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
