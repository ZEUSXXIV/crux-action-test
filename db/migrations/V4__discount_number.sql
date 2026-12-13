ALTER TABLE dbo.Orders ALTER COLUMN Discount INT NULL;
GO
UPDATE dbo.Orders SET Total = Total * 1.1;
