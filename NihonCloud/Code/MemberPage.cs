using System;
using System.Data;
using System.Web;

namespace NihonCloud
{
    // Every members-only page inherits this instead of System.Web.UI.Page.
    // Guests are sent to Log in; disabled or changed accounts are logged out at once.
    public class MemberPage : System.Web.UI.Page
    {
        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);

            if (!CurrentUser.IsLoggedIn)
            {
                Response.Redirect("~/Login?returnUrl=" + HttpUtility.UrlEncode(Request.RawUrl));
            }

            // Still active, and still the same role? (an admin may have disabled or changed the account)
            DataTable account = Db.Query("SELECT IsActive, Role FROM Users WHERE UserID = @id",
                                         Db.P("@id", CurrentUser.UserId));
            if (account.Rows.Count == 0
                || !(bool)account.Rows[0]["IsActive"]
                || (string)account.Rows[0]["Role"] != CurrentUser.Role)
            {
                CurrentUser.SignOut();
                Response.Redirect("~/Login?reason=inactive");
            }

            // Ties every form on the page to this login, so another site can't post a button
            // (Delete, Disable, ...) in the member's name: ASP.NET rejects the page's ViewState otherwise
            ViewStateUserKey = Session.SessionID;
        }
    }
}