using NihonCloud;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace NihonCloud.Admin
{
    public partial class Dashboard : AdminPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            // Three headline numbers. The other totals are on their own manage pages.
            System.Data.DataRow stats = Db.Query(@"
                SELECT (SELECT COUNT(*) FROM Users WHERE Role = 'Member')                AS Members,
                       (SELECT COUNT(*) FROM QuizAttempts
                         WHERE Status = 'Completed' AND CompletedAt >= DATEADD(DAY, -7, SYSDATETIME())) AS QuizzesThisWeek,
                       (SELECT COUNT(*) FROM ForumPosts)                                  AS ForumPosts").Rows[0];

            litStats.Text = Stat(stats["Members"], "Members")
                          + Stat(stats["QuizzesThisWeek"], "Quizzes this week")
                          + Stat(stats["ForumPosts"], "Forum posts");

            // Recent activity: the latest three of each (the Activity page has the rest)
            rptMembers.DataSource = Db.Query(@"
                SELECT TOP 3 u.FullName, u.Username, u.CreatedAt
                FROM Users u
                WHERE u.Role = 'Member'
                ORDER BY u.CreatedAt DESC");
            rptMembers.DataBind();
            lblNoMembers.Visible = rptMembers.Items.Count == 0;

            rptQuizzes.DataSource = Db.Query(@"
                SELECT TOP 3 u.Username, l.LevelName, l.PassMark, a.Score, a.TotalQuestions, a.CompletedAt
                FROM QuizAttempts a
                JOIN Users u ON u.UserID = a.UserID
                JOIN Levels l ON l.LevelID = a.LevelID
                WHERE a.Status = 'Completed'
                ORDER BY a.CompletedAt DESC");
            rptQuizzes.DataBind();
            lblNoQuizzes.Visible = rptQuizzes.Items.Count == 0;

            rptPosts.DataSource = Db.Query(@"
                SELECT TOP 3 p.PostID, p.Title, p.CreatedAt, u.Username
                FROM ForumPosts p JOIN Users u ON u.UserID = p.UserID
                ORDER BY p.CreatedAt DESC");
            rptPosts.DataBind();
            lblNoPosts.Visible = rptPosts.Items.Count == 0;

            LoadAttention();
        }

        // ---------- needs attention ----------

        // Things only an admin can sort out. The box is hidden when there are none.
        private void LoadAttention()
        {
            var items = new List<string>();

            // Forum posts nobody else has replied to after a day (the author's own replies don't count)
            DataTable waiting = Db.Query(@"
                SELECT p.PostID, p.Title
                FROM ForumPosts p
                WHERE p.CreatedAt <= DATEADD(HOUR, -24, SYSDATETIME())
                  AND NOT EXISTS (SELECT 1 FROM ForumReplies r WHERE r.PostID = p.PostID AND r.UserID <> p.UserID)
                ORDER BY p.CreatedAt");
            if (waiting.Rows.Count > 0)
            {
                var titles = waiting.Rows.Cast<DataRow>()
                    .Select(r => "<a href=\"" + ResolveUrl("~/Member/Forum?post=" + r["PostID"]) + "\">" +
                                 Server.HtmlEncode((string)r["Title"]) + "</a>");
                items.Add((waiting.Rows.Count == 1 ? "1 forum post has" : waiting.Rows.Count + " forum posts have") +
                          " been waiting more than a day for a reply: " + ListOf(titles, ", ", 5));
            }

            // Kanji play a recording on their writing page. Kana are spoken by the browser, so they need none.
            DataTable noRecording = Db.Query(@"
                SELECT c.CharacterID, c.Symbol
                FROM Characters c JOIN Levels l ON l.LevelID = c.LevelID
                WHERE c.CharType = 'Kanji' AND (c.AudioPath IS NULL OR LTRIM(RTRIM(c.AudioPath)) = '')
                ORDER BY l.SortOrder, c.SortOrder");
            if (noRecording.Rows.Count > 0)
                items.Add((noRecording.Rows.Count == 1 ? "1 kanji has" : noRecording.Rows.Count + " kanji have") +
                          " no recording: " + CharacterLinks(noRecording.Rows.Cast<DataRow>()));

            // A recording that is set but whose file is not on the server
            var lostFiles = Db.Query(@"
                SELECT c.CharacterID, c.Symbol, c.AudioPath
                FROM Characters c JOIN Levels l ON l.LevelID = c.LevelID
                WHERE c.AudioPath IS NOT NULL AND LTRIM(RTRIM(c.AudioPath)) <> ''
                ORDER BY l.SortOrder, c.SortOrder").Rows.Cast<DataRow>()
                .Where(r => AudioFile.UrlOrNull(r["AudioPath"]) == null).ToList();
            if (lostFiles.Count > 0)
                items.Add((lostFiles.Count == 1 ? "1 character's recording is" : lostFiles.Count + " characters' recordings are") +
                          " missing from the server: " + CharacterLinks(lostFiles));

            // Levels the quiz page can't make a quiz for, with the question types that are switched on
            var noQuiz = Db.Query("SELECT LevelID, LevelName FROM Levels ORDER BY SortOrder").Rows.Cast<DataRow>()
                .Where(r => !QuizGenerator.CanMakeLevelQuiz((int)r["LevelID"]))
                .Select(r => Server.HtmlEncode((string)r["LevelName"])).ToList();
            if (noQuiz.Count > 0)
                items.Add("Members can't start a quiz on " + string.Join(", ", noQuiz) +
                          ": no question can be made from " + (noQuiz.Count == 1 ? "its" : "their") +
                          " characters with the <a href=\"" + ResolveUrl("~/Admin/Questions") + "\">question types</a> that are switched on.");

            litAttention.Text = string.Concat(items.Select(i => "<li>" + i + "</li>"));
            phAttention.Visible = items.Count > 0;
        }

        // Each character links to its edit page, where a recording can be uploaded
        private string CharacterLinks(IEnumerable<DataRow> rows)
        {
            return ListOf(rows.Select(r => "<a lang=\"ja\" href=\"" + ResolveUrl("~/Admin/CharacterEdit?id=" + r["CharacterID"]) + "\">" +
                                            Server.HtmlEncode((string)r["Symbol"]) + "</a>"), " ", 12);
        }

        // The first few, then "and N more"
        private static string ListOf(IEnumerable<string> links, string separator, int max)
        {
            var all = links.ToList();
            string shown = string.Join(separator, all.Take(max));
            return all.Count > max ? shown + " and " + (all.Count - max) + " more" : shown;
        }

        // One stat tile (same markup as the Practice page)
        private static string Stat(object value, string label)
        {
            return "<div class=\"col-4\"><div class=\"nc-stat h-100\"><div class=\"nc-stat-value\">" +
                   Convert.ToInt32(value).ToString("N0") + "</div><div class=\"nc-stat-label\">" + label + "</div></div></div>";
        }
    }
}