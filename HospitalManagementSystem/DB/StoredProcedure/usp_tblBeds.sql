-- Beds of a room. Every room has one bed per unit of capacity (Bed-1, Bed-2, ...), Available until a patient is admitted.

-- Creates the missing beds of a room (safe to call any number of times). Beds above a lowered capacity are retired
-- when empty; occupied ones are left alone so no patient loses a bed.
CREATE PROCEDURE dbo.usp_tblBeds_EnsureForRoom
    @RoomNo NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Capacity INT = (SELECT Capacity FROM dbo.tblRooms WHERE RoomNo = @RoomNo);
    IF @Capacity IS NULL RETURN;

    INSERT INTO dbo.tblBeds (RoomNo, BedNo)
    SELECT @RoomNo, N'Bed-' + CAST(n.n AS NVARCHAR(10))
    FROM  (SELECT TOP (@Capacity) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n FROM sys.all_objects) n
    WHERE NOT EXISTS (SELECT 1 FROM dbo.tblBeds b WHERE b.RoomNo = @RoomNo AND b.BedNo = N'Bed-' + CAST(n.n AS NVARCHAR(10)));

    -- beds inside the capacity are in use again; beds outside it are retired when empty
    UPDATE dbo.tblBeds SET IsActive = 1, UpdatedAt = SYSUTCDATETIME()
    WHERE RoomNo = @RoomNo AND IsActive = 0
      AND BedNo IN (SELECT N'Bed-' + CAST(n.n AS NVARCHAR(10))
                    FROM (SELECT TOP (@Capacity) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n FROM sys.all_objects) n);

    UPDATE b SET IsActive = 0, UpdatedAt = SYSUTCDATETIME()
    FROM dbo.tblBeds b
    WHERE b.RoomNo = @RoomNo AND b.IsActive = 1 AND b.Status <> N'Occupied'
      AND b.BedNo NOT IN (SELECT N'Bed-' + CAST(n.n AS NVARCHAR(10))
                          FROM (SELECT TOP (@Capacity) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n FROM sys.all_objects) n);
END
GO

-- Every active bed of a room with the patient in it (if any).
CREATE PROCEDURE dbo.usp_tblBeds_GetByRoom
    @RoomNo NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT b.BedID, b.RoomNo, b.BedNo, b.Status,
           a.AdmissionID, a.AdmissionNo, p.PatientID,
           p.LastName + N', ' + p.FirstName AS PatientName
    FROM   dbo.tblBeds b
    LEFT JOIN dbo.tblAdmissions a ON a.BedID = b.BedID AND a.Status = N'Admitted'
    LEFT JOIN dbo.tblPatients   p ON p.PatientID = a.PatientID
    WHERE  b.RoomNo = @RoomNo AND b.IsActive = 1
    ORDER BY b.BedID;
END
GO

-- Admin: take a bed out of use (Maintenance) or put it back (Available). An occupied bed cannot be changed.
CREATE PROCEDURE dbo.usp_tblBeds_SetStatus
    @BedID  INT,
    @Status NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    IF @Status NOT IN (N'Available', N'Maintenance')
        THROW 50010, N'A bed can only be set to Available or Maintenance. Occupied is set by admitting a patient.', 1;
    IF EXISTS (SELECT 1 FROM dbo.tblBeds WHERE BedID = @BedID AND Status = N'Occupied')
        THROW 50011, N'The bed is occupied. Transfer or discharge the patient first.', 1;

    UPDATE dbo.tblBeds SET Status = @Status, UpdatedAt = SYSUTCDATETIME() WHERE BedID = @BedID;
    SELECT @@ROWCOUNT AS AffectedRows;
END
GO
