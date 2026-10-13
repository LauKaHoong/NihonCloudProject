using System;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.Text;
using System.Text.RegularExpressions;
using System.Web.Hosting;

namespace NihonCloud
{
    // Makes the project run with no manual setup: the first time the site starts on a machine, it creates the
    // NihonCloud database (on the server named in Web.config) and fills it from App_Data/NihonCloud_Setup.sql.
    // If the database and its tables already exist (the developers' own machines), it does nothing.
    public static class DatabaseSetup
    {
        private const string ScriptPath = "~/App_Data/NihonCloud_Setup.sql";
        private const string Collation = "Latin1_General_100_CI_AS_KS_WS";   // case-insensitive; kana- and width-sensitive

        public static void EnsureCreated()
        {
            ConnectionStringSettings setting = ConfigurationManager.ConnectionStrings["NihonCloud"];
            if (setting == null) throw new InvalidOperationException("Web.config has no connection string named NihonCloud.");

            var target = new SqlConnectionStringBuilder(setting.ConnectionString);
            string database = target.InitialCatalog;
            if (string.IsNullOrWhiteSpace(database)) throw new InvalidOperationException("The NihonCloud connection string has no Initial Catalog.");

            try
            {
                // 1. Does the database exist? Ask the server itself (the "master" database), not NihonCloud.
                var master = new SqlConnectionStringBuilder(setting.ConnectionString) { InitialCatalog = "master" };
                string quoted = "[" + database.Replace("]", "]]") + "]";
                using (var connection = new SqlConnection(master.ConnectionString))
                {
                    connection.Open();

                    bool exists;
                    using (var find = new SqlCommand("SELECT DB_ID(@name)", connection))
                    {
                        find.Parameters.AddWithValue("@name", database);
                        exists = find.ExecuteScalar() != DBNull.Value;
                    }

                    // An empty database (no tables) is left over from an earlier attempt that failed, so it is
                    // safe to throw away and build again. A database that has tables is never touched.
                    if (exists)
                    {
                        long tables;
                        using (var count = new SqlCommand("SELECT COUNT(*) FROM " + quoted + ".sys.tables", connection))
                            tables = Convert.ToInt64(count.ExecuteScalar());

                        if (tables == 0)
                        {
                            using (var drop = new SqlCommand(
                                "ALTER DATABASE " + quoted + " SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE " + quoted + ";", connection))
                            {
                                drop.CommandTimeout = 120;
                                drop.ExecuteNonQuery();
                            }
                            SqlConnection.ClearAllPools();
                            exists = false;
                        }
                    }

                    if (!exists)
                    {
                        // The collation is set on purpose: it must tell hiragana from katakana (あ is not ア), because
                        // Characters.Symbol is unique. A server default that ignores kana would make the script fail.
                        using (var create = new SqlCommand("CREATE DATABASE " + quoted + " COLLATE " + Collation, connection))
                        {
                            create.CommandTimeout = 120;
                            create.ExecuteNonQuery();
                        }
                    }
                }

                // 2. Does it have its tables yet? (An earlier attempt that failed leaves an empty database; this fills it.)
                using (var connection = new SqlConnection(target.ConnectionString))
                {
                    connection.Open();
                    using (var check = new SqlCommand("SELECT OBJECT_ID(N'dbo.Levels', N'U')", connection))
                    {
                        if (check.ExecuteScalar() != DBNull.Value) return;
                    }
                    RunScript(connection);
                }
            }
            catch (Exception ex)
            {
                throw new InvalidOperationException(
                    "NihonCloud could not set up its database on " + target.DataSource + ". " + ex.Message +
                    " (Is SQL Server LocalDB installed? It comes with Visual Studio.)", ex);
            }
        }

        // Runs the script batch by batch (a line with only GO ends a batch), all inside one transaction:
        // if anything fails, nothing is kept and the next start tries again from a clean database.
        private static void RunScript(SqlConnection connection)
        {
            string path = HostingEnvironment.MapPath(ScriptPath);
            if (path == null || !File.Exists(path))
                throw new FileNotFoundException("The setup script was not found: " + ScriptPath);

            string script = File.ReadAllText(path, Encoding.UTF8);
            string[] batches = Regex.Split(script, @"^\s*GO\s*$", RegexOptions.Multiline | RegexOptions.IgnoreCase);

            using (SqlTransaction transaction = connection.BeginTransaction())
            {
                foreach (string batch in batches)
                {
                    if (string.IsNullOrWhiteSpace(batch)) continue;
                    using (var command = new SqlCommand(batch, connection, transaction))
                    {
                        command.CommandTimeout = 300;
                        command.ExecuteNonQuery();
                    }
                }
                transaction.Commit();
            }
        }
    }
}

