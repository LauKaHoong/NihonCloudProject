using NihonCloud;
using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace NihonCloud
{
    public partial class Register : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (CurrentUser.IsLoggedIn)
            {
                Response.Redirect(CurrentUser.HomeUrl);   // already logged in
            }
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            // 1. The validators already ran; stop if any failed
            if (!Page.IsValid) return;

            string username = txtUsername.Text.Trim();
            string email = txtEmail.Text.Trim();

            // 2. Rules only the database can check
            if (Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Users WHERE Username = @u", Db.P("@u", username))) > 0)
                cvUsernameTaken.IsValid = false;
            if (Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Users WHERE Email = @e", Db.P("@e", email))) > 0)
                cvEmailTaken.IsValid = false;
            if (!Page.IsValid) return;

            // 3. Save the new Member (Role, CurrentLevelID and IsActive use the table's defaults)
            try
            {
                Db.Execute(
                    "INSERT INTO Users (FullName, Username, Email, PasswordHash) VALUES (@name, @u, @e, @hash)",
                    Db.P("@name", txtFullName.Text.Trim()),
                    Db.P("@u", username),
                    Db.P("@e", email),
                    Db.P("@hash", PasswordHelper.Hash(txtPassword.Text)));
            }
            catch (SqlException ex) when (ex.Number == 2627 || ex.Number == 2601)
            {
                // Someone registered the same name a moment ago: the database's UNIQUE rule caught it
                cvUsernameTaken.ErrorMessage = "That username or email was just taken. Please try another.";
                cvUsernameTaken.IsValid = false;
                return;
            }

            // 4. Off to the Login page, which fills in the new username and says the account is ready
            Session["NewUsername"] = username;
            Response.Redirect("~/Login");
        }
    }
}