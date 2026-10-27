using System;
using System.Collections.Generic;
using System.Data;
using System.IO;
using System.Text;

namespace NihonCloud.Member
{
    // Practice: the member's home after logging in ("Today").
    //   - says how many characters are in today's practice (but not which ones) and starts the session
    //   - shows the streak, level-check progress, weak spots and the other practice pages
    // The set of characters and the check-in live in DailyPractice; the session itself is Daily.aspx.
    public partial class Practice : MemberPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;   // the dropdown handler draws the page after a postback
            ShowPage();
        }

        protected void ddlGoal_SelectedIndexChanged(object sender, EventArgs e)
        {
            int goal;
            if (int.TryParse(ddlGoal.SelectedValue, out goal) && Array.IndexOf(DailyPractice.Goals, goal) >= 0)
            {
                Db.Execute("UPDATE Users SET DailyCardGoal = @g WHERE UserID = @u",
                    Db.P("@g", goal), Db.P("@u", CurrentUser.UserId));
            }
            ShowPage();
        }

        private void ShowPage()
        {
            int userId = CurrentUser.UserId;

            int goal = Convert.ToInt32(Db.Scalar("SELECT DailyCardGoal FROM Users WHERE UserID = @u", Db.P("@u", userId)));
            ddlGoal.SelectedValue = goal.ToString();

            DailyPractice.EnsureTodaysSet(userId, goal);
            DailyPractice.Status status = DailyPractice.GetStatus(userId);
            int streak = DailyPractice.Streak(userId);

            litName.Text = Server.HtmlEncode(CurrentUser.FullName);
            litLead.Text = status.CheckedIn
                ? "You've finished today's practice. Nice work."
                : "Your practice for today is ready.";

            BuildStats(userId, streak, status);
            BuildHub(status);
            BuildLevelCheck(userId);
            BuildWeak(userId);
            BuildTools();
        }

        // ---------- page pieces ----------

        private void BuildStats(int userId, int streak, DailyPractice.Status status)
        {
            var sb = new StringBuilder();
            sb.Append(Stat(streak.ToString(), "day streak"));
            sb.Append(Stat(status.Touched + " / " + status.Total, "studied today"));

            DataTable lv = CurrentLevelRow(userId);
            if (lv.Rows.Count == 1)
            {
                int seen = (int)lv.Rows[0]["SeenCharacters"], all = (int)lv.Rows[0]["TotalCharacters"];
                sb.Append(Stat(seen + " / " + all, "studied in " + Server.HtmlEncode((string)lv.Rows[0]["LevelName"])));
            }
            litStats.Text = sb.ToString();
        }

        private static string Stat(string value, string label)
        {
            return "<div class=\"col-6 col-md-4\"><div class=\"nc-stat\"><div class=\"nc-stat-value\">" + value +
                   "</div><div class=\"nc-stat-label\">" + label + "</div></div></div>";
        }

        // The card that starts today's practice. It only says how many, not which characters.
        private void BuildHub(DailyPractice.Status status)
        {
            if (status.Total == 0)
            {
                litHubTitle.Text = "Nothing to practice yet";
                litHubText.Text = "There are no characters available for you today.";
                litStart.Text = "";
                return;
            }

            litHubTitle.Text = status.Total + " characters today";
            string start = ResolveUrl("~/Member/Daily");

            if (status.CheckedIn)
            {
                litHubText.Text = "Done for today. You can go through them again whenever you like.";
                litStart.Text = "<span class=\"badge nc-badge-good\">All done for today</span> " +
                                "<a class=\"btn btn-outline-primary btn-sm ms-2\" href=\"" + start + "\">Practice again</a>";
            }
            else if (status.Touched > 0)
            {
                litHubText.Text = status.Touched + " of " + status.Total + " studied so far.";
                litStart.Text = "<a class=\"btn btn-primary\" href=\"" + start + "\">Continue</a>";
            }
            else
            {
                litHubText.Text = "A mix of new characters and review.";
                litStart.Text = "<a class=\"btn btn-primary\" href=\"" + start + "\">Start today's practice</a>";
            }
        }

        private DataTable CurrentLevelRow(int userId)
        {
            return Db.Query(@"
                SELECT v.LevelName, v.SeenCharacters, v.StrongCharacters, v.TotalCharacters, v.UnlockCoverage,
                       (SELECT COUNT(*) FROM Levels n WHERE n.SortOrder > v.SortOrder) AS NextCount
                FROM vw_UserLevelProgress v
                JOIN Users u ON u.UserID = v.UserID AND u.CurrentLevelID = v.LevelID
                WHERE v.UserID = @u", Db.P("@u", userId));
        }

        // Tells the member how close they are to the next level (no quiz needed)
        private void BuildLevelCheck(int userId)
        {
            DataTable lv = CurrentLevelRow(userId);
            if (lv.Rows.Count != 1 || (int)lv.Rows[0]["NextCount"] == 0) { litLevelCheck.Text = ""; return; }

            DataRow r = lv.Rows[0];
            int strong = (int)r["StrongCharacters"], total = (int)r["TotalCharacters"];
            int coverage = (int)r["UnlockCoverage"];
            int needed = (int)Math.Ceiling(coverage * total / 100.0);
            string level = Server.HtmlEncode((string)r["LevelName"]);

            litLevelCheck.Text =
                "<div class=\"alert alert-info mb-4\"><strong>Next level:</strong> " + strong + " of " + total + " " + level +
                " characters at strength 3 or more. You need " + needed + " (" + coverage + "%). " +
                "Keep up your daily practice to build strength.</div>";
        }

        private void BuildWeak(int userId)
        {
            DataTable weak = Db.Query(@"
                SELECT TOP 8 c.CharacterID, c.Symbol
                FROM CharacterMastery m JOIN Characters c ON c.CharacterID = m.CharacterID
                WHERE m.UserID = @u AND m.LastQuizCorrect = 0
                ORDER BY m.LastQuizAt DESC", Db.P("@u", userId));
            if (weak.Rows.Count == 0) { litWeak.Text = ""; return; }

            var sb = new StringBuilder("<section class=\"nc-panel nc-panel-tint mb-4\"><h2 class=\"h6 mb-3\">Worth another look</h2><div class=\"d-flex flex-wrap gap-2\">");
            foreach (DataRow r in weak.Rows)
            {
                sb.Append("<a class=\"btn btn-outline-primary\" lang=\"ja\" href=\"" +
                          ResolveUrl("~/Member/Writing?id=" + r["CharacterID"]) + "\">" +
                          Server.HtmlEncode((string)r["Symbol"]) + "</a>");
            }
            sb.Append("</div><p class=\"small text-muted mt-3 mb-0\">You got these wrong in a recent quiz.</p></section>");
            litWeak.Text = sb.ToString();
        }

        private void BuildTools()
        {
            var sb = new StringBuilder();
            sb.Append(Tool("~/Member/Quiz", "&#21839;", "Quiz", "Test what you know"));
            sb.Append(Tool("~/Member/Writing", "&#26360;", "Writing", "Draw any character"));
            sb.Append(Tool("~/Member/Library", "&#23383;", "Library", "Browse every character"));
            // teammates' pages appear here as soon as the file exists
            if (File.Exists(Server.MapPath("~/Member/Flashcards.aspx")))
                sb.Append(Tool("~/Member/Flashcards", "&#26413;", "Flashcards", "Review by memory"));
            sb.Append(Tool("~/Member/Dashboard", "&#36914;", "Progress", "See how far you've come"));
            sb.Append(Tool("~/Member/Forum", "&#35441;", "Forum", "Ask and help others"));
            litTools.Text = sb.ToString();
        }

        private string Tool(string url, string glyph, string title, string sub)
        {
            return "<div class=\"col-6 col-md-3\"><a class=\"nc-tile h-100\" href=\"" + ResolveUrl(url) + "\">" +
                   "<span class=\"nc-tile-glyph\" lang=\"ja\">" + glyph + "</span>" +
                   "<span class=\"nc-tile-title\">" + title + "</span>" +
                   "<span class=\"nc-tile-sub\">" + sub + "</span></a></div>";
        }
    }
}