EXEC tSQLt.NewTestClass 'CustomerTests';
GO
CREATE PROCEDURE CustomerTests.[test contacts view lists every customer]
AS
BEGIN
    EXEC tSQLt.FakeTable 'dbo.Customers';
    INSERT INTO dbo.Customers (Id, Name, Email) VALUES (1, N'A', N'a@shop.test'), (2, N'B', N'b@mail.test');
    DECLARE @n INT = (SELECT COUNT(*) FROM dbo.CustomerContacts);
    EXEC tSQLt.AssertEquals 2, @n, 'every customer';
END;
GO
CREATE PROCEDURE CustomerTests.[test orders for a customer are only theirs]
AS
BEGIN
    EXEC tSQLt.FakeTable 'dbo.Customers';
    EXEC tSQLt.FakeTable 'dbo.Orders';
    INSERT INTO dbo.Customers (Id, Name, Email) VALUES (1, N'A', N'a@shop.test'), (2, N'B', N'b@mail.test');
    INSERT INTO dbo.Orders (Id, CustomerId, Total) VALUES (1, 1, 10), (2, 2, 20), (3, 1, 30);
    CREATE TABLE #Got (Id INT, Total DECIMAL(12, 2), PlacedAt DATETIME2, Email NVARCHAR(200));
    INSERT INTO #Got EXEC dbo.Orders_ForCustomer @CustomerId = 1;
    DECLARE @n INT = (SELECT COUNT(*) FROM #Got);
    EXEC tSQLt.AssertEquals 2, @n, 'orders of customer 1';
END;
