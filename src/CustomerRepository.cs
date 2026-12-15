using System.Data;
using Dapper;

namespace Shop;

public class CustomerRepository(IDbConnection connection)
{
    public Task<IEnumerable<dynamic>> ByEmail(string email) =>
        connection.QueryAsync("dbo.Customers_ByEmail", new { Email = email }, commandType: CommandType.StoredProcedure);
}
