using NihonCloud;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.HtmlControls;
using System.Web.UI.WebControls;

namespace NihonCloud
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            bool loggedIn = CurrentUser.IsLoggedIn;
            phGuestLinks.Visible = !loggedIn;
            phUserLinks.Visible = loggedIn;
            phMemberLinks.Visible = loggedIn && !CurrentUser.IsAdmin;
            phAdminLinks.Visible = CurrentUser.IsAdmin;
            phAdminTag.Visible = CurrentUser.IsAdmin;
            if (loggedIn) litUsername.Text = Server.HtmlEncode(CurrentUser.Username);

            HighlightCurrentLink();
        }

        // Marks the menu link of the page being shown. Pages without their own link light up their parent's.
        private void HighlightCurrentLink()
        {
            string page = Request.AppRelativeCurrentExecutionFilePath;   // e.g. ~/Member/QuizResult.aspx
            if (page.EndsWith(".aspx", StringComparison.OrdinalIgnoreCase)) page = page.Substring(0, page.Length - 5);

            if (page.StartsWith("~/Admin/", StringComparison.OrdinalIgnoreCase)) page = "~/Admin/Dashboard";
            else if (page == "~/Member/QuizResult") page = "~/Member/Quiz";
            else if (page == "~/Member/Daily") page = "~/Member/Practice";
            else if (page == "~/Member/Writing") page = "~/Member/Library";
            else if (page == "~/Member/Decks" || page == "~/Member/DeckDetail") page = "~/Member/Flashcards";

            var links = phMemberLinks.Controls.OfType<HtmlAnchor>()
                        .Concat(phAdminLinks.Controls.OfType<HtmlAnchor>())
                        .Concat(phGuestLinks.Controls.OfType<HtmlAnchor>())
                        .Concat(phUserLinks.Controls.OfType<HtmlAnchor>());
            foreach (HtmlAnchor link in links)
            {
                string cls = link.Attributes["class"] ?? "";
                if (cls != "nav-link" && !cls.StartsWith("nav-link ")) continue;   // not the Register button
                if (!string.Equals(link.HRef, page, StringComparison.OrdinalIgnoreCase)) continue;

                link.Attributes["class"] = cls + " active";
                link.Attributes["aria-current"] = "page";
            }
        }

        protected void lnkLogout_Click(object sender, EventArgs e)
        {
            CurrentUser.SignOut();
            Response.Redirect("~/");
        }
    }
}