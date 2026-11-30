-- One row per bed of a room. New beds are Available; the admission, transfer and discharge procedures keep Status in step.
CREATE TABLE dbo.tblBeds
(
    BedID     INT IDENTITY(1,1) NOT NULL,
    RoomNo    NVARCHAR(20)      NOT NULL,
    BedNo     NVARCHAR(20)      NOT NULL,          -- Bed-1, Bed-2, ... (the names the admission screen uses)
    Status    NVARCHAR(20)      NOT NULL CONSTRAINT DF_tblBeds_Status DEFAULT (N'Available'),
    IsActive  BIT               NOT NULL CONSTRAINT DF_tblBeds_IsActive DEFAULT (1),
    CreatedAt DATETIME2(0)      NOT NULL CONSTRAINT DF_tblBeds_CreatedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2(0)      NULL,
    CONSTRAINT PK_tblBeds PRIMARY KEY CLUSTERED (BedID),
    CONSTRAINT FK_tblBeds_Room FOREIGN KEY (RoomNo) REFERENCES dbo.tblRooms (RoomNo),
    CONSTRAINT UQ_tblBeds_Room_Bed UNIQUE (RoomNo, BedNo),
    CONSTRAINT CK_tblBeds_Status CHECK (Status IN (N'Available', N'Occupied', N'Maintenance'))
);
GO
