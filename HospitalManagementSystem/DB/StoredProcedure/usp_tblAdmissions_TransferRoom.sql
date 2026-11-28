CREATE PROCEDURE dbo.usp_tblAdmissions_TransferRoom
    @AdmissionID   INT,
    @ToRoomNo      NVARCHAR(20),
    @ToBedNo       NVARCHAR(20)  = NULL,
    @Reason        NVARCHAR(500) = NULL,
    @TransferredBy NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @PatientID INT, @OldAssignmentID INT, @FromRoomNo NVARCHAR(20), @FromBedNo NVARCHAR(20);
        SELECT @PatientID = a.PatientID, @OldAssignmentID = a.AssignmentID,
               @FromRoomNo = ra.RoomNo, @FromBedNo = ra.BedNo
        FROM dbo.tblAdmissions a
        JOIN dbo.tblRoomAssignments ra ON ra.AssignmentID = a.AssignmentID
        WHERE a.AdmissionID = @AdmissionID AND a.Status = N'Admitted';

        IF @PatientID IS NULL
            RAISERROR(N'Active admission not found.', 16, 1);

        IF @FromRoomNo = @ToRoomNo AND ISNULL(@FromBedNo, N'') = ISNULL(@ToBedNo, N'')
            RAISERROR(N'Select a different room or bed for transfer.', 16, 1);

        DECLARE @Capacity INT, @RoomStatus NVARCHAR(30);
        SELECT @Capacity = Capacity, @RoomStatus = Status
        FROM dbo.tblRooms WITH (UPDLOCK, HOLDLOCK)
        WHERE RoomNo = @ToRoomNo AND IsActive = 1;

        IF @Capacity IS NULL OR @RoomStatus IN (N'Maintenance', N'Reserved')
            RAISERROR(N'Destination room is not available.', 16, 1);

        DECLARE @Occupied INT = (
            SELECT COUNT(*) FROM dbo.tblRoomAssignments WITH (UPDLOCK, HOLDLOCK)
            WHERE RoomNo = @ToRoomNo AND DischargeDate IS NULL AND AssignmentID <> @OldAssignmentID
        );
        IF @Occupied >= @Capacity
            RAISERROR(N'Destination room is at full capacity.', 16, 1);

        IF @ToBedNo IS NOT NULL AND EXISTS (
            SELECT 1 FROM dbo.tblRoomAssignments WITH (UPDLOCK, HOLDLOCK)
            WHERE RoomNo = @ToRoomNo AND BedNo = @ToBedNo AND DischargeDate IS NULL AND AssignmentID <> @OldAssignmentID)
            RAISERROR(N'Selected bed is already occupied.', 16, 1);

        DECLARE @Now DATETIME2(0) = SYSUTCDATETIME();

        UPDATE dbo.tblRoomAssignments SET DischargeDate = @Now WHERE AssignmentID = @OldAssignmentID;
        UPDATE dbo.tblRooms
        SET Status = CASE WHEN (SELECT COUNT(*) FROM dbo.tblRoomAssignments WHERE RoomNo = @FromRoomNo AND DischargeDate IS NULL) >= Capacity
                          THEN N'Occupied' ELSE N'Available' END,
            UpdatedAt = @Now
        WHERE RoomNo = @FromRoomNo AND Status IN (N'Available', N'Occupied');

        INSERT INTO dbo.tblRoomAssignments (PatientID, RoomNo, BedNo, AdmitDate, Notes, CreatedBy)
        VALUES (@PatientID, @ToRoomNo, @ToBedNo, @Now, @Reason, @TransferredBy);
        DECLARE @NewAssignmentID INT = CAST(SCOPE_IDENTITY() AS INT);

        UPDATE dbo.tblRooms
        SET Status = CASE WHEN (SELECT COUNT(*) FROM dbo.tblRoomAssignments WHERE RoomNo = @ToRoomNo AND DischargeDate IS NULL) >= Capacity
                          THEN N'Occupied' ELSE N'Available' END,
            UpdatedAt = @Now
        WHERE RoomNo = @ToRoomNo AND Status IN (N'Available', N'Occupied');

        UPDATE dbo.tblAdmissions SET AssignmentID = @NewAssignmentID, UpdatedAt = @Now WHERE AdmissionID = @AdmissionID;

        INSERT INTO dbo.tblRoomTransfers (AdmissionID, PatientID, FromRoomNo, FromBedNo, ToRoomNo, ToBedNo, Reason, TransferredBy, TransferDate)
        VALUES (@AdmissionID, @PatientID, @FromRoomNo, @FromBedNo, @ToRoomNo, @ToBedNo, @Reason, @TransferredBy, @Now);

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS TransferID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO