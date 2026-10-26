using System;
using System.Data;
using System.Data.SqlClient;

namespace NihonCloud.Member
{
    // Edit profile: name, username and email (same rules as Register), and a password change
    // that needs the current password. The two forms save separately.
    public partial class Profile : MemberPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            if (Request.QueryString["saved"] == "details") ShowMessage("Your details have been saved.");
            else if (Request.QueryString["saved"] == "password") ShowMessage("Your password has been changed.");

            DataRow user = Db.Query(@"
                SELECT u.FullName, u.Username, u.Email, u.Role, u.CreatedAt, l.LevelName
                FROM Users u JOIN Levels l ON l.LevelID = u.CurrentLevelID
                WHERE u.UserID = @id", Db.P("@id", CurrentUser.UserId)).Rows[0];

            txtFullName.Text = (string)user["FullName"];
            txtUsername.Text = (string)user["Username"];
            txtEmail.Text = (string)user["Email"];
            litLevel.Text = Server.HtmlEncode((string)user["LevelName"]);
            litJoined.Text = ((DateTime)user["CreatedAt"]).ToString("d MMM yyyy");
            litRole.Text = (string)user["Role"] == "Admin" ? "Administrator" : "Member";
        }

        private void ShowMessage(string text)
        {
            lblMessage.Text = text;
            lblMessage.Visible = true;
        }

        protected void btnSaveDetails_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string fullName = txtFullName.Text.Trim();
            string username = txtUsername.Text.Trim();
            string email = txtEmail.Text.Trim();
            int userId = CurrentUser.UserId;

            // Rules only the database can check: nobody else may already have them
            if (Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Users WHERE Username = @u AND UserID <> @id",
                    Db.P("@u", username), Db.P("@id", userId))) > 0)
                cvUsernameTaken.IsValid = false;
            if (Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Users WHERE Email = @e AND UserID <> @id",
                    Db.P("@e", email), Db.P("@id", userId))) > 0)
                cvEmailTaken.IsValid = false;
            if (!Page.IsValid) return;

            try
            {
                Db.Execute("UPDATE Users SET FullName = @name, Username = @u, Email = @e WHERE UserID = @id",
                    Db.P("@name", fullName), Db.P("@u", username), Db.P("@e", email), Db.P("@id", userId));
            }
            catch (SqlException ex) when (ex.Number == 2627 || ex.Number == 2601)
            {
                // Someone took the same name a moment ago: the database's UNIQUE rule caught it
                cvUsernameTaken.ErrorMessage = "That username or email was just taken. Please try another.";
                cvUsernameTaken.IsValid = false;
                return;
            }

            // The navbar and every page read the name from the session, so refresh it
            CurrentUser.SignIn(userId, username, fullName, CurrentUser.Role);
            Response.Redirect("~/Member/Profile?saved=details");
        }

        protected void btnChangePassword_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string storedHash = (string)Db.Scalar("SELECT PasswordHash FROM Users WHERE UserID = @id",
                Db.P("@id", CurrentUser.UserId));
            if (!PasswordHelper.Verify(txtCurrentPassword.Text, storedHash))
            {
                cvCurrentPassword.IsValid = false;
                return;
            }

            Db.Execute("UPDATE Users SET PasswordHash = @hash WHERE UserID = @id",
                Db.P("@hash", PasswordHelper.Hash(txtNewPassword.Text)), Db.P("@id", CurrentUser.UserId));
            Response.Redirect("~/Member/Profile?saved=password");
        }
    }
}
