using System;
using System.Data;
using System.Text;
using System.Web.UI.WebControls;

namespace NihonCloud.Member
{
    // Member forum. One page, three views chosen by the address:
    //   ~/Member/Forum                  every post, latest activity first (?character= shows only posts about one character)
    //   ~/Member/Forum?post=<id>        one post with its replies, and a reply box
    //   ~/Member/Forum?new=1 / ?edit=   write a new post, or edit your own
    // Members can edit and delete only their own posts and replies; admins moderate everything on Admin/Forum.
    public partial class Forum : MemberPage
    {
        private const int PageSize = 15;

        private int postId;            // ?post=
        private int editId;            // ?edit=
        private int characterFilter;   // ?character=
        private int postAuthorId;      // who wrote the post on screen, so their replies can be marked "Author"

        protected void Page_Load(object sender, EventArgs e)
        {
            int.TryParse(Request.QueryString["post"], out postId);
            int.TryParse(Request.QueryString["edit"], out editId);
            int.TryParse(Request.QueryString["character"], out characterFilter);
            if (IsPostBack)
            {
                // The title isn't kept between postbacks; the editor heading is
                if (pnlEditor.Visible) Page.Title = litEditorHeading.Text;
                return;
            }

            ShowNotice();
            if (editId != 0 || Request.QueryString["new"] == "1") ShowEditor();
            else if (postId != 0) ShowPost();
            else ShowList();
        }

        private void ShowNotice()
        {
            string notice = null;
            if (Request.QueryString["posted"] == "1") notice = "Your post is up.";
            else if (Request.QueryString["saved"] == "1") notice = "Post updated.";
            else if (Request.QueryString["replied"] == "1") notice = "Reply posted.";
            else if (Request.QueryString["deleted"] == "1") notice = "Post deleted.";
            else if (Request.QueryString["replyDeleted"] == "1") notice = "Reply deleted.";
            if (notice == null) return;
            lblMessage.Text = notice;
            lblMessage.Visible = true;
        }

        // ---------- the list ----------
        private void ShowList()
        {
            lnkModerate.Visible = CurrentUser.IsAdmin;
            lnkNewPost.NavigateUrl = "~/Member/Forum?new=1" + (characterFilter != 0 ? "&character=" + characterFilter : "");

            if (characterFilter != 0)
            {
                object symbol = Db.Scalar("SELECT Symbol FROM Characters WHERE CharacterID = @id", Db.P("@id", characterFilter));
                if (symbol == null) characterFilter = 0;   // unknown character: show everything
                else
                {
                    litFilterSymbol.Text = Server.HtmlEncode((string)symbol);
                    phFilter.Visible = true;
                }
            }

            int total = Convert.ToInt32(Db.Scalar(
                "SELECT COUNT(*) FROM ForumPosts WHERE @c = 0 OR CharacterID = @c", Db.P("@c", characterFilter)));
            int pages = Math.Max(1, (total + PageSize - 1) / PageSize);
            int page;
            if (!int.TryParse(Request.QueryString["page"], out page) || page < 1) page = 1;
            if (page > pages) page = pages;

            // A post's last activity is its newest reply, or the post itself
            rptPosts.DataSource = Db.Query(@"
                SELECT p.PostID, p.Title, p.CreatedAt, u.Username, c.CharacterID, c.Symbol,
                       CASE WHEN LEN(p.Content) > 200 THEN LEFT(p.Content, 200) + N'…' ELSE p.Content END AS Preview,
                       (SELECT COUNT(*) FROM ForumReplies r WHERE r.PostID = p.PostID) AS Replies,
                       (SELECT MAX(r.CreatedAt) FROM ForumReplies r WHERE r.PostID = p.PostID) AS LastReplyAt,
                       ISNULL((SELECT MAX(r.CreatedAt) FROM ForumReplies r WHERE r.PostID = p.PostID), p.CreatedAt) AS LastActivity
                FROM ForumPosts p
                JOIN Users u ON u.UserID = p.UserID
                LEFT JOIN Characters c ON c.CharacterID = p.CharacterID
                WHERE @c = 0 OR p.CharacterID = @c
                ORDER BY LastActivity DESC, p.PostID DESC
                OFFSET @skip ROWS FETCH NEXT @take ROWS ONLY",
                Db.P("@c", characterFilter), Db.P("@skip", (page - 1) * PageSize), Db.P("@take", PageSize));
            rptPosts.DataBind();

            if (total == 0)
            {
                litEmpty.Text = characterFilter != 0 ? "No posts about this character yet" : "No posts yet";
                lnkEmptyNew.NavigateUrl = lnkNewPost.NavigateUrl;
                phEmpty.Visible = true;
            }
            else litCount.Text = total == 1 ? "1 post" : total.ToString("N0") + " posts";

            if (pages > 1)
            {
                var pager = new StringBuilder();
                pager.Append(PagerItem("Previous", ListUrl(page - 1), page > 1));
                pager.Append("<li class=\"page-item disabled\"><span class=\"page-link\">Page " + page + " of " + pages + "</span></li>");
                pager.Append(PagerItem("Next", ListUrl(page + 1), page < pages));
                litPager.Text = pager.ToString();
            }
        }

        private string ListUrl(int page)
        {
            string url = ResolveUrl("~/Member/Forum") + "?page=" + page;
            return characterFilter != 0 ? url + "&character=" + characterFilter : url;
        }

        private string PagerItem(string text, string url, bool enabled)
        {
            return enabled
                ? "<li class=\"page-item\"><a class=\"page-link\" href=\"" + Server.HtmlEncode(url) + "\">" + text + "</a></li>"
                : "<li class=\"page-item disabled\"><span class=\"page-link\">" + text + "</span></li>";
        }

        // Speech bubble shown in place of a character for posts that aren't about one
        protected const string BubbleIcon =
            "<svg viewBox=\"0 0 24 24\" width=\"24\" height=\"24\" focusable=\"false\"><path d=\"M4 5h16v11H9l-5 4z\" fill=\"none\" " +
            "stroke=\"currentColor\" stroke-width=\"2\" stroke-linejoin=\"round\"/></svg>";

        // List card's left square: the post's character on practice paper (opens its writing page), or a speech bubble
        protected string ThreadMark(object characterId, object symbol)
        {
            if (characterId == null || characterId == DBNull.Value)
                return "<span class=\"nc-thread-mark is-icon\" aria-hidden=\"true\">" + BubbleIcon + "</span>";
            string glyph = Server.HtmlEncode((string)symbol);
            return "<a class=\"nc-sheet nc-thread-mark\" lang=\"ja\" title=\"Practise " + glyph + "\" aria-label=\"Practise " + glyph +
                   "\" href=\"" + ResolveUrl("~/Member/Writing?id=" + characterId) + "\">" + glyph + "</a>";
        }

        // One post's character: a bigger practice square with a "Practise" link (empty when the post isn't about a character)
        private string CharacterTag(object characterId, object symbol)
        {
            if (characterId == null || characterId == DBNull.Value) return "";
            string glyph = Server.HtmlEncode((string)symbol);
            return "<a class=\"nc-op-char\" href=\"" + ResolveUrl("~/Member/Writing?id=" + characterId) + "\">" +
                   "<span class=\"nc-sheet\" lang=\"ja\">" + glyph + "</span><span class=\"nc-op-char-label\">Practise <span lang=\"ja\">" +
                   glyph + "</span></span></a>";
        }

        // A round initial for a username; the colour comes from the name, so a person always gets the same one
        protected string Avatar(object username, bool large = false)
        {
            string name = Convert.ToString(username);
            int colour = 0;
            foreach (char ch in name) colour += ch;
            string initial = name.Length > 0 ? char.ToUpperInvariant(name[0]).ToString() : "?";
            return "<span class=\"nc-avatar nc-avatar-" + (colour % 6) + (large ? " nc-avatar-lg" : "") + "\" aria-hidden=\"true\">" +
                   Server.HtmlEncode(initial) + "</span>";
        }

        // "3 h ago", "yesterday", or a date for anything older than a week; the exact time shows on hover
        protected string Ago(object when)
        {
            DateTime at = (DateTime)when;
            TimeSpan age = DateTime.Now - at;
            string text;
            if (age.TotalMinutes < 1) text = "just now";
            else if (age.TotalHours < 1) text = (int)age.TotalMinutes + " min ago";
            else if (age.TotalDays < 1) text = (int)age.TotalHours + " h ago";
            else if (age.TotalDays < 2) text = "yesterday";
            else if (age.TotalDays < 7) text = (int)age.TotalDays + " days ago";
            else text = at.ToString(at.Year == DateTime.Now.Year ? "d MMM" : "d MMM yyyy");
            return "<time datetime=\"" + at.ToString("yyyy-MM-ddTHH:mm") + "\" title=\"" + at.ToString("d MMM yyyy, HH:mm") + "\">" + text + "</time>";
        }

        protected bool IsMine(object userId)
        {
            return Convert.ToInt32(userId) == CurrentUser.UserId;
        }

        protected bool IsAuthor(object userId)
        {
            return Convert.ToInt32(userId) == postAuthorId;
        }

        // ---------- one post ----------
        private void ShowPost()
        {
            DataTable found = Db.Query(@"
                SELECT p.UserID, p.Title, p.Content, p.CreatedAt, p.UpdatedAt, u.Username, c.CharacterID, c.Symbol
                FROM ForumPosts p
                JOIN Users u ON u.UserID = p.UserID
                LEFT JOIN Characters c ON c.CharacterID = p.CharacterID
                WHERE p.PostID = @id", Db.P("@id", postId));
            if (found.Rows.Count == 0)
            {
                Response.Redirect("~/Member/Forum");
                return;
            }
            DataRow post = found.Rows[0];
            postAuthorId = (int)post["UserID"];

            Page.Title = (string)post["Title"];
            litTitle.Text = Server.HtmlEncode((string)post["Title"]);
            litTag.Text = CharacterTag(post["CharacterID"], post["Symbol"]);
            litByline.Text = Avatar(post["Username"]) +
                             " <span class=\"nc-thread-author\">" + Server.HtmlEncode((string)post["Username"]) + "</span>" +
                             " <span aria-hidden=\"true\">&middot;</span> " + Ago(post["CreatedAt"]) +
                             (post["UpdatedAt"] != DBNull.Value ? " <span aria-hidden=\"true\">&middot;</span> <span>edited</span>" : "");
            litContent.Text = Server.HtmlEncode((string)post["Content"]);

            phOwner.Visible = IsMine(post["UserID"]);
            lnkEdit.NavigateUrl = "~/Member/Forum?edit=" + postId;

            DataTable replies = Db.Query(@"
                SELECT r.ReplyID, r.UserID, r.Content, r.CreatedAt, u.Username
                FROM ForumReplies r JOIN Users u ON u.UserID = r.UserID
                WHERE r.PostID = @id
                ORDER BY r.CreatedAt, r.ReplyID", Db.P("@id", postId));
            rptReplies.DataSource = replies;
            rptReplies.DataBind();
            litReplyCount.Text = replies.Rows.Count == 0 ? "No replies yet. Be the first to help."
                               : replies.Rows.Count == 1 ? "1 reply" : replies.Rows.Count + " replies";

            pnlList.Visible = false;
            pnlPost.Visible = true;
        }

        protected void btnReply_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            // Only onto a post that still exists (it may have been deleted while the reply was being written)
            int added = Db.Execute(@"
                INSERT INTO ForumReplies (PostID, UserID, Content)
                SELECT @post, @user, @content WHERE EXISTS (SELECT 1 FROM ForumPosts WHERE PostID = @post)",
                Db.P("@post", postId), Db.P("@user", CurrentUser.UserId), Db.P("@content", txtReply.Text.Trim()));
            Response.Redirect(added == 1 ? "~/Member/Forum?post=" + postId + "&replied=1#replies" : "~/Member/Forum");
        }

        protected void btnDeletePost_Click(object sender, EventArgs e)
        {
            // Your own post only; its replies go with it (cascade)
            Db.Execute("DELETE FROM ForumPosts WHERE PostID = @id AND UserID = @user",
                Db.P("@id", postId), Db.P("@user", CurrentUser.UserId));
            Response.Redirect("~/Member/Forum?deleted=1");
        }

        protected void rptReplies_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "DeleteReply") return;
            // Your own reply, on the post on screen
            Db.Execute("DELETE FROM ForumReplies WHERE ReplyID = @id AND PostID = @post AND UserID = @user",
                Db.P("@id", Convert.ToInt32(e.CommandArgument)), Db.P("@post", postId), Db.P("@user", CurrentUser.UserId));
            Response.Redirect("~/Member/Forum?post=" + postId + "&replyDeleted=1#replies");
        }

        // ---------- new / edit ----------
        private void ShowEditor()
        {
            if (editId != 0)
            {
                DataTable found = Db.Query(@"
                    SELECT p.Title, p.Content, c.Symbol
                    FROM ForumPosts p LEFT JOIN Characters c ON c.CharacterID = p.CharacterID
                    WHERE p.PostID = @id AND p.UserID = @user",
                    Db.P("@id", editId), Db.P("@user", CurrentUser.UserId));
                if (found.Rows.Count == 0)
                {
                    Response.Redirect("~/Member/Forum");   // not there, or not yours
                    return;
                }
                DataRow post = found.Rows[0];
                txtTitle.Text = (string)post["Title"];
                txtContent.Text = (string)post["Content"];
                txtCharacter.Text = Convert.ToString(post["Symbol"]);
                litEditorHeading.Text = "Edit post";
                btnSave.Text = "Save changes";
                lnkEditorBack.NavigateUrl = "~/Member/Forum?post=" + editId;
            }
            else
            {
                // Started from a character's page or filter: fill that character in
                if (characterFilter != 0)
                    txtCharacter.Text = Convert.ToString(Db.Scalar(
                        "SELECT Symbol FROM Characters WHERE CharacterID = @id", Db.P("@id", characterFilter)));
                litEditorHeading.Text = "New post";
                btnSave.Text = "Post";
                lnkEditorBack.NavigateUrl = "~/Member/Forum" + (characterFilter != 0 ? "?character=" + characterFilter : "");
            }
            Page.Title = litEditorHeading.Text;
            pnlList.Visible = false;
            pnlEditor.Visible = true;
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            // The character box is optional, but if it is filled in it must be a character in the library.
            // Compared as plain code points, so あ and ア stay different characters.
            object characterId = null;
            string symbol = txtCharacter.Text.Trim();
            if (symbol.Length > 0)
            {
                characterId = Db.Scalar("SELECT CharacterID FROM Characters WHERE Symbol = @s COLLATE Latin1_General_100_BIN2",
                    Db.P("@s", symbol));
                cvCharacter.IsValid = characterId != null;
            }
            if (!Page.IsValid) return;

            var values = new[]
            {
                Db.P("@title", txtTitle.Text.Trim()),
                Db.P("@content", txtContent.Text.Trim()),
                Db.P("@character", characterId),
                Db.P("@user", CurrentUser.UserId),
                Db.P("@id", editId)
            };

            if (editId != 0)
            {
                int changed = Db.Execute(@"
                    UPDATE ForumPosts
                       SET Title = @title, Content = @content, CharacterID = @character, UpdatedAt = SYSDATETIME()
                     WHERE PostID = @id AND UserID = @user", values);
                Response.Redirect(changed == 1 ? "~/Member/Forum?post=" + editId + "&saved=1" : "~/Member/Forum");
            }
            else
            {
                int newId = Convert.ToInt32(Db.Scalar(@"
                    INSERT INTO ForumPosts (UserID, CharacterID, Title, Content)
                    VALUES (@user, @character, @title, @content);
                    SELECT CAST(SCOPE_IDENTITY() AS INT);", values));
                Response.Redirect("~/Member/Forum?post=" + newId + "&posted=1");
            }
        }
    }
}
