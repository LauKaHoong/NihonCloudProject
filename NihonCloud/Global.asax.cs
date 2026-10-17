using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.Optimization;
using System.Web.Routing;
using System.Web.Security;
using System.Web.SessionState;

namespace NihonCloud
{
    public class Global : HttpApplication
    {
        private static bool _adminInitialized = false;

        void Application_Start(object sender, EventArgs e)
        {
            // Code that runs on application startup
            DatabaseSetup.EnsureCreated();   // first run on a new machine: creates and fills the database
            RouteConfig.RegisterRoutes(RouteTable.Routes);
            BundleConfig.RegisterBundles(BundleTable.Bundles);

            // Auto-initialize admin user and first level on startup (once only)
            InitializeAdminUser();
        }

        private void InitializeAdminUser()
        {
            if (_adminInitialized) return;

            try
            {
                // Ensure first level exists
                DataTable levels = Db.Query("SELECT COUNT(*) as cnt FROM Levels");
                if (levels.Rows[0]["cnt"] == null || (int)levels.Rows[0]["cnt"] == 0)
                {
                    Db.Execute(@"INSERT INTO Levels (LevelID, LevelName, Description, SortOrder, PassMark, QuestionCount)
                               VALUES (1, N'Hiragana', N'Learn Hiragana script', 1, 80, 10)");
                }

                // Ensure admin user exists
                DataTable admins = Db.Query("SELECT UserID FROM Users WHERE Username = 'admin'");
                if (admins.Rows.Count == 0)
                {
                    string adminPassword = "admin123";
                    string passwordHash = PasswordHelper.Hash(adminPassword);

                    Db.Execute(@"INSERT INTO Users (FullName, Username, Email, PasswordHash, Role, CurrentLevelID, IsActive)
                               VALUES (@name, @user, @email, @hash, 'Admin', 1, 1)",
                        Db.P("@name", "Administrator"),
                        Db.P("@user", "admin"),
                        Db.P("@email", "admin@example.com"),
                        Db.P("@hash", passwordHash));
                }

                _adminInitialized = true;
            }
            catch
            {
                // If initialization fails (e.g., database not ready), application will still start
                // Users can set up manually or database will be initialized on first database call
            }
        }
    }
}