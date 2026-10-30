using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Text;
using System.Web;

namespace NihonCloud.Admin
{
    // Admin: every member's activity in one list, newest first. New accounts, finished quizzes,
    // forum posts and forum replies. Filtered by type, time range and name, 20 to a page.
    // The filters live in the address (?type=&range=&q=&page=), so the dashboard can link straight to them.
    public partial class Activity : AdminPage
    {
        private const int PageSize = 20;

        private static readonly string[] Types = { "", "members", "quizzes", "forum" };
        private static readonly string[] TypeNames = { "All", "Members", "Quizzes", "Forum" };

        protected void Page_Load(object sender, EventArgs e)
        {
            // The form posts back to this address. Set here because ASP.NET's own version re-reads
            // the raw search and would stop the page on a <.
            Form.Action = Request.Unvalidated.RawUrl;

            if (IsPostBack) return;

            txtSearch.Text = Search;
            ddlRange.SelectedValue = Range;
            LoadActivity();
        }

        // ---------- filters from the address ----------

        private string Type
        {
            get
            {
                string type = Request.QueryString["type"] ?? "";
                return Array.IndexOf(Types, type) >= 0 ? type : "";
            }
        }

        // "7", "30" or "all". Opens on the last 30 days.
        private string Range
        {
            get
            {
                string range = Request.QueryString["range"];
                return range == "7" || range == "all" ? range : "30";
            }
        }

        private string Search
        {
            get
            {
                // Read without ASP.NET's request check: a search may contain < (it is only ever shown encoded)
                string search = (Request.Unvalidated.QueryString["q"] ?? "").Trim();
                return search.Length > 50 ? search.Substring(0, 50) : search;
            }
        }

        private string Url(string type, string range, string search, int page)
        {
            var parts = new List<string>();
            if (type != "") parts.Add("type=" + type);
            if (range != "30") parts.Add("range=" + range);
            if (search.Length > 0) parts.Add("q=" + HttpUtility.UrlEncode(search));
            if (page > 1) parts.Add("page=" + page);
            return ResolveUrl("~/Admin/Activity") + (parts.Count > 0 ? "?" + string.Join("&", parts) : "");
        }

        // ---------- the list ----------

        private void LoadActivity()
        {
            // Type pills keep the other filters
            var pills = new StringBuilder();
            for (int i = 0; i < Types.Length; i++)
            {
                bool active = Types[i] == Type;
                pills.Append("<li class=\"nav-item\"><a class=\"nav-link" + (active ? " active\" aria-current=\"page" : "") +
                             "\" href=\"" + Server.HtmlEncode(Url(Types[i], Range, Search, 1)) + "\">" + TypeNames[i] + "</a></li>");
            }
            litTypes.Text = pills.ToString();
            lnkClear.NavigateUrl = Url(Type, "30", "", 1);

            // null = no time limit
            object since = null;
            if (Range != "all") since = DateTime.Now.AddDays(-int.Parse(Range));
            string like = "%" + Search.Replace("[", "[[]").Replace("%", "[%]").Replace("_", "[_]") + "%";

            // One row per event. Only fixed text goes into the SQL; every value is a parameter.
            const string Feed = @"
                WITH Feed AS (
                    SELECT u.CreatedAt AS At, 'member' AS Kind, u.Username, u.FullName,
                           CAST(NULL AS nvarchar(150)) AS Title, CAST(NULL AS int) AS Score, CAST(NULL AS int) AS TotalQuestions,
                           CAST(NULL AS int) AS PassMark, CAST(NULL AS nvarchar(10)) AS Mode, CAST(NULL AS int) AS PostID
                    FROM Users u WHERE u.Role = 'Member'
                    UNION ALL
                    SELECT a.CompletedAt, 'quiz', u.Username, u.FullName, l.LevelName, a.Score, a.TotalQuestions, l.PassMark, a.Mode, NULL
                    FROM QuizAttempts a JOIN Users u ON u.UserID = a.UserID JOIN Levels l ON l.LevelID = a.LevelID
                    WHERE a.Status = 'Completed'
                    UNION ALL
                    SELECT p.CreatedAt, 'post', u.Username, u.FullName, p.Title, NULL, NULL, NULL, NULL, p.PostID
                    FROM ForumPosts p JOIN Users u ON u.UserID = p.UserID
                    UNION ALL
                    SELECT r.CreatedAt, 'reply', u.Username, u.FullName, p.Title, NULL, NULL, NULL, NULL, p.PostID
                    FROM ForumReplies r JOIN ForumPosts p ON p.PostID = r.PostID JOIN Users u ON u.UserID = r.UserID
                )";
            const string Where = @"
                WHERE (@type = '' OR (@type = 'members' AND Kind = 'member') OR (@type = 'quizzes' AND Kind = 'quiz')
                                  OR (@type = 'forum' AND Kind IN ('post', 'reply')))
                  AND (@since IS NULL OR At >= @since)
                  AND (Username LIKE @like OR FullName LIKE @like)";

            // A SqlParameter can only belong to one command, so each query gets its own
            Func<List<SqlParameter>> filters = () => new List<SqlParameter>
            {
                Db.P("@type", Type), Db.P("@since", since), Db.P("@like", like)
            };

            int total = Convert.ToInt32(Db.Scalar(Feed + " SELECT COUNT(*) FROM Feed" + Where, filters().ToArray()));
            int pages = Math.Max(1, (total + PageSize - 1) / PageSize);
            int page;
            if (!int.TryParse(Request.QueryString["page"], out page) || page < 1) page = 1;
            if (page > pages) page = pages;

            var paged = filters();
            paged.Add(Db.P("@skip", (page - 1) * PageSize));
            paged.Add(Db.P("@take", PageSize));
            rptActivity.DataSource = Db.Query(Feed + " SELECT * FROM Feed" + Where + @"
                ORDER BY At DESC
                OFFSET @skip ROWS FETCH NEXT @take ROWS ONLY", paged.ToArray());
            rptActivity.DataBind();

            pnlTable.Visible = total > 0;
            if (total == 0)
                litCount.Text = "Nothing found. Try a longer time range, another type, or clear the search.";
            else
            {
                int from = (page - 1) * PageSize + 1, to = Math.Min(page * PageSize, total);
                litCount.Text = total <= PageSize ? (total == 1 ? "1 event" : total + " events")
                                                  : $"Showing {from:N0}-{to:N0} of {total:N0} events";
            }

            if (pages > 1)
            {
                var pager = new StringBuilder();
                pager.Append(PagerItem("Previous", Url(Type, Range, Search, page - 1), page > 1));
                pager.Append("<li class=\"page-item disabled\"><span class=\"page-link\">Page " + page + " of " + pages + "</span></li>");
                pager.Append(PagerItem("Next", Url(Type, Range, Search, page + 1), page < pages));
                litPager.Text = pager.ToString();
            }
        }

        private string PagerItem(string text, string url, bool enabled)
        {
            return enabled
                ? "<li class=\"page-item\"><a class=\"page-link\" href=\"" + Server.HtmlEncode(url) + "\">" + text + "</a></li>"
                : "<li class=\"page-item disabled\"><span class=\"page-link\">" + text + "</span></li>";
        }

        // The Activity column: what happened, with a badge for quiz scores and a link to forum posts
        protected string Describe(object dataItem)
        {
            DataRowView row = (DataRowView)dataItem;
            switch ((string)row["Kind"])
            {
                case "member":
                    return "Joined NihonCloud";
                case "quiz":
                    int score = (int)row["Score"], total = (int)row["TotalQuestions"];
                    bool review = (string)row["Mode"] == "Mistakes";
                    // A mistakes review has no pass mark, so its score gets a plain badge
                    string badge = review ? "nc-badge-soft"
                                 : score * 100 >= (int)row["PassMark"] * total ? "nc-badge-good" : "nc-badge-warn";
                    return "Took the " + Server.HtmlEncode((string)row["Title"]) + (review ? " mistakes review" : " quiz") +
                           " <span class=\"badge " + badge + " ms-1\">" + score + " / " + total + "</span>";
                default:
                    string link = "<a href=\"" + ResolveUrl("~/Admin/Forum?post=" + row["PostID"]) + "\">" +
                                  Server.HtmlEncode((string)row["Title"]) + "</a>";
                    return ((string)row["Kind"] == "post" ? "Posted " : "Replied to ") + link;
            }
        }

        // Show: go to the same page with the filters in the address (so F5 doesn't resubmit a form)
        protected void btnSearch_Click(object sender, EventArgs e)
        {
            string range = ddlRange.SelectedValue == "7" || ddlRange.SelectedValue == "all" ? ddlRange.SelectedValue : "30";
            Response.Redirect(Url(Type, range, txtSearch.Text.Trim(), 1));
        }
    }
}
