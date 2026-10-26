using System;
using System.Data;
using System.Web.UI.WebControls;

namespace NihonCloud.Admin
{
    // Admin: moderate the forum. Lists every post; ?post= shows one post with its replies.
    // Deleting a post also deletes its replies (cascade).
    public partial class Forum : AdminPage
    {
        private int postId;   // 0 = show the list

        // The back link goes to the list from a post, and to the dashboard from the list
        protected bool ShowingPost => pnlPost.Visible;

        protected void Page_Load(object sender, EventArgs e)
        {
            int.TryParse(Request.QueryString["post"], out postId);
            if (IsPostBack) return;

            if (Request.QueryString["deleted"] == "1")
            {
                lblMessage.Text = "Post deleted.";
                lblMessage.Visible = true;
            }

            if (postId != 0) ShowPost();
            else LoadPosts();
        }

        private void LoadPosts()
        {
            DataTable posts = Db.Query(@"
                SELECT p.PostID, p.Title, p.CreatedAt, u.Username,
                       (SELECT COUNT(*) FROM ForumReplies r WHERE r.PostID = p.PostID) AS Replies
                FROM ForumPosts p JOIN Users u ON u.UserID = p.UserID
                ORDER BY p.CreatedAt DESC");

            litCount.Text = posts.Rows.Count == 0 ? "No posts yet."
                          : posts.Rows.Count == 1 ? "1 post" : posts.Rows.Count + " posts";

            pnlTable.Visible = posts.Rows.Count > 0;
            gvPosts.DataSource = posts;
            gvPosts.DataBind();
        }

        private void ShowPost()
        {
            DataTable found = Db.Query(@"
                SELECT p.Title, p.Content, p.CreatedAt, u.Username
                FROM ForumPosts p JOIN Users u ON u.UserID = p.UserID
                WHERE p.PostID = @id", Db.P("@id", postId));
            if (found.Rows.Count == 0)
            {
                Response.Redirect("~/Admin/Forum");
                return;
            }

            DataRow post = found.Rows[0];
            litTitle.Text = Server.HtmlEncode((string)post["Title"]);
            litByline.Text = Server.HtmlEncode("By " + post["Username"] + " on " + ((DateTime)post["CreatedAt"]).ToString("d MMM yyyy, HH:mm"));
            litContent.Text = Server.HtmlEncode((string)post["Content"]);

            gvReplies.DataSource = Db.Query(@"
                SELECT r.ReplyID, r.Content, r.CreatedAt, u.Username
                FROM ForumReplies r JOIN Users u ON u.UserID = r.UserID
                WHERE r.PostID = @id
                ORDER BY r.CreatedAt", Db.P("@id", postId));
            gvReplies.DataBind();

            pnlPost.Visible = true;
            pnlPosts.Visible = false;
        }

        protected void gvPosts_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvPosts.PageIndex = e.NewPageIndex;
            LoadPosts();
        }

        protected void gvPosts_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "DeletePost") return;   // paging also comes through here

            Db.Execute("DELETE FROM ForumPosts WHERE PostID = @id", Db.P("@id", Convert.ToInt32(e.CommandArgument)));

            lblMessage.Text = "Post deleted.";
            lblMessage.Visible = true;
            LoadPosts();
        }

        protected void btnDeletePost_Click(object sender, EventArgs e)
        {
            Db.Execute("DELETE FROM ForumPosts WHERE PostID = @id", Db.P("@id", postId));
            Response.Redirect("~/Admin/Forum?deleted=1");
        }

        protected void gvReplies_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "DeleteReply") return;

            // Only a reply that belongs to the post on screen
            Db.Execute("DELETE FROM ForumReplies WHERE ReplyID = @id AND PostID = @postId",
                Db.P("@id", Convert.ToInt32(e.CommandArgument)), Db.P("@postId", postId));

            lblMessage.Text = "Reply deleted.";
            lblMessage.Visible = true;
            ShowPost();
        }
    }
}
