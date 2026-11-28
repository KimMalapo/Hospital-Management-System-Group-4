CREATE PROCEDURE dbo.usp_tblAdmissions_Discharge
    @AdmissionID      INT,
    @DischargeSummary NVARCHAR(1000) = NULL,
    @DischargedBy     NVARCHAR(200)  = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        DECLARE @Status NVARCHAR(20), @AssignmentID INT, @RoomNo NVARCHAR(20);

        SELECT @Status = Status, @AssignmentID = AssignmentID
        FROM dbo.tblAdmissions WITH (UPDLOCK) WHERE AdmissionID = @AdmissionID;

        IF @Status IS NULL RAISERROR(N'The admission was not found.', 16, 1);
        IF @Status <> N'Admitted' RAISERROR(N'This admission is not active.', 16, 1);

        IF NOT EXISTS (SELECT 1 FROM dbo.tblBills WHERE AdmissionID = @AdmissionID AND Status = N'Paid')
           AND NOT EXISTS (SELECT 1 FROM dbo.tblDischargeAgreements WHERE AdmissionID = @AdmissionID)
            RAISERROR(N'The bill must be fully paid or a promissory payment agreement must be recorded before discharge.', 16, 1);

        SELECT @RoomNo = RoomNo FROM dbo.tblRoomAssignments WHERE AssignmentID = @AssignmentID;

        SELECT @RoomNo = RoomNo
        FROM dbo.tblRooms WITH (UPDLOCK, HOLDLOCK)
        WHERE RoomNo = @RoomNo;

        UPDATE dbo.tblRoomAssignments
        SET DischargeDate = CASE WHEN SYSUTCDATETIME() < AdmitDate THEN AdmitDate ELSE SYSUTCDATETIME() END
        WHERE AssignmentID = @AssignmentID AND DischargeDate IS NULL;

        UPDATE dbo.tblRooms
        SET Status = CASE WHEN (SELECT COUNT(*) FROM dbo.tblRoomAssignments
                                WHERE RoomNo = @RoomNo AND DischargeDate IS NULL) >= Capacity
                          THEN N'Occupied' ELSE N'Available' END,
            UpdatedAt = SYSUTCDATETIME()
        WHERE RoomNo = @RoomNo AND Status IN (N'Available', N'Occupied');

        UPDATE dbo.tblAdmissions
        SET Status = N'Discharged',
            DischargeDate = CASE WHEN SYSUTCDATETIME() < AdmitDate THEN AdmitDate ELSE SYSUTCDATETIME() END,
            DischargeSummary = @DischargeSummary,
            UpdatedAt = SYSUTCDATETIME()
        WHERE AdmissionID = @AdmissionID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO