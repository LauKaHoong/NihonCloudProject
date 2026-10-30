using System;
using System.Data;
using System.Web.UI;

namespace NihonCloud
{
    // Forgot password, in two steps on one page:
    //   1. The member types their username and the email they registered with. Both must match the same account.
    //   2. They choose a new password. The account being reset is kept in Session (never in the form),
    //      so step 2 can't be pointed at someone else's account.
    public partial class ForgotPassword : Page
    {
        private const string ResetKey = "ResetUserID";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (CurrentUser.IsLoggedIn)
            {
                Response.Redirect(CurrentUser.HomeUrl);   // already logged in
            }

            if (!IsPostBack)
            {
                Session.Remove(ResetKey);   // a fresh visit always starts at step 1
            }
        }

        protected void btnVerify_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            DataTable found = Db.Query(
                "SELECT UserID, Username, IsActive FROM Users WHERE Username = @u AND Email = @e",
                Db.P("@u", txtUsername.Text.Trim()),
                Db.P("@e", txtEmail.Text.Trim()));

            // Same message whichever one is wrong, so the form can't be used to discover usernames or emails
            if (found.Rows.Count == 0)
            {
                ShowError("That username and email don't match an account.");
                return;
            }

            DataRow user = found.Rows[0];
            if (!(bool)user["IsActive"])
            {
                ShowError("This account has been disabled. Please contact an administrator.");
                return;
            }

            Session[ResetKey] = (int)user["UserID"];
            litUsername.Text = (string)user["Username"];
            pnlVerify.Visible = false;
            pnlReset.Visible = true;
            txtPassword.Focus();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            // Session ran out (or step 1 was skipped): start again
            if (!(Session[ResetKey] is int userId))
            {
                Response.Redirect("~/ForgotPassword");
                return;
            }

            if (!Page.IsValid) return;

            Db.Execute("UPDATE Users SET PasswordHash = @hash WHERE UserID = @id",
                Db.P("@hash", PasswordHelper.Hash(txtPassword.Text)), Db.P("@id", userId));
            Session.Remove(ResetKey);

            // Off to the Login page, which fills in the username and says the password was changed
            Session["NewUsername"] = litUsername.Text;
            Session["PasswordReset"] = true;
            Response.Redirect("~/Login");
        }

        private void ShowError(string text)
        {
            lblError.Text = text;
            lblError.Visible = true;
        }
    }
}
