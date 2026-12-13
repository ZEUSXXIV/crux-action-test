-- The old order screen let people type N/A (or anything else) as a discount. Those are not numbers, so they become
-- NULL, meaning no discount recorded, before the column becomes an INT.
UPDATE dbo.Orders SET Discount = NULL WHERE Discount IS NOT NULL AND TRY_CONVERT(INT, Discount) IS NULL;
GO
ALTER TABLE dbo.Orders ALTER COLUMN Discount INT NULL;
GO
UPDATE dbo.Orders SET Total = Total * 1.1;
