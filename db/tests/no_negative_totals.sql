-- No order has a negative total.
SELECT Id, Total FROM dbo.Orders WHERE Total < 0;
