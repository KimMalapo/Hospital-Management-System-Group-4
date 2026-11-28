CREATE PROCEDURE dbo.usp_tblRoomTransfers_GetByAdmission
    @AdmissionID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TransferID, AdmissionID, PatientID, FromRoomNo, FromBedNo, ToRoomNo, ToBedNo,
           Reason, TransferredBy, TransferDate
    FROM dbo.tblRoomTransfers
    WHERE AdmissionID = @AdmissionID
    ORDER BY TransferDate DESC, TransferID DESC;
END
GO

CREATE PROCEDURE dbo.usp_tblRoomTransfers_GetByPatient
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.TransferID, t.AdmissionID, a.AdmissionNo, t.PatientID,
           t.FromRoomNo, t.FromBedNo, t.ToRoomNo, t.ToBedNo,
           t.Reason, t.TransferredBy, t.TransferDate
    FROM dbo.tblRoomTransfers t
    JOIN dbo.tblAdmissions a ON a.AdmissionID = t.AdmissionID
    WHERE t.PatientID = @PatientID
    ORDER BY t.TransferDate DESC, t.TransferID DESC;
END
GO