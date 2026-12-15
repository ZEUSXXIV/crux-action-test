CREATE VIEW dbo.UpcomingAppointments
AS
SELECT a.Id, a.StartsAt, a.Status, p.FullName, p.Phone
FROM dbo.Appointments a
JOIN dbo.Patients p ON p.Id = a.PatientId
WHERE a.StartsAt >= SYSUTCDATETIME();
GO
CREATE PROCEDURE dbo.CancelAppointment @Id INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Appointments SET Status = N'Cancelled' WHERE Id = @Id;
END
GO
