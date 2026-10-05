using System;

namespace NihonCloud
{
    // G1 homepage: the overview. The character preview now lives on /Preview.
    public partial class _Default : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            bool loggedIn = CurrentUser.IsLoggedIn;
            pnlGuestButtons.Visible = !loggedIn;
            pnlMemberButton.Visible = loggedIn;
        }
    }
}