-- Only customers on our own domain.
ALTER VIEW dbo.CustomerContacts AS
SELECT Id, Name, Email FROM dbo.Customers WHERE Email LIKE N'%@example.com';
