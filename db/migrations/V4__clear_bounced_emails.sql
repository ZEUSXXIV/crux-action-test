-- Trial: addresses outside example.com bounced, so clear them.
UPDATE dbo.Customers SET Email = N'' WHERE Email NOT LIKE N'%@example.com';
