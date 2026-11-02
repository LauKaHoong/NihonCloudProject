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

            rptStats.DataSource = new[]
            {
                new { Value = Convert.ToInt32(stats["Members"]).ToString("N0"), Label = "Members" },
                new { Value = Convert.ToInt32(stats["QuizzesThisWeek"]).ToString("N0"), Label = "Quizzes this week" },
                new { Value = Convert.ToInt32(stats["ForumPosts"]).ToString("N0"), Label = "Forum posts" }
            };
            rptStats.DataBind();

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
            LoadUnanswered();
        }

        // ---------- forum tile ----------

        // Members answer each other, so a post nobody has replied to yet is not urgent:
        // it is a quiet count on the Forum tile, not a "Needs attention" item.
        // A post counts once a day has passed with no reply from anyone but its author.
        private void LoadUnanswered()
        {
            int unanswered = Convert.ToInt32(Db.Scalar(@"
                SELECT COUNT(*)
                FROM ForumPosts p
                WHERE p.CreatedAt <= DATEADD(HOUR, -24, SYSDATETIME())
                  AND NOT EXISTS (SELECT 1 FROM ForumReplies r WHERE r.PostID = p.PostID AND r.UserID <> p.UserID)"));
            lblUnanswered.Text = unanswered + " unanswered";
            lblUnanswered.ToolTip = (unanswered == 1 ? "1 post has" : unanswered + " posts have") +
                                    " had no reply for more than a day";
            lblUnanswered.Visible = unanswered > 0;
        }

        // ---------- needs attention ----------

        // Things only an admin can sort out. The box is hidden when there are none.
        private void LoadAttention()
        {
            var items = new List<string>();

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

            // Stroke order comes from Content/strokes/<code point>.json. Without that file the writing page
            // asks an online copy instead, which may not have the character, so the animation can fail.
            var noStrokes = Db.Query(@"
                SELECT c.CharacterID, c.Symbol
                FROM Characters c JOIN Levels l ON l.LevelID = c.LevelID
                ORDER BY l.SortOrder, c.SortOrder").Rows.Cast<DataRow>()
                .Where(r => !System.IO.File.Exists(Server.MapPath("~/Content/strokes/" +
                            char.ConvertToUtf32((string)r["Symbol"], 0).ToString("x") + ".json")))
                .ToList();
            if (noStrokes.Count > 0)
                items.Add((noStrokes.Count == 1 ? "1 character has" : noStrokes.Count + " characters have") +
                          " no stroke-order file on the server, so the writing page relies on an online copy that may not have " +
                          (noStrokes.Count == 1 ? "it" : "them") + ": " + CharacterLinks(noStrokes));

            // Levels with no characters: empty in the Library, and no quiz can be made from them
            var emptyLevels = Db.Query(@"
                SELECT l.LevelID, l.LevelName
                FROM Levels l
                WHERE NOT EXISTS (SELECT 1 FROM Characters c WHERE c.LevelID = l.LevelID)
                ORDER BY l.SortOrder").Rows.Cast<DataRow>().ToList();
            var emptyIds = new HashSet<int>(emptyLevels.Select(r => (int)r["LevelID"]));
            if (emptyLevels.Count > 0)
                items.Add(string.Join(", ", emptyLevels.Select(r => Server.HtmlEncode((string)r["LevelName"]))) +
                          (emptyLevels.Count == 1 ? " has" : " have") + " no characters yet. <a href=\"" +
                          ResolveUrl("~/Admin/Characters") + "\">Add characters</a>");

            // Disabled accounts can't log in, but what they posted on the forum is still showing
            DataTable disabledPosters = Db.Query(@"
                SELECT u.Username, COUNT(*) AS Posts
                FROM Users u JOIN ForumPosts p ON p.UserID = u.UserID
                WHERE u.IsActive = 0
                GROUP BY u.UserID, u.Username
                ORDER BY u.Username");
            if (disabledPosters.Rows.Count > 0)
            {
                var names = disabledPosters.Rows.Cast<DataRow>().Select(r => Server.HtmlEncode((string)r["Username"]));
                items.Add((disabledPosters.Rows.Count == 1 ? "1 disabled account still has" : disabledPosters.Rows.Count + " disabled accounts still have") +
                          " forum posts showing (" + ListOf(names, ", ", 5) + "). <a href=\"" +
                          ResolveUrl("~/Admin/Forum") + "\">Check the forum</a>");
            }

            // Levels the quiz page can't make a quiz for, with the question types that are switched on
            // (empty levels are already listed above)
            var noQuiz = Db.Query("SELECT LevelID, LevelName FROM Levels ORDER BY SortOrder").Rows.Cast<DataRow>()
                .Where(r => !emptyIds.Contains((int)r["LevelID"]) && !QuizGenerator.CanMakeLevelQuiz((int)r["LevelID"]))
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
    }
}