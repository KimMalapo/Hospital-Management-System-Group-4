CREATE PROCEDURE dbo.usp_tblAdmissions_GetByPatient
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT a.AdmissionID, a.AdmissionNo, a.PatientID, p.LastName + N', ' + p.FirstName AS PatientName,
           a.AssignmentID, ra.RoomNo, ra.BedNo, a.DepartmentCode, a.DiagnosisCode,
           COALESCE(NULLIF(a.Diagnosis, N''), dc.Description, a.DiagnosisCode) AS DiagnosisName,
           a.Symptoms, a.Diagnosis, a.DoctorUserID, a.AttendingPhysician, a.DoctorSpecialty,
           a.NurseUserID, a.AppointedNurse, a.CompanionName, a.CompanionRelation,
           a.CompanionRelationOther, a.CompanionContact, a.Reason, a.HasPaymentAgreement,
           a.Status, a.AdmitDate, a.DischargeDate, a.DischargeSummary, a.CreatedBy
    FROM dbo.tblAdmissions a
    JOIN dbo.tblPatients p ON p.PatientID = a.PatientID
    LEFT JOIN dbo.tblRoomAssignments ra ON ra.AssignmentID = a.AssignmentID
    LEFT JOIN dbo.tblDiagnosisCodes dc ON dc.Code = a.DiagnosisCode AND dc.IsDeleted = 0
    WHERE a.PatientID = @PatientID
    ORDER BY a.AdmitDate DESC;
END
GO