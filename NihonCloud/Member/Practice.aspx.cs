using System;
using System.Collections.Generic;
using System.Data;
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

        protected void ddlNewFrom_SelectedIndexChanged(object sender, EventArgs e)
        {
            int levelId;
            if (int.TryParse(ddlNewFrom.SelectedValue, out levelId))
            {
                // 0 = automatic. Anything else must be a real level.
                bool valid = levelId == 0 ||
                    Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Levels WHERE LevelID = @l", Db.P("@l", levelId))) > 0;
                if (valid)
                {
                    Db.Execute("UPDATE Users SET DailyLevelID = @l WHERE UserID = @u",
                        Db.P("@l", levelId == 0 ? (object)DBNull.Value : levelId), Db.P("@u", CurrentUser.UserId));
                    DailyPractice.RestartSetIfNotStarted(CurrentUser.UserId);
                }
            }
            ShowPage();
        }

        private void ShowPage()
        {
            int userId = CurrentUser.UserId;

            int goal = Convert.ToInt32(Db.Scalar("SELECT DailyCardGoal FROM Users WHERE UserID = @u", Db.P("@u", userId)));
            ddlGoal.SelectedValue = goal.ToString();

            // the "New from" choices: Automatic, then every level
            if (ddlNewFrom.Items.Count == 0)
            {
                ddlNewFrom.Items.Add(new System.Web.UI.WebControls.ListItem("Automatic", "0"));
                foreach (DataRow lv in Db.Query("SELECT LevelID, LevelName FROM Levels ORDER BY SortOrder").Rows)
                    ddlNewFrom.Items.Add(new System.Web.UI.WebControls.ListItem((string)lv["LevelName"], Convert.ToString(lv["LevelID"])));
            }
            ddlNewFrom.SelectedValue = Convert.ToString(Db.Scalar("SELECT COALESCE(DailyLevelID, 0) FROM Users WHERE UserID = @u", Db.P("@u", userId)));

            DailyPractice.EnsureTodaysSet(userId, goal);
            DailyPractice.Status status = DailyPractice.GetStatus(userId);
            int streak = DailyPractice.Streak(userId);

            litName.Text = Server.HtmlEncode(CurrentUser.FullName);
            litLead.Text = status.CheckedIn
                ? "You've finished today's practice. Nice work."
                : "Your practice for today is ready.";

            BuildStats(userId, streak, status);
            BuildHub(status);
            BuildWeak(userId);
            BuildTools();
        }

        // ---------- page pieces ----------

        private void BuildStats(int userId, int streak, DailyPractice.Status status)
        {
            var sb = new StringBuilder();
            sb.Append(Stat(streak.ToString(), "day streak"));
            sb.Append(Stat(status.Touched + " / " + status.Total, "studied today"));


            int seen = Convert.ToInt32(Db.Scalar(@"
                SELECT COUNT(*) FROM CharacterMastery
                WHERE UserID = @u AND (QuizSeen > 0 OR WritingAttempts > 0 OR LastReviewedAt IS NOT NULL)", Db.P("@u", userId)));
            int all = Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Characters"));
            sb.Append(Stat(seen + " / " + all, "characters studied"));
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