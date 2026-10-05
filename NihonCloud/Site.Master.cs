using NihonCloud;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace NihonCloud
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            bool loggedIn = CurrentUser.IsLoggedIn;
            phGuestLinks.Visible = !loggedIn;
            phGuestNav.Visible = !loggedIn;
            phUserLinks.Visible = loggedIn;
            phMemberLinks.Visible = loggedIn;
            phAdminLinks.Visible = CurrentUser.IsAdmin;
            if (loggedIn) litUsername.Text = Server.HtmlEncode(CurrentUser.Username);
        }

        protected void lnkLogout_Click(object sender, EventArgs e)
        {
            CurrentUser.SignOut();
            Response.Redirect("~/");
        }
    }
}