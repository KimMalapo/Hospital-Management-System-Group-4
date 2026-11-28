CREATE TABLE dbo.tblRoomAssignments
(
    AssignmentID  INT IDENTITY(1,1) NOT NULL,
    PatientID     INT               NOT NULL,
    RoomNo        NVARCHAR(20)      NOT NULL,
    BedNo         NVARCHAR(20)      NULL, -- e.g., 'Bed 1', 'Bed 2'
    AdmitDate     DATETIME2(0)      NOT NULL CONSTRAINT DF_tblRoomAssignments_AdmitDate DEFAULT (SYSUTCDATETIME()),
    DischargeDate DATETIME2(0)      NULL,
    Notes         NVARCHAR(500)     NULL,
    CreatedBy     NVARCHAR(200)     NULL,
    CreatedAt     DATETIME2(0)      NOT NULL CONSTRAINT DF_tblRoomAssignments_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT PK_tblRoomAssignments PRIMARY KEY CLUSTERED (AssignmentID),
    CONSTRAINT FK_tblRoomAssignments_Patient FOREIGN KEY (PatientID) REFERENCES dbo.tblPatients (PatientID),
    CONSTRAINT FK_tblRoomAssignments_Room FOREIGN KEY (RoomNo) REFERENCES dbo.tblRooms (RoomNo)
);
GO

CREATE UNIQUE NONCLUSTERED INDEX UQ_tblRoomAssignments_ActiveBed
    ON dbo.tblRoomAssignments (RoomNo, BedNo)
    WHERE DischargeDate IS NULL AND BedNo IS NOT NULL;
GO