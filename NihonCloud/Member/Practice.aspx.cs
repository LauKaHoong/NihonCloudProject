using System;
using System.Data;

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
        }

        // ---------- page pieces ----------

        private void BuildStats(int userId, int streak, DailyPractice.Status status)
        {
            int seen = Convert.ToInt32(Db.Scalar(@"
                SELECT COUNT(*) FROM CharacterMastery
                WHERE UserID = @u AND (QuizSeen > 0 OR WritingAttempts > 0 OR LastReviewedAt IS NOT NULL)", Db.P("@u", userId)));
            int all = Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Characters"));

            rptStats.DataSource = new[]
            {
                new { Value = streak.ToString(), Label = "day streak" },
                new { Value = status.Touched + " / " + status.Total, Label = "studied today" },
                new { Value = seen + " / " + all, Label = "characters studied" }
            };
            rptStats.DataBind();
        }

        // The card that starts today's practice. It only says how many, not which characters.
        // Both buttons are set every time: after a dropdown postback the page is drawn again.
        private void BuildHub(DailyPractice.Status status)
        {
            phDone.Visible = status.Total > 0 && status.CheckedIn;
            lnkStart.Visible = status.Total > 0 && !status.CheckedIn;

            if (status.Total == 0)
            {
                litHubTitle.Text = "Nothing to practice yet";
                litHubText.Text = "There are no characters available for you today.";
                return;
            }

            litHubTitle.Text = status.Total + " characters today";

            if (status.CheckedIn)
            {
                litHubText.Text = "Done for today. You can go through them again whenever you like.";
            }
            else if (status.Touched > 0)
            {
                litHubText.Text = status.Touched + " of " + status.Total + " studied so far.";
                lnkStart.Text = "Continue";
            }
            else
            {
                litHubText.Text = "A mix of new characters and review.";
                lnkStart.Text = "Start today's practice";
            }
        }

        private void BuildWeak(int userId)
        {
            DataTable weak = Db.Query(@"
                SELECT TOP 8 c.CharacterID, c.Symbol
                FROM CharacterMastery m JOIN Characters c ON c.CharacterID = m.CharacterID
                WHERE m.UserID = @u AND m.LastQuizCorrect = 0
                ORDER BY m.LastQuizAt DESC", Db.P("@u", userId));
            rptWeak.DataSource = weak;
            rptWeak.DataBind();
            phWeak.Visible = weak.Rows.Count > 0;
        }
    }
}