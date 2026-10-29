using System;
using System.Collections.Generic;
using System.Data;
using System.Web;
using System.Web.UI.WebControls;

namespace NihonCloud.Admin
{
    // Admin: manage users. Search, disable/enable, remove (sp_DeleteUser).
    // An admin can't disable or remove their own account.
    public partial class Users : AdminPage
    {
        protected bool IsMe(object userId)
        {
            return Convert.ToInt32(userId) == CurrentUser.UserId;
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            // The form posts back to this address. Set here because ASP.NET's own version re-reads
            // the raw search and would stop the page on a <.
            Form.Action = Request.Unvalidated.RawUrl;

            if (IsPostBack) return;

            txtSearch.Text = Search;
            if (Status != "") ddlStatus.SelectedValue = Status;

            LoadUsers();
        }

        // The filters come from the address, so they stay the same after Disable / Remove
        private string Search
        {
            get
            {
                // Read without ASP.NET's request check: a search may contain < (it is only ever shown encoded)
                string search = (Request.Unvalidated.QueryString["q"] ?? "").Trim();
                return search.Length > 50 ? search.Substring(0, 50) : search;
            }
        }

        private string Status
        {
            get
            {
                string status = Request.QueryString["status"];
                return status == "1" || status == "0" ? status : "";
            }
        }

        private void LoadUsers()
        {
            string like = "%" + Search.Replace("[", "[[]").Replace("%", "[%]").Replace("_", "[_]") + "%";

            // null = no status filter
            object active = null;
            if (Status != "") active = Status == "1";

            DataTable users = Db.Query(@"
                SELECT u.UserID, u.FullName, u.Username, u.Email, u.Role, u.IsActive, u.LastLoginAt, l.LevelName
                FROM Users u JOIN Levels l ON l.LevelID = u.CurrentLevelID
                WHERE (u.FullName LIKE @like OR u.Username LIKE @like OR u.Email LIKE @like)
                  AND (@active IS NULL OR u.IsActive = @active)
                ORDER BY u.Role, u.FullName",
                Db.P("@like", like), Db.P("@active", active));

            litCount.Text = users.Rows.Count == 0 ? "No users found."
                          : users.Rows.Count == 1 ? "1 user" : users.Rows.Count + " users";

            pnlTable.Visible = users.Rows.Count > 0;
            gvUsers.DataSource = users;
            gvUsers.DataBind();
        }

        // Search: go to the same page with the filters in the address (so F5 doesn't resubmit a form)
        protected void btnSearch_Click(object sender, EventArgs e)
        {
            var parts = new List<string>();
            string search = txtSearch.Text.Trim();
            if (search.Length > 0) parts.Add("q=" + HttpUtility.UrlEncode(search));
            if (ddlStatus.SelectedValue != "") parts.Add("status=" + ddlStatus.SelectedValue);
            Response.Redirect(ResolveUrl("~/Admin/Users") + (parts.Count > 0 ? "?" + string.Join("&", parts) : ""));
        }

        protected void gvUsers_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvUsers.PageIndex = e.NewPageIndex;
            LoadUsers();
        }

        protected void gvUsers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "ToggleActive" && e.CommandName != "RemoveUser") return;   // paging also comes through here

            int userId = Convert.ToInt32(e.CommandArgument);
            if (IsMe(userId)) return;   // the buttons are hidden, but check on the server too

            if (e.CommandName == "ToggleActive")
            {
                // A disabled member is logged out on their next page (MemberPage checks IsActive)
                Db.Execute("UPDATE Users SET IsActive = CASE WHEN IsActive = 1 THEN 0 ELSE 1 END WHERE UserID = @id",
                    Db.P("@id", userId));
                lblMessage.Text = "User updated.";
            }
            else
            {
                // Deletes their forum replies first, then the user; the rest cascades
                Db.Execute("EXEC sp_DeleteUser @UserID", Db.P("@UserID", userId));
                lblMessage.Text = "User removed.";
            }
            lblMessage.Visible = true;

            LoadUsers();
        }
    }
}
