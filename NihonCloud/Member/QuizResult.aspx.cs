using System;
using System.Data;
using System.Globalization;

namespace NihonCloud.Member
{
    // The score after a submitted quiz, with a review of the wrong answers.
    public partial class QuizResult : MemberPage
    {
        // The score ring: how full it is and its colour
        private const double RingLength = 326.73;   // circumference of the circle (2 x pi x 52)
        protected int Percent;
        protected string RingOffset = RingLength.ToString("0.##", CultureInfo.InvariantCulture);
        protected string RingClass = "";

        private int levelId;

        protected void Page_Load(object sender, EventArgs e)
        {
            int attemptId;
            if (!int.TryParse(Request.QueryString["id"], out attemptId)) { NotFound(); return; }

            DataTable found = Db.Query(@"
                SELECT a.Score, a.TotalQuestions, a.Percentage, a.Mode, a.LevelID, l.LevelName, l.PassMark
                FROM QuizAttempts a JOIN Levels l ON l.LevelID = a.LevelID
                WHERE a.AttemptID = @attemptId AND a.UserID = @userId AND a.Status = 'Completed'",
                Db.P("@attemptId", attemptId), Db.P("@userId", CurrentUser.UserId));

            if (found.Rows.Count == 0) { NotFound(); return; }

            DataRow a = found.Rows[0];
            decimal percentage = (decimal)a["Percentage"];
            int passMark = (int)a["PassMark"];
            bool isLevelQuiz = (string)a["Mode"] == "Level";
            bool passed = percentage >= passMark;
            levelId = (int)a["LevelID"];

            litLevel.Text = Server.HtmlEncode((string)a["LevelName"]) + (isLevelQuiz ? " quiz" : " mistakes review");
            litScore.Text = $"{a["Score"]} of {a["TotalQuestions"]} correct";
            litPassMark.Text = isLevelQuiz ? $"Pass mark: {passMark}%" : "Mistakes reviews have no pass mark.";

            Percent = (int)Math.Round(percentage);
            RingOffset = (RingLength * (100 - Percent) / 100).ToString("0.##", CultureInfo.InvariantCulture);   // always a dot, as SVG needs
            if (isLevelQuiz) RingClass = passed ? "nc-score-pass" : "nc-score-low";

            // Levels unlock by character strength, not by the pass mark, so either mode can level you up
            if (Session["LevelUpAttempt"] as int? == attemptId)
            {
                string newLevel = Convert.ToString(Db.Scalar(
                    "SELECT l.LevelName FROM Users u JOIN Levels l ON l.LevelID = u.CurrentLevelID WHERE u.UserID = @id",
                    Db.P("@id", CurrentUser.UserId)));
                pnlOutcome.CssClass = "alert alert-success mb-0";
                litOutcome.Text = (isLevelQuiz && passed ? "Passed! " : "") +
                                  "You unlocked <strong>" + Server.HtmlEncode(newLevel) + "</strong>.";
            }
            else if (!isLevelQuiz)
            {
                litOutcome.Text = "Every answer in a mistakes review still changes how strong each character is.";
            }
            else if (passed)
            {
                pnlOutcome.CssClass = "alert alert-success mb-0";
                litOutcome.Text = "Passed. Well done.";
            }
            else
            {
                litOutcome.Text = "Not passed this time. Keep practicing: right answers make characters stronger, " +
                                  "and the next level unlocks when enough of them are strong.";
            }

            // Review of wrong answers. An unanswered question is stored as wrong too.
            DataTable wrong = Db.Query(@"
                SELECT QuestionNo, Prompt,
                       ISNULL(CASE SelectedOption WHEN 'A' THEN OptionA WHEN 'B' THEN OptionB
                                                  WHEN 'C' THEN OptionC WHEN 'D' THEN OptionD END, N'(no answer)') AS YourAnswer,
                       CASE CorrectOption WHEN 'A' THEN OptionA WHEN 'B' THEN OptionB
                                          WHEN 'C' THEN OptionC WHEN 'D' THEN OptionD END AS CorrectAnswer
                FROM QuizAttemptQuestions
                WHERE AttemptID = @attemptId AND IsCorrect = 0
                ORDER BY QuestionNo", Db.P("@attemptId", attemptId));

            rptWrong.DataSource = wrong;
            rptWrong.DataBind();
            litWrongCount.Text = wrong.Rows.Count.ToString();
            pnlWrong.Visible = wrong.Rows.Count > 0;
            pnlPerfect.Visible = wrong.Rows.Count == 0;
            btnReview.Visible = wrong.Rows.Count > 0;
            if (wrong.Rows.Count == 0) lnkBack.Attributes["class"] = "btn btn-primary";   // the only button left, so make it the main one
        }

        // Review mistakes: a new quiz on this level with only the characters answered wrong
        protected void btnReview_Click(object sender, EventArgs e)
        {
            if (!LevelAccess.IsLevelUnlocked(levelId))
            {
                lblMessage.Text = "That level is locked.";
                lblMessage.Visible = true;
                return;
            }

            int attemptId = QuizGenerator.Create(CurrentUser.UserId, levelId, "Mistakes");
            if (attemptId == 0)
            {
                lblMessage.Text = "There are no mistakes to review on this level right now.";
                lblMessage.Visible = true;
                return;
            }
            Response.Redirect("~/Member/Quiz?attempt=" + attemptId);
        }

        private void NotFound()
        {
            pnlResult.Visible = false;
            phNotFoundHead.Visible = true;
            lblMessage.Text = "That result doesn't exist.";
            lblMessage.Visible = true;
        }
    }
}
