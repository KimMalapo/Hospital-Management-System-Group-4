namespace UI;

partial class RoomTransferForm
{
    private System.ComponentModel.IContainer? components = null;

    private System.Windows.Forms.Panel pnlMain = null!;
    private System.Windows.Forms.Label lblTitle = null!;
    private System.Windows.Forms.Label _lblCurrent = null!;
    private System.Windows.Forms.GroupBox grpTransfer = null!;
    private System.Windows.Forms.Label lblRoom = null!;
    private System.Windows.Forms.ComboBox _cmbRoom = null!;
    private System.Windows.Forms.Label lblBed = null!;
    private System.Windows.Forms.ComboBox _cmbBed = null!;
    private System.Windows.Forms.Label lblReason = null!;
    private System.Windows.Forms.TextBox _txtReason = null!;
    private System.Windows.Forms.GroupBox grpHistory = null!;
    private System.Windows.Forms.DataGridView _dgvHistory = null!;
    private System.Windows.Forms.Button _btnTransfer = null!;
    private System.Windows.Forms.Button _btnCancel = null!;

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
        _lblCurrent = new System.Windows.Forms.Label();
        grpTransfer = new System.Windows.Forms.GroupBox();
        lblRoom = new System.Windows.Forms.Label();
        _cmbRoom = new System.Windows.Forms.ComboBox();
        lblBed = new System.Windows.Forms.Label();
        _cmbBed = new System.Windows.Forms.ComboBox();
        lblReason = new System.Windows.Forms.Label();
        _txtReason = new System.Windows.Forms.TextBox();
        grpHistory = new System.Windows.Forms.GroupBox();
        _dgvHistory = new System.Windows.Forms.DataGridView();
        _btnTransfer = new System.Windows.Forms.Button();
        _btnCancel = new System.Windows.Forms.Button();

        pnlMain.SuspendLayout();
        grpTransfer.SuspendLayout();
        grpHistory.SuspendLayout();
        ((System.ComponentModel.ISupportInitialize)_dgvHistory).BeginInit();
        SuspendLayout();

        pnlMain.BackColor = System.Drawing.SystemColors.ControlLight;
        pnlMain.Controls.Add(lblTitle);
        pnlMain.Controls.Add(_lblCurrent);
        pnlMain.Controls.Add(grpTransfer);
        pnlMain.Controls.Add(grpHistory);
        pnlMain.Controls.Add(_btnTransfer);
        pnlMain.Controls.Add(_btnCancel);
        pnlMain.Dock = System.Windows.Forms.DockStyle.Fill;
        pnlMain.Size = new System.Drawing.Size(760, 620);

        lblTitle.AutoSize = true;
        lblTitle.Font = new System.Drawing.Font("Yu Gothic", 18F, System.Drawing.FontStyle.Bold);
        lblTitle.Location = new System.Drawing.Point(25, 18);
        lblTitle.Text = "Room & Bed Transfer";

        _lblCurrent.BackColor = System.Drawing.Color.FromArgb(239, 246, 255);
        _lblCurrent.BorderStyle = System.Windows.Forms.BorderStyle.FixedSingle;
        _lblCurrent.Font = new System.Drawing.Font("Yu Gothic Medium", 10.5F, System.Drawing.FontStyle.Bold);
        _lblCurrent.ForeColor = System.Drawing.Color.FromArgb(30, 64, 175);
        _lblCurrent.Location = new System.Drawing.Point(25, 62);
        _lblCurrent.Padding = new System.Windows.Forms.Padding(10, 0, 10, 0);
        _lblCurrent.Size = new System.Drawing.Size(710, 38);
        _lblCurrent.TextAlign = System.Drawing.ContentAlignment.MiddleLeft;

        grpTransfer.BackColor = System.Drawing.Color.WhiteSmoke;
        grpTransfer.Controls.Add(lblRoom);
        grpTransfer.Controls.Add(_cmbRoom);
        grpTransfer.Controls.Add(lblBed);
        grpTransfer.Controls.Add(_cmbBed);
        grpTransfer.Controls.Add(lblReason);
        grpTransfer.Controls.Add(_txtReason);
        grpTransfer.Font = new System.Drawing.Font("Yu Gothic Medium", 11F, System.Drawing.FontStyle.Bold);
        grpTransfer.Location = new System.Drawing.Point(25, 112);
        grpTransfer.Size = new System.Drawing.Size(710, 200);
        grpTransfer.TabStop = false;
        grpTransfer.Text = "New Room / Bed Assignment";

        lblRoom.AutoSize = true;
        lblRoom.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblRoom.Location = new System.Drawing.Point(20, 34);
        lblRoom.Text = "Destination Room *";

        _cmbRoom.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
        _cmbRoom.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _cmbRoom.Location = new System.Drawing.Point(20, 58);
        _cmbRoom.Size = new System.Drawing.Size(420, 27);
        _cmbRoom.SelectedIndexChanged += CmbRoom_SelectedIndexChanged;

        lblBed.AutoSize = true;
        lblBed.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblBed.Location = new System.Drawing.Point(460, 34);
        lblBed.Text = "Destination Bed";

        _cmbBed.DropDownStyle = System.Windows.Forms.ComboBoxStyle.DropDownList;
        _cmbBed.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _cmbBed.Location = new System.Drawing.Point(460, 58);
        _cmbBed.Size = new System.Drawing.Size(230, 27);

        lblReason.AutoSize = true;
        lblReason.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        lblReason.Location = new System.Drawing.Point(20, 98);
        lblReason.Text = "Transfer Reason *";

        _txtReason.Font = new System.Drawing.Font("Yu Gothic", 10.5F);
        _txtReason.Location = new System.Drawing.Point(20, 122);
        _txtReason.MaxLength = 500;
        _txtReason.Multiline = true;
        _txtReason.Size = new System.Drawing.Size(670, 62);

        grpHistory.BackColor = System.Drawing.Color.WhiteSmoke;
        grpHistory.Controls.Add(_dgvHistory);
        grpHistory.Font = new System.Drawing.Font("Yu Gothic Medium", 11F, System.Drawing.FontStyle.Bold);
        grpHistory.Location = new System.Drawing.Point(25, 325);
        grpHistory.Size = new System.Drawing.Size(710, 215);
        grpHistory.TabStop = false;
        grpHistory.Text = "Transfer History";

        _dgvHistory.AllowUserToAddRows = false;
        _dgvHistory.AllowUserToDeleteRows = false;
        _dgvHistory.AutoSizeColumnsMode = System.Windows.Forms.DataGridViewAutoSizeColumnsMode.Fill;
        _dgvHistory.BackgroundColor = System.Drawing.Color.White;
        _dgvHistory.Location = new System.Drawing.Point(20, 34);
        _dgvHistory.ReadOnly = true;
        _dgvHistory.RowHeadersVisible = false;
        _dgvHistory.Size = new System.Drawing.Size(670, 165);

        _btnTransfer.BackColor = System.Drawing.Color.LightGreen;
        _btnTransfer.Font = new System.Drawing.Font("Yu Gothic Medium", 11F, System.Drawing.FontStyle.Bold);
        _btnTransfer.Location = new System.Drawing.Point(25, 555);
        _btnTransfer.Name = "btnSaveTransfer";
        _btnTransfer.Size = new System.Drawing.Size(220, 46);
        _btnTransfer.Text = "Confirm Transfer";
        _btnTransfer.Click += BtnTransfer_Click;

        _btnCancel.DialogResult = System.Windows.Forms.DialogResult.Cancel;
        _btnCancel.Font = new System.Drawing.Font("Yu Gothic Medium", 11F, System.Drawing.FontStyle.Bold);
        _btnCancel.Location = new System.Drawing.Point(260, 555);
        _btnCancel.Name = "btnCancel";
        _btnCancel.Size = new System.Drawing.Size(150, 46);
        _btnCancel.Text = "Close";

        AutoScaleDimensions = new System.Drawing.SizeF(7F, 15F);
        AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
        CancelButton = _btnCancel;
        ClientSize = new System.Drawing.Size(760, 620);
        Controls.Add(pnlMain);
        FormBorderStyle = System.Windows.Forms.FormBorderStyle.FixedDialog;
        MaximizeBox = false;
        MinimizeBox = false;
        Name = "RoomTransferForm";
        StartPosition = System.Windows.Forms.FormStartPosition.CenterParent;
        Text = "Room & Bed Transfer";
        Load += RoomTransferForm_Load;

        pnlMain.ResumeLayout(false);
        pnlMain.PerformLayout();
        grpTransfer.ResumeLayout(false);
        grpTransfer.PerformLayout();
        grpHistory.ResumeLayout(false);
        ((System.ComponentModel.ISupportInitialize)_dgvHistory).EndInit();
        ResumeLayout(false);
    }
}