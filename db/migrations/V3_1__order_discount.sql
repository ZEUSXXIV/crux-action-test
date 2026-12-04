-- Discounts as typed in by the old order screen: a number of percent, or N/A.
ALTER TABLE dbo.Orders ADD Discount NVARCHAR(10) NULL;
