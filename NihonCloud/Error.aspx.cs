using System;

namespace NihonCloud
{
    // Shown instead of ASP.NET's error page (Web.config, customErrors): a missing page (?code=404)
    // or anything else that stopped a page. No details of the error are shown to the visitor.
    public partial class Error : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            bool notFound = Request.QueryString["code"] == "404";

            Title = notFound ? "Page not found" : "Something went wrong";
            litHeading.Text = Title;
            litText.Text = notFound
                ? "That page doesn't exist. Check the address, or go back to the home page."
                : "The page couldn't finish what you asked. Please go back and try again.";
            lnkHome.NavigateUrl = CurrentUser.IsLoggedIn ? CurrentUser.HomeUrl : "~/";

            Response.StatusCode = notFound ? 404 : 500;
            Response.TrySkipIisCustomErrors = true;   // keep this page instead of IIS's own error page
        }
    }
}
