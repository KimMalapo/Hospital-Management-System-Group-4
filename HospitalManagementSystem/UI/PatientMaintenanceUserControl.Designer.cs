namespace UI
{
    partial class PatientMaintenanceUserControl
    {
        /// <summary> 
        /// Required designer variable.
        /// </summary>
        private System.ComponentModel.IContainer components = null;

        /// <summary> 
        /// Clean up any resources being used.
        /// </summary>
        /// <param name="disposing">true if managed resources should be disposed; otherwise, false.</param>
        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
            {
                components.Dispose();
            }
            base.Dispose(disposing);
        }

        #region Component Designer generated code

        /// <summary> 
        /// Required method for Designer support - do not modify 
        /// the contents of this method with the code editor.
        /// </summary>
        private void InitializeComponent()
        {
            pnlMainHandler = new Panel();
            lblTitle = new Label();
            grpPatientDetails = new GroupBox();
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
            pnlMainHandler.SuspendLayout();
            grpPatientDetails.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)numAge).BeginInit();
            grpList.SuspendLayout();
            ((System.ComponentModel.ISupportInitialize)dgvPatients).BeginInit();
            SuspendLayout();
            // 
            // pnlMainHandler
            // 
            pnlMainHandler.BackColor = SystemColors.ActiveBorder;
            pnlMainHandler.Controls.Add(lblTitle);
            pnlMainHandler.Controls.Add(grpPatientDetails);
            pnlMainHandler.Controls.Add(grpList);
            pnlMainHandler.Controls.Add(btnAdd);
            pnlMainHandler.Controls.Add(btnUpdate);
            pnlMainHandler.Controls.Add(btnDelete);
            pnlMainHandler.Location = new Point(1, 3);
            pnlMainHandler.Margin = new Padding(3, 4, 3, 4);
            pnlMainHandler.Name = "pnlMainHandler";
            pnlMainHandler.Size = new Size(1703, 1293);
            pnlMainHandler.TabIndex = 0;
            // 
            // lblTitle
            // 
            lblTitle.AutoSize = true;
            lblTitle.Font = new Font("Yu Gothic", 24F, FontStyle.Bold);
            lblTitle.Location = new Point(40, 33);
            lblTitle.Name = "lblTitle";
            lblTitle.Size = new Size(666, 52);
            lblTitle.TabIndex = 0;
            lblTitle.Text = "Patient Information Maintenance";
            // 
            // grpPatientDetails
            // 
            grpPatientDetails.BackColor = Color.WhiteSmoke;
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
            grpPatientDetails.Font = new Font("Yu Gothic Medium", 12F, FontStyle.Bold);
            grpPatientDetails.Location = new Point(40, 113);
            grpPatientDetails.Margin = new Padding(3, 4, 3, 4);
            grpPatientDetails.Name = "grpPatientDetails";
            grpPatientDetails.Padding = new Padding(3, 4, 3, 4);
            grpPatientDetails.Size = new Size(549, 1000);
            grpPatientDetails.TabIndex = 1;
            grpPatientDetails.TabStop = false;
            grpPatientDetails.Text = "Patient Details";
            // 
            // lblPatientID
            // 
            lblPatientID.AutoSize = true;
            lblPatientID.Font = new Font("Yu Gothic", 11F);
            lblPatientID.Location = new Point(29, 60);
            lblPatientID.Name = "lblPatientID";
            lblPatientID.Size = new Size(107, 25);
            lblPatientID.TabIndex = 0;
            lblPatientID.Text = "Patient ID:";
            // 
            // txtPatientID
            // 
            txtPatientID.Font = new Font("Yu Gothic", 11F);
            txtPatientID.Location = new Point(171, 53);
            txtPatientID.Margin = new Padding(3, 4, 3, 4);
            txtPatientID.Name = "txtPatientID";
            txtPatientID.Size = new Size(342, 37);
            txtPatientID.TabIndex = 1;
            // 
            // lblFirstName
            // 
            lblFirstName.AutoSize = true;
            lblFirstName.Font = new Font("Yu Gothic", 11F);
            lblFirstName.Location = new Point(29, 127);
            lblFirstName.Name = "lblFirstName";
            lblFirstName.Size = new Size(115, 25);
            lblFirstName.TabIndex = 2;
            lblFirstName.Text = "First Name:";
            // 
            // txtFirstName
            // 
            txtFirstName.Font = new Font("Yu Gothic", 11F);
            txtFirstName.Location = new Point(171, 120);
            txtFirstName.Margin = new Padding(3, 4, 3, 4);
            txtFirstName.Name = "txtFirstName";
            txtFirstName.Size = new Size(342, 37);
            txtFirstName.TabIndex = 3;
            // 
            // lblLastName
            // 
            lblLastName.AutoSize = true;
            lblLastName.Font = new Font("Yu Gothic", 11F);
            lblLastName.Location = new Point(29, 193);
            lblLastName.Name = "lblLastName";
            lblLastName.Size = new Size(113, 25);
            lblLastName.TabIndex = 4;
            lblLastName.Text = "Last Name:";
            // 
            // txtLastName
            // 
            txtLastName.Font = new Font("Yu Gothic", 11F);
            txtLastName.Location = new Point(171, 187);
            txtLastName.Margin = new Padding(3, 4, 3, 4);
            txtLastName.Name = "txtLastName";
            txtLastName.Size = new Size(342, 37);
            txtLastName.TabIndex = 5;
            // 
            // lblAge
            // 
            lblAge.AutoSize = true;
            lblAge.Font = new Font("Yu Gothic", 11F);
            lblAge.Location = new Point(29, 260);
            lblAge.Name = "lblAge";
            lblAge.Size = new Size(50, 25);
            lblAge.TabIndex = 6;
            lblAge.Text = "Age:";
            // 
            // numAge
            // 
            numAge.Font = new Font("Yu Gothic", 11F);
            numAge.Location = new Point(171, 253);
            numAge.Margin = new Padding(3, 4, 3, 4);
            numAge.Maximum = new decimal(new int[] { 150, 0, 0, 0 });
            numAge.Name = "numAge";
            numAge.Size = new Size(137, 37);
            numAge.TabIndex = 7;
            // 
            // lblGender
            // 
            lblGender.AutoSize = true;
            lblGender.Font = new Font("Yu Gothic", 11F);
            lblGender.Location = new Point(29, 327);
            lblGender.Name = "lblGender";
            lblGender.Size = new Size(82, 25);
            lblGender.TabIndex = 8;
            lblGender.Text = "Gender:";
            // 
            // cmbGender
            // 
            cmbGender.DropDownStyle = ComboBoxStyle.DropDownList;
            cmbGender.Font = new Font("Yu Gothic", 11F);
            cmbGender.FormattingEnabled = true;
            cmbGender.Location = new Point(171, 320);
            cmbGender.Margin = new Padding(3, 4, 3, 4);
            cmbGender.Name = "cmbGender";
            cmbGender.Size = new Size(342, 31);
            cmbGender.TabIndex = 9;
            // 
            // lblAddress
            // 
            lblAddress.AutoSize = true;
            lblAddress.Font = new Font("Yu Gothic", 11F);
            lblAddress.Location = new Point(29, 393);
            lblAddress.Name = "lblAddress";
            lblAddress.Size = new Size(89, 25);
            lblAddress.TabIndex = 10;
            lblAddress.Text = "Address:";
            // 
            // txtAddress
            // 
            txtAddress.Font = new Font("Yu Gothic", 11F);
            txtAddress.Location = new Point(171, 387);
            txtAddress.Margin = new Padding(3, 4, 3, 4);
            txtAddress.Multiline = true;
            txtAddress.Name = "txtAddress";
            txtAddress.Size = new Size(342, 132);
            txtAddress.TabIndex = 11;
            // 
            // lblContactNo
            // 
            lblContactNo.AutoSize = true;
            lblContactNo.Font = new Font("Yu Gothic", 11F);
            lblContactNo.Location = new Point(29, 553);
            lblContactNo.Name = "lblContactNo";
            lblContactNo.Size = new Size(117, 25);
            lblContactNo.TabIndex = 12;
            lblContactNo.Text = "Contact No:";
            // 
            // txtContactNo
            // 
            txtContactNo.Font = new Font("Yu Gothic", 11F);
            txtContactNo.Location = new Point(171, 547);
            txtContactNo.Margin = new Padding(3, 4, 3, 4);
            txtContactNo.Name = "txtContactNo";
            txtContactNo.Size = new Size(342, 37);
            txtContactNo.TabIndex = 13;
            txtContactNo.TextChanged += txtContactNo_TextChanged;
            // 
            // lblAdmissionStatus
            // 
            lblAdmissionStatus.AutoSize = true;
            lblAdmissionStatus.Font = new Font("Yu Gothic", 11F);
            lblAdmissionStatus.Location = new Point(29, 627);
            lblAdmissionStatus.Name = "lblAdmissionStatus";
            lblAdmissionStatus.Size = new Size(171, 25);
            lblAdmissionStatus.TabIndex = 14;
            lblAdmissionStatus.Text = "Admission Status:";
            // 
            // lblAdmissionStatusVal
            // 
            lblAdmissionStatusVal.AutoSize = true;
            lblAdmissionStatusVal.Font = new Font("Yu Gothic Medium", 11F, FontStyle.Bold);
            lblAdmissionStatusVal.ForeColor = Color.DimGray;
            lblAdmissionStatusVal.Location = new Point(189, 627);
            lblAdmissionStatusVal.Name = "lblAdmissionStatusVal";
            lblAdmissionStatusVal.Size = new Size(141, 25);
            lblAdmissionStatusVal.TabIndex = 15;
            lblAdmissionStatusVal.Text = "Not Admitted";
            // 
            // btnClear
            // 
            btnClear.Font = new Font("Yu Gothic Medium", 11F, FontStyle.Bold);
            btnClear.Location = new Point(171, 693);
            btnClear.Margin = new Padding(3, 4, 3, 4);
            btnClear.Name = "btnClear";
            btnClear.Size = new Size(343, 60);
            btnClear.TabIndex = 16;
            btnClear.Text = "Clear Form";
            btnClear.UseVisualStyleBackColor = true;
            btnClear.Click += btnClear_Click;
            // 
            // grpList
            // 
            grpList.BackColor = Color.WhiteSmoke;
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
            // 
            // txtSearch
            // 
            txtSearch.Font = new Font("Yu Gothic", 11F);
            txtSearch.Location = new Point(697, 47);
            txtSearch.Margin = new Padding(3, 4, 3, 4);
            txtSearch.Name = "txtSearch";
            txtSearch.Size = new Size(319, 37);
            txtSearch.TabIndex = 1;
            // 
            // lblSearch
            // 
            lblSearch.AutoSize = true;
            lblSearch.Font = new Font("Yu Gothic", 11F);
            lblSearch.Location = new Point(554, 53);
            lblSearch.Name = "lblSearch";
            lblSearch.Size = new Size(149, 25);
            lblSearch.TabIndex = 0;
            lblSearch.Text = "Search Patient:";
            // 
            // dgvPatients
            // 
            dgvPatients.AllowUserToAddRows = false;
            dgvPatients.AllowUserToDeleteRows = false;
            dgvPatients.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
            dgvPatients.BackgroundColor = Color.White;
            dgvPatients.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            dgvPatients.Columns.AddRange(new DataGridViewColumn[] { colPatientID, colFirstName, colLastName, colAge, colGender, colAddress, colContact, colAdmissionStatus, colAssignedRoom });
            dgvPatients.Location = new Point(0, 120);
            dgvPatients.Margin = new Padding(3, 4, 3, 4);
            dgvPatients.MultiSelect = false;
            dgvPatients.Name = "dgvPatients";
            dgvPatients.ReadOnly = true;
            dgvPatients.RowHeadersWidth = 51;
            dgvPatients.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
            dgvPatients.Size = new Size(1097, 860);
            dgvPatients.TabIndex = 2;
            dgvPatients.SelectionChanged += dgvPatients_SelectionChanged;
            // 
            // colPatientID
            // 
            colPatientID.HeaderText = "Patient ID";
            colPatientID.MinimumWidth = 6;
            colPatientID.Name = "colPatientID";
            colPatientID.ReadOnly = true;
            // 
            // colFirstName
            // 
            colFirstName.HeaderText = "First Name";
            colFirstName.MinimumWidth = 6;
            colFirstName.Name = "colFirstName";
            colFirstName.ReadOnly = true;
            // 
            // colLastName
            // 
            colLastName.HeaderText = "Last Name";
            colLastName.MinimumWidth = 6;
            colLastName.Name = "colLastName";
            colLastName.ReadOnly = true;
            // 
            // colAge
            // 
            colAge.HeaderText = "Age";
            colAge.MinimumWidth = 6;
            colAge.Name = "colAge";
            colAge.ReadOnly = true;
            // 
            // colGender
            // 
            colGender.HeaderText = "Gender";
            colGender.MinimumWidth = 6;
            colGender.Name = "colGender";
            colGender.ReadOnly = true;
            // 
            // colAddress
            // 
            colAddress.HeaderText = "Address";
            colAddress.MinimumWidth = 6;
            colAddress.Name = "colAddress";
            colAddress.ReadOnly = true;
            // 
            // colContact
            // 
            colContact.HeaderText = "Contact No";
            colContact.MinimumWidth = 6;
            colContact.Name = "colContact";
            colContact.ReadOnly = true;
            // 
            // colAdmissionStatus
            // 
            colAdmissionStatus.HeaderText = "Status";
            colAdmissionStatus.MinimumWidth = 6;
            colAdmissionStatus.Name = "colAdmissionStatus";
            colAdmissionStatus.ReadOnly = true;
            // 
            // colAssignedRoom
            // 
            colAssignedRoom.HeaderText = "Room/Bed";
            colAssignedRoom.MinimumWidth = 6;
            colAssignedRoom.Name = "colAssignedRoom";
            colAssignedRoom.ReadOnly = true;
            // 
            // btnAdd
            // 
            btnAdd.BackColor = Color.LightGreen;
            btnAdd.Font = new Font("Yu Gothic Medium", 12F, FontStyle.Bold);
            btnAdd.Location = new Point(40, 1140);
            btnAdd.Margin = new Padding(3, 4, 3, 4);
            btnAdd.Name = "btnAdd";
            btnAdd.Size = new Size(286, 80);
            btnAdd.TabIndex = 3;
            btnAdd.Text = "+ Add Patient";
            btnAdd.UseVisualStyleBackColor = false;
            btnAdd.Click += btnAdd_Click;
            // 
            // btnUpdate
            // 
            btnUpdate.BackColor = Color.LightSkyBlue;
            btnUpdate.Font = new Font("Yu Gothic Medium", 12F, FontStyle.Bold);
            btnUpdate.Location = new Point(343, 1140);
            btnUpdate.Margin = new Padding(3, 4, 3, 4);
            btnUpdate.Name = "btnUpdate";
            btnUpdate.Size = new Size(286, 80);
            btnUpdate.TabIndex = 4;
            btnUpdate.Text = "Update Record";
            btnUpdate.UseVisualStyleBackColor = false;
            btnUpdate.Click += btnUpdate_Click;
            // 
            // btnDelete
            // 
            btnDelete.BackColor = Color.MistyRose;
            btnDelete.Font = new Font("Yu Gothic Medium", 12F, FontStyle.Bold);
            btnDelete.Location = new Point(646, 1140);
            btnDelete.Margin = new Padding(3, 4, 3, 4);
            btnDelete.Name = "btnDelete";
            btnDelete.Size = new Size(286, 80);
            btnDelete.TabIndex = 5;
            btnDelete.Text = "Deactivate Patient";
            btnDelete.UseVisualStyleBackColor = false;
            btnDelete.Click += btnDelete_Click;
            // 
            // PatientMaintenanceUserControl
            // 
            AutoScaleDimensions = new SizeF(8F, 20F);
            AutoScaleMode = AutoScaleMode.Font;
            Controls.Add(pnlMainHandler);
            Margin = new Padding(3, 4, 3, 4);
            Name = "PatientMaintenanceUserControl";
            Size = new Size(1714, 1305);
            Load += PatientMaintenanceUserControl_Load;
            pnlMainHandler.ResumeLayout(false);
            pnlMainHandler.PerformLayout();
            grpPatientDetails.ResumeLayout(false);
            grpPatientDetails.PerformLayout();
            ((System.ComponentModel.ISupportInitialize)numAge).EndInit();
            grpList.ResumeLayout(false);
            grpList.PerformLayout();
            ((System.ComponentModel.ISupportInitialize)dgvPatients).EndInit();
            ResumeLayout(false);
        }

        #endregion

        private Panel pnlMainHandler;
        private Label lblTitle;
        private GroupBox grpPatientDetails;
        private Label lblPatientID;
        private TextBox txtPatientID;
        private Label lblFirstName;
        private TextBox txtFirstName;
        private Label lblLastName;
        private TextBox txtLastName;
        private Label lblAge;
        private NumericUpDown numAge;
        private Label lblGender;
        private ComboBox cmbGender;
        private Label lblAddress;
        private TextBox txtAddress;
        private Label lblContactNo;
        private TextBox txtContactNo;
        private Label lblAdmissionStatus;
        private Label lblAdmissionStatusVal;
        private Button btnClear;
        private GroupBox grpList;
        private Label lblSearch;
        private TextBox txtSearch;
        private DataGridView dgvPatients;
        private DataGridViewTextBoxColumn colPatientID;
        private DataGridViewTextBoxColumn colFirstName;
        private DataGridViewTextBoxColumn colLastName;
        private DataGridViewTextBoxColumn colAge;
        private DataGridViewTextBoxColumn colGender;
        private DataGridViewTextBoxColumn colAddress;
        private DataGridViewTextBoxColumn colContact;
        private DataGridViewTextBoxColumn colAdmissionStatus;
        private DataGridViewTextBoxColumn colAssignedRoom;
        private Button btnAdd;
        private Button btnUpdate;
        private Button btnDelete;
    }
}