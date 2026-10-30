using NihonCloud;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace NihonCloud
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (CurrentUser.IsLoggedIn)
            {
                Response.Redirect(CurrentUser.HomeUrl);   // already logged in
            }

            if (!IsPostBack)
            {
                // Just registered or reset the password: Register.aspx / ForgotPassword.aspx left the username here,
                // so the box is already filled in
                string newUsername = Session["NewUsername"] as string;
                if (newUsername != null)
                {
                    bool wasReset = Session["PasswordReset"] != null;
                    Session.Remove("NewUsername");
                    Session.Remove("PasswordReset");
                    txtUsername.Text = newUsername;
                    txtPassword.Focus();
                    ShowNotice(wasReset ? "Your password has been changed. Log in with your new password."
                                        : "Your account is ready. Log in to start.", "alert alert-success d-block");
                }
                else if (Request.QueryString["reason"] == "inactive")
                    ShowNotice("Your account is no longer active. Please contact an administrator.", "alert alert-warning d-block");
                else if (Request.QueryString["returnUrl"] != null)
                    ShowNotice("Please log in to continue.", "alert alert-info d-block");
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            DataTable found = Db.Query(
                "SELECT UserID, FullName, Username, Role, PasswordHash, IsActive FROM Users WHERE Username = @u",
                Db.P("@u", txtUsername.Text.Trim()));

            // Same message whether the username or the password is wrong,
            // so the form can't be used to discover which usernames exist
            if (found.Rows.Count == 0 ||
                !PasswordHelper.Verify(txtPassword.Text, (string)found.Rows[0]["PasswordHash"]))
            {
                ShowError("Username or password is incorrect.");
                return;
            }

            DataRow user = found.Rows[0];
            if (!(bool)user["IsActive"])
            {
                ShowError("This account has been disabled. Please contact an administrator.");
                return;
            }

            int userId = (int)user["UserID"];
            Db.Execute("UPDATE Users SET LastLoginAt = SYSDATETIME() WHERE UserID = @id", Db.P("@id", userId));
            CurrentUser.SignIn(userId, (string)user["Username"], (string)user["FullName"], (string)user["Role"]);

            // Back to the page that sent us here, but only if it's on this site.
            // "//x" and "/\x" both mean another site to a browser, so no second slash and no backslash.
            string returnUrl = Request.QueryString["returnUrl"];
            bool isLocal = !string.IsNullOrEmpty(returnUrl) && returnUrl.StartsWith("/") && !returnUrl.StartsWith("//")
                           && returnUrl.IndexOf('\\') < 0;
            Response.Redirect(isLocal ? returnUrl : CurrentUser.HomeUrl);
        }

        private void ShowNotice(string text, string cssClass)
        {
            lblNotice.Text = text;
            lblNotice.CssClass = cssClass;
            lblNotice.Visible = true;
        }

        private void ShowError(string text)
        {
            lblError.Text = text;
            lblError.Visible = true;
        }
    }
}