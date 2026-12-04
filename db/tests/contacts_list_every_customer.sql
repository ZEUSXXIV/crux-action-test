-- Every customer shows in CustomerContacts.
SELECT c.Id, c.Email FROM dbo.Customers c
WHERE NOT EXISTS (SELECT 1 FROM dbo.CustomerContacts v WHERE v.Id = c.Id);
