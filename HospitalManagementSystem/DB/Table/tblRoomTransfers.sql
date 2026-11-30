CREATE TABLE dbo.tblRoomTransfers
(
    TransferID   INT IDENTITY(1,1) NOT NULL,
    AdmissionID  INT               NOT NULL,
    PatientID    INT               NOT NULL,
    FromRoomNo   NVARCHAR(20)      NOT NULL,
    FromBedNo    NVARCHAR(20)      NULL,
    ToRoomNo     NVARCHAR(20)      NOT NULL,
    ToBedNo      NVARCHAR(20)      NULL,
    Reason       NVARCHAR(500)     NULL,
    TransferredBy NVARCHAR(200)    NULL,
    TransferDate DATETIME2(0)      NOT NULL CONSTRAINT DF_tblRoomTransfers_Date DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_tblRoomTransfers PRIMARY KEY CLUSTERED (TransferID),
    CONSTRAINT FK_tblRoomTransfers_Admission FOREIGN KEY (AdmissionID) REFERENCES dbo.tblAdmissions (AdmissionID),
    CONSTRAINT FK_tblRoomTransfers_Patient FOREIGN KEY (PatientID) REFERENCES dbo.tblPatients (PatientID)
);
GO