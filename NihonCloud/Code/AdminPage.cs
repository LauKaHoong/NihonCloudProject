using System;
using System.Web.UI;
using System.Web.UI.WebControls;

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

        // The theme styles <thead>, but GridView puts its header row in <tbody>. Move it for every grid on the page.
        protected override void OnPreRenderComplete(EventArgs e)
        {
            base.OnPreRenderComplete(e);
            MoveGridHeaders(this);
        }

        private static void MoveGridHeaders(Control parent)
        {
            foreach (Control child in parent.Controls)
            {
                var grid = child as GridView;
                if (grid != null && grid.HeaderRow != null) grid.HeaderRow.TableSection = TableRowSection.TableHeader;
                MoveGridHeaders(child);
            }
        }
    }
}