using System;

namespace NihonCloud
{
    // Every admin page inherits this. Everything MemberPage checks, plus: must be an Admin.
    public class AdminPage : MemberPage
    {
        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);   // logged in and active?

            if (!CurrentUser.IsAdmin)
            {
                Response.Redirect("~/Member/Dashboard");
            }
        }
    }
}