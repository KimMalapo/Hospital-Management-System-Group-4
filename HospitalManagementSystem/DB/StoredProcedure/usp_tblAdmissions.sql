CREATE PROCEDURE dbo.usp_tblAdmissions_Admit
    @PatientID              INT,
    @RoomNo                 NVARCHAR(20),
    @BedNo                  NVARCHAR(20)   = NULL,
    @DepartmentCode         NVARCHAR(50)   = NULL,
    @DiagnosisCode          NVARCHAR(50)   = NULL,
    @Symptoms               NVARCHAR(1000) = NULL,
    @Diagnosis              NVARCHAR(1000) = NULL,
    @DoctorUserID           INT            = NULL,
    @AttendingPhysician     NVARCHAR(200)  = NULL,
    @DoctorSpecialty        NVARCHAR(100)  = NULL,
    @NurseUserID            INT            = NULL,
    @AppointedNurse         NVARCHAR(200)  = NULL,
    @CompanionName          NVARCHAR(200)  = NULL,
    @CompanionRelation      NVARCHAR(50)   = NULL,
    @CompanionRelationOther NVARCHAR(100)  = NULL,
    @CompanionContact       NVARCHAR(50)   = NULL,
    @Reason                 NVARCHAR(500)  = NULL,
    @AdmitDate              DATETIME2(0)   = NULL,
    @CreatedBy              NVARCHAR(200)  = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.tblPatients WHERE PatientID = @PatientID AND IsActive = 1)
            RAISERROR(N'The patient was not found or is inactive.', 16, 1);

        IF EXISTS (SELECT 1 FROM dbo.tblAdmissions WHERE PatientID = @PatientID AND Status = N'Admitted')
            RAISERROR(N'This patient is already admitted. Discharge the current admission first.', 16, 1);

        DECLARE @Capacity INT, @RoomStatus NVARCHAR(30);
        SELECT @Capacity = Capacity, @RoomStatus = Status
        FROM dbo.tblRooms WITH (UPDLOCK, HOLDLOCK)
        WHERE RoomNo = @RoomNo AND IsActive = 1;

        IF @Capacity IS NULL
            RAISERROR(N'The room was not found or is inactive.', 16, 1);

        IF @RoomStatus IN (N'Maintenance', N'Reserved')
            RAISERROR(N'The room is not available for admission.', 16, 1);

        DECLARE @Occupied INT =
            (SELECT COUNT(*) FROM dbo.tblRoomAssignments WITH (UPDLOCK, HOLDLOCK)
             WHERE RoomNo = @RoomNo AND DischargeDate IS NULL);
        IF @Occupied >= @Capacity
            RAISERROR(N'The room is at full capacity. Select another room.', 16, 1);

        IF @BedNo IS NOT NULL AND EXISTS (
            SELECT 1 FROM dbo.tblRoomAssignments WITH (UPDLOCK, HOLDLOCK)
            WHERE RoomNo = @RoomNo AND BedNo = @BedNo AND DischargeDate IS NULL)
            RAISERROR(N'The selected bed is already occupied. Choose another bed.', 16, 1);

        IF @DepartmentCode IS NOT NULL AND NOT EXISTS
            (SELECT 1 FROM dbo.tblDepartmentTypes WHERE Code = @DepartmentCode AND IsDeleted = 0)
            RAISERROR(N'The department was not found.', 16, 1);

        -- Only validate DiagnosisCode if a lookup code was explicitly supplied
        IF @DiagnosisCode IS NOT NULL AND LTRIM(RTRIM(@DiagnosisCode)) <> N'' AND NOT EXISTS
            (SELECT 1 FROM dbo.tblDiagnosisCodes WHERE Code = @DiagnosisCode AND IsDeleted = 0)
            RAISERROR(N'The diagnosis code was not found.', 16, 1);

        DECLARE @When DATETIME2(0) = ISNULL(@AdmitDate, SYSUTCDATETIME());

        INSERT INTO dbo.tblRoomAssignments (PatientID, RoomNo, BedNo, AdmitDate, Notes, CreatedBy)
        VALUES (@PatientID, @RoomNo, @BedNo, @When, @Reason, @CreatedBy);
        DECLARE @AssignmentID INT = CAST(SCOPE_IDENTITY() AS INT);

        UPDATE dbo.tblRooms
        SET Status = CASE WHEN @Occupied + 1 >= @Capacity THEN N'Occupied' ELSE N'Available' END,
            UpdatedAt = SYSUTCDATETIME()
        WHERE RoomNo = @RoomNo;

        INSERT INTO dbo.tblAdmissions
            (PatientID, AssignmentID, DepartmentCode, DiagnosisCode, Symptoms, Diagnosis,
             DoctorUserID, AttendingPhysician, DoctorSpecialty, NurseUserID, AppointedNurse,
             CompanionName, CompanionRelation, CompanionRelationOther, CompanionContact,
             Reason, AdmitDate, CreatedBy)
        VALUES
            (@PatientID, @AssignmentID, @DepartmentCode, @DiagnosisCode, @Symptoms, @Diagnosis,
             @DoctorUserID, @AttendingPhysician, @DoctorSpecialty, @NurseUserID, @AppointedNurse,
             @CompanionName, @CompanionRelation, @CompanionRelationOther, @CompanionContact,
             @Reason, @When, @CreatedBy);

        DECLARE @AdmissionID INT = CAST(SCOPE_IDENTITY() AS INT);
        COMMIT TRANSACTION;

        SELECT @AdmissionID AS AdmissionID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO