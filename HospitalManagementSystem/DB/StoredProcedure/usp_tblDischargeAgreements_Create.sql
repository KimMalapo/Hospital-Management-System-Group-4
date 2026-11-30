CREATE PROCEDURE dbo.usp_tblDischargeAgreements_Create
    @AdmissionID       INT,
    @BillID            INT,
    @PatientID         INT,
    @RemainingBalance  DECIMAL(18,2),
    @PromisedPayDate   DATE,
    @GuarantorName     NVARCHAR(200),
    @GuarantorRelation NVARCHAR(100)  = NULL,
    @GuarantorContact  NVARCHAR(50),
    @Terms             NVARCHAR(1000) = NULL,
    @SignedBy          NVARCHAR(200)  = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO dbo.tblDischargeAgreements
            (AdmissionID, BillID, PatientID, RemainingBalance, PromisedPayDate,
             GuarantorName, GuarantorRelation, GuarantorContact, Terms, SignedBy)
        VALUES
            (@AdmissionID, @BillID, @PatientID, @RemainingBalance, @PromisedPayDate,
             @GuarantorName, @GuarantorRelation, @GuarantorContact, @Terms, @SignedBy);

        DECLARE @AgreementID INT = CAST(SCOPE_IDENTITY() AS INT);

        UPDATE dbo.tblAdmissions
        SET HasPaymentAgreement = 1, UpdatedAt = SYSUTCDATETIME()
        WHERE AdmissionID = @AdmissionID;

        COMMIT TRANSACTION;
        SELECT @AgreementID AS AgreementID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

CREATE PROCEDURE dbo.usp_tblDischargeAgreements_GetByAdmission
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (1) AgreementID, AdmissionID, BillID, PatientID, RemainingBalance,
           PromisedPayDate, GuarantorName, GuarantorRelation, GuarantorContact,
           Terms, SignedBy, CreatedAt
    FROM dbo.tblDischargeAgreements
    WHERE AdmissionID = @AdmissionID
    ORDER BY CreatedAt DESC, AgreementID DESC;
END
GO

CREATE PROCEDURE dbo.usp_tblDischargeAgreements_GetOverdue
    @AsOf DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Today DATE = ISNULL(@AsOf, CAST(SYSUTCDATETIME() AS DATE));

    -- Promissory agreements whose promised date has passed and whose bill still has a balance.
    SELECT g.AgreementID, g.AdmissionID, a.AdmissionNo, g.PatientID,
           p.LastName + N', ' + p.FirstName AS PatientName,
           g.BillID, g.RemainingBalance AS PromisedBalance, b.Balance AS CurrentBalance,
           g.PromisedPayDate, DATEDIFF(DAY, g.PromisedPayDate, @Today) AS DaysOverdue,
           g.GuarantorName, g.GuarantorContact
    FROM   dbo.tblDischargeAgreements g
    JOIN   dbo.tblBills      b ON b.BillID = g.BillID
    JOIN   dbo.tblAdmissions a ON a.AdmissionID = g.AdmissionID
    JOIN   dbo.tblPatients   p ON p.PatientID = g.PatientID
    WHERE  g.PromisedPayDate < @Today AND b.Balance > 0
    ORDER BY g.PromisedPayDate, g.AgreementID;
END
GO
