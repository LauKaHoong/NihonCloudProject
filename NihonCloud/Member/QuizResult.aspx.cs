using System;
using System.Data;

namespace NihonCloud.Member
{
    // M5: the score after a submitted quiz. (W8d adds the review of wrong answers.)
    public partial class QuizResult : MemberPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            int attemptId;
            if (!int.TryParse(Request.QueryString["id"], out attemptId)) { NotFound(); return; }

            DataTable found = Db.Query(@"
                SELECT a.Score, a.TotalQuestions, a.Percentage, a.Mode, l.LevelName, l.PassMark
                FROM QuizAttempts a JOIN Levels l ON l.LevelID = a.LevelID
                WHERE a.AttemptID = @attemptId AND a.UserID = @userId AND a.Status = 'Completed'",
                Db.P("@attemptId", attemptId), Db.P("@userId", CurrentUser.UserId));

            if (found.Rows.Count == 0) { NotFound(); return; }

            DataRow a = found.Rows[0];
            decimal percentage = (decimal)a["Percentage"];
            int passMark = (int)a["PassMark"];
            bool isLevelQuiz = (string)a["Mode"] == "Level";
            bool passed = percentage >= passMark;

            litLevel.Text = Server.HtmlEncode((string)a["LevelName"]) + (isLevelQuiz ? " quiz" : " mistakes review");
            litScore.Text = $"{a["Score"]} / {a["TotalQuestions"]} ({percentage:0}%)";

            // Levels unlock by character strength, not by the pass mark, so either mode can level you up
            if (Request.QueryString["up"] == "1")
            {
                string newLevel = Convert.ToString(Db.Scalar(
                    "SELECT l.LevelName FROM Users u JOIN Levels l ON l.LevelID = u.CurrentLevelID WHERE u.UserID = @id",
                    Db.P("@id", CurrentUser.UserId)));
                pnlOutcome.CssClass = "alert alert-success mb-0";
                litOutcome.Text = "Passed! You unlocked <strong>" + Server.HtmlEncode(newLevel) + "</strong>.";
            }
            else if (!isLevelQuiz)
            {
                litOutcome.Text = "Every answer in a mistakes review still changes how strong each character is.";
            }
            else if (passed)
            {
                pnlOutcome.CssClass = "alert alert-success mb-0";
                litOutcome.Text = $"Passed (the pass mark is {passMark}%).";
            }
            else
            {
                litOutcome.Text = $"The pass mark is {passMark}%. Keep practicing: right answers make characters stronger, " +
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
            pnlWrong.Visible = wrong.Rows.Count > 0;
            pnlPerfect.Visible = wrong.Rows.Count == 0;
        }

        private void NotFound()
        {
            pnlResult.Visible = false;
            lblMessage.Text = "That result doesn't exist.";
            lblMessage.Visible = true;
        }
    }
}