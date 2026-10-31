using System;
using System.Collections.Generic;
using System.Data;

namespace NihonCloud.Member
{
    // Progress page: overall progress, streak, progress on every level (vw_UserLevelProgress) and recent quizzes
    public partial class Dashboard : MemberPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            litName.Text = Server.HtmlEncode(CurrentUser.FullName);

            int userId = CurrentUser.UserId;

            DataTable rows = Db.Query(@"
                SELECT LevelID, LevelName, TotalCharacters, MasteredCharacters,
                       WeakCharacters, SeenCharacters, BestQuizPercentage
                FROM vw_UserLevelProgress
                WHERE UserID = @id
                ORDER BY SortOrder", Db.P("@id", userId));

            var levels = new List<object>();
            int allTotal = 0, allMastered = 0, allWeak = 0, allSeen = 0;
            foreach (DataRow r in rows.Rows)
            {
                int total = (int)r["TotalCharacters"];
                int mastered = (int)r["MasteredCharacters"];
                string best = r["BestQuizPercentage"] == DBNull.Value
                    ? ""
                    : $" · best quiz {Convert.ToDecimal(r["BestQuizPercentage"]):0}%";

                allTotal += total;
                allMastered += mastered;
                allWeak += (int)r["WeakCharacters"];
                allSeen += (int)r["SeenCharacters"];

                levels.Add(new
                {
                    LevelName = (string)r["LevelName"],
                    Summary = $"{mastered}/{total} mastered{best}",
                    Percent = total == 0 ? 0 : mastered * 100 / total
                });
            }

            // The overall card
            litCurrentLevel.Text = $"{allMastered:N0} of {allTotal:N0} characters mastered";
            litCurrentSummary.Text = $"{allWeak:N0} weak · {allSeen:N0} seen";
            barMastered.Style["width"] = (allTotal == 0 ? 0 : allMastered * 100 / allTotal) + "%";

            rptLevels.DataSource = levels;
            rptLevels.DataBind();

            BuildStats(userId);
            LoadRecentQuizzes(userId);
        }

        // Streak, how many quizzes are finished, and the average score of level quizzes
        private void BuildStats(int userId)
        {
            DataRow quizzes = Db.Query(@"
                SELECT COUNT(*) AS Completed,
                       AVG(CASE WHEN Mode = 'Level' THEN Percentage END) AS AverageLevel
                FROM QuizAttempts
                WHERE UserID = @u AND Status = 'Completed'", Db.P("@u", userId)).Rows[0];

            int streak = DailyPractice.Streak(userId);
            int completed = Convert.ToInt32(quizzes["Completed"]);
            string average = quizzes["AverageLevel"] == DBNull.Value
                ? "-"
                : Convert.ToDecimal(quizzes["AverageLevel"]).ToString("0") + "%";

            rptStats.DataSource = new[]
            {
                new { Value = streak.ToString(), Label = "day streak" },
                new { Value = completed.ToString("N0"), Label = completed == 1 ? "quiz completed" : "quizzes completed" },
                new { Value = average, Label = "average level quiz score" }
            };
            rptStats.DataBind();
        }

        // The last ten submitted quizzes, newest first
        private void LoadRecentQuizzes(int userId)
        {
            DataTable quizzes = Db.Query(@"
                SELECT TOP 10 a.AttemptID, a.Mode, a.Score, a.TotalQuestions, a.Percentage, a.CompletedAt,
                       l.LevelName, l.PassMark
                FROM QuizAttempts a JOIN Levels l ON l.LevelID = a.LevelID
                WHERE a.UserID = @u AND a.Status = 'Completed'
                ORDER BY a.CompletedAt DESC", Db.P("@u", userId));

            rptQuizzes.DataSource = quizzes;
            rptQuizzes.DataBind();
            pnlQuizzes.Visible = quizzes.Rows.Count > 0;
            pnlNoQuizzes.Visible = quizzes.Rows.Count == 0;
        }

        // Green for a pass, orange below the pass mark; a mistakes review has no pass mark, so it gets a plain badge
        protected static string ScoreBadge(object mode, object percentage, object passMark)
        {
            if ((string)mode == "Mistakes") return "nc-badge-soft";
            return Convert.ToDecimal(percentage) >= Convert.ToInt32(passMark) ? "nc-badge-good" : "nc-badge-warn";
        }
    }
}
