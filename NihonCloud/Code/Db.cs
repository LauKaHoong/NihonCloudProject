using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace NihonCloud
{
    // One place that talks to SQL Server. Every page uses these four methods.
    public static class Db
    {
        private static string ConnectionString =>
            ConfigurationManager.ConnectionStrings["NihonCloud"].ConnectionString;

        // Rows back, e.g. for a GridView:
        //   DataTable levels = Db.Query("SELECT * FROM Levels WHERE LevelID = @id", Db.P("@id", 1));
        public static DataTable Query(string sql, params SqlParameter[] parameters)
        {
            using (var connection = new SqlConnection(ConnectionString))
            using (var command = new SqlCommand(sql, connection))
            {
                command.CommandTimeout = 120;  // 2 minutes timeout
                command.Parameters.AddRange(parameters);
                var table = new DataTable();
                new SqlDataAdapter(command).Fill(table);   // opens and closes the connection itself
                return table;
            }
        }

        // One value back, e.g. a count or a new ID:
        //   int total = Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Characters"));
        public static object Scalar(string sql, params SqlParameter[] parameters)
        {
            using (var connection = new SqlConnection(ConnectionString))
            using (var command = new SqlCommand(sql, connection))
            {
                command.CommandTimeout = 120;  // 2 minutes timeout
                command.Parameters.AddRange(parameters);
                connection.Open();
                return command.ExecuteScalar();
            }
        }

        // INSERT / UPDATE / DELETE; returns how many rows changed
        public static int Execute(string sql, params SqlParameter[] parameters)
        {
            using (var connection = new SqlConnection(ConnectionString))
            using (var command = new SqlCommand(sql, connection))
            {
                command.CommandTimeout = 120;  // 2 minutes timeout
                command.Parameters.AddRange(parameters);
                connection.Open();
                return command.ExecuteNonQuery();
            }
        }

        // A parameter: Db.P("@username", txtUsername.Text). null becomes SQL NULL.
        public static SqlParameter P(string name, object value)
        {
            return new SqlParameter(name, value ?? DBNull.Value);
        }
    }
}