CREATE PROCEDURE dbo.usp_tblAdmissions_Search
    @SearchTerm NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @t NVARCHAR(202) = N'%' + ISNULL(LTRIM(RTRIM(@SearchTerm)), N'') + N'%';
    SELECT a.AdmissionID, a.AdmissionNo, a.PatientID, p.LastName + N', ' + p.FirstName AS PatientName,
           a.AssignmentID, ra.RoomNo, ra.BedNo, a.DepartmentCode, a.DiagnosisCode,
           COALESCE(NULLIF(a.Diagnosis, N''), dc.Description, a.DiagnosisCode) AS DiagnosisName,
           a.Symptoms, a.Diagnosis, a.DoctorUserID, a.AttendingPhysician, a.DoctorSpecialty,
           a.NurseUserID, a.AppointedNurse, a.CompanionName, a.CompanionRelation,
           a.CompanionRelationOther, a.CompanionContact, a.Reason, a.HasPaymentAgreement,
           a.Status, a.AdmitDate, a.DischargeDate, a.DischargeSummary, a.CreatedBy, stay.DaysStayed,
           CONVERT(DECIMAL(12,2), CASE WHEN a.Status = N'Admitted' OR bill.TotalAmount IS NULL
               THEN ISNULL(r.Rate, 0) * stay.DaysStayed + ISNULL(charges.ServiceTotal, 0)
               ELSE bill.TotalAmount END) AS RunningTotal
    FROM dbo.tblAdmissions a
    JOIN dbo.tblPatients p ON p.PatientID = a.PatientID
    LEFT JOIN dbo.tblRoomAssignments ra ON ra.AssignmentID = a.AssignmentID
    LEFT JOIN dbo.tblRooms r ON r.RoomNo = ra.RoomNo
    LEFT JOIN dbo.tblDiagnosisCodes dc ON dc.Code = a.DiagnosisCode AND dc.IsDeleted = 0
    OUTER APPLY
    (
        SELECT SUM(c.LineTotal) AS ServiceTotal
        FROM dbo.tblAdmissionCharges c
        WHERE c.AdmissionID = a.AdmissionID AND c.IsVoided = 0
    ) charges
    CROSS APPLY (SELECT COALESCE(a.DischargeDate, SYSUTCDATETIME()) AS EndDate) stayEnd
    CROSS APPLY
    (
        SELECT CASE WHEN stayEnd.EndDate <= a.AdmitDate THEN 1
               ELSE (DATEDIFF(HOUR, a.AdmitDate, stayEnd.EndDate) + 23) / 24 END AS DaysStayed
    ) stay
    OUTER APPLY
    (
        SELECT TOP (1) b.TotalAmount
        FROM dbo.tblBills b
        WHERE b.AdmissionID = a.AdmissionID AND b.Status <> N'Voided'
        ORDER BY b.GeneratedAt DESC, b.BillID DESC
    ) bill
    WHERE p.FirstName LIKE @t OR p.LastName LIKE @t
       OR p.FirstName + N' ' + p.LastName LIKE @t
       OR a.AdmissionNo LIKE @t OR ra.RoomNo LIKE @t
    ORDER BY a.AdmitDate DESC;
END
GO