CREATE TABLE dbo.Appointments
(
    Id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Appointments PRIMARY KEY,
    PatientId INT NOT NULL CONSTRAINT FK_Appointments_Patients REFERENCES dbo.Patients(Id),
    StartsAt DATETIME2 NOT NULL,
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Appointments_Status DEFAULT N'Booked',
    Notes NVARCHAR(MAX) NULL
);
GO
CREATE INDEX IX_Appointments_PatientId ON dbo.Appointments(PatientId);
GO
