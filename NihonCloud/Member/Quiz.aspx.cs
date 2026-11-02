using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace NihonCloud.Member
{
    // Quiz page: choose a level, answer the questions, submit. The server marks the quiz.
    // Answers are saved one by one as they are picked (QuizProgress.ashx), so an unfinished quiz
    // can be picked up again from the start page.
    public partial class Quiz : MemberPage
    {
        // The attempt being answered, for the page's script
        protected int AttemptId { get; private set; }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            int attemptId;
            if (int.TryParse(Request.QueryString["attempt"], out attemptId))
                ShowQuestions(attemptId);
            else
                ShowStart(null);
        }

        // ---------- View 0: continue or choose ----------

        private void ShowStart(string message)
        {
            if (message != null) ShowMessage(message);

            ddlLevel.DataSource = Db.Query("SELECT LevelID, LevelName FROM Levels ORDER BY SortOrder");
            ddlLevel.DataBind();

            LoadUnfinished();
            mvQuiz.ActiveViewIndex = 0;
        }

        private void ShowMessage(string message)
        {
            lblMessage.Text = message;
            lblMessage.Visible = true;
        }

        // The member's quizzes that were started but not submitted, newest first.
        // All of them, so an older one can still be continued or discarded.
        private void LoadUnfinished()
        {
            DataTable unfinished = Db.Query(@"
                SELECT a.AttemptID, a.TotalQuestions, a.StartedAt,
                       l.LevelName + CASE WHEN a.Mode = 'Mistakes' THEN N' · mistakes review' ELSE N' quiz' END AS Title,
                       (SELECT COUNT(*) FROM QuizAttemptQuestions q
                        WHERE q.AttemptID = a.AttemptID AND q.SelectedOption IS NOT NULL) AS Answered
                FROM QuizAttempts a JOIN Levels l ON l.LevelID = a.LevelID
                WHERE a.UserID = @userId AND a.Status = 'InProgress'
                ORDER BY a.StartedAt DESC", Db.P("@userId", CurrentUser.UserId));

            rptUnfinished.DataSource = unfinished;
            rptUnfinished.DataBind();
            pnlUnfinished.Visible = unfinished.Rows.Count > 0;

            // The latest three submitted quizzes, each linking to its result page
            DataTable recent = Db.Query(@"
                SELECT TOP 3 a.AttemptID, a.Score, a.TotalQuestions, a.CompletedAt,
                       l.LevelName + CASE WHEN a.Mode = 'Mistakes' THEN N' · mistakes review' ELSE N' quiz' END AS Title,
                       CAST(CASE WHEN a.Score * 100 >= l.PassMark * a.TotalQuestions THEN 1 ELSE 0 END AS bit) AS Passed
                FROM QuizAttempts a JOIN Levels l ON l.LevelID = a.LevelID
                WHERE a.UserID = @userId AND a.Status = 'Completed'
                ORDER BY a.CompletedAt DESC", Db.P("@userId", CurrentUser.UserId));
            rptRecent.DataSource = recent;
            rptRecent.DataBind();
            lblNoRecent.Visible = recent.Rows.Count == 0;
        }

        protected static int Percent(object part, object whole)
        {
            int total = Convert.ToInt32(whole);
            return total <= 0 ? 0 : Convert.ToInt32(part) * 100 / total;
        }

        // Discard: delete an unfinished quiz of your own (a submitted one is never touched)
        protected void rptUnfinished_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int attemptId;
            if (e.CommandName != "Discard" || !int.TryParse(Convert.ToString(e.CommandArgument), out attemptId)) return;

            Db.Execute(@"
                IF EXISTS (SELECT 1 FROM QuizAttempts WHERE AttemptID = @a AND UserID = @u AND Status = 'InProgress')
                BEGIN
                    DELETE FROM QuizAttemptQuestions WHERE AttemptID = @a;
                    DELETE FROM QuizAttempts WHERE AttemptID = @a;
                END",
                Db.P("@a", attemptId), Db.P("@u", CurrentUser.UserId));

            // Post/Redirect/Get, so a refresh doesn't post the discard again
            Response.Redirect("~/Member/Quiz");
        }

        protected void btnStart_Click(object sender, EventArgs e)
        {
            int levelId;
            if (!int.TryParse(ddlLevel.SelectedValue, out levelId)
                || Db.Scalar("SELECT 1 FROM Levels WHERE LevelID = @id", Db.P("@id", levelId)) == null)
            {
                ShowMessage("That level isn't available. Please choose another one.");
                return;
            }

            string mode = rblMode.SelectedValue == "Mistakes" ? "Mistakes" : "Level";
            int attemptId = QuizGenerator.Create(CurrentUser.UserId, levelId, mode);

            if (attemptId == 0)
            {
                ShowMessage(mode == "Mistakes"
                    ? "You haven't got anything wrong on this level yet, so there's nothing to review. Try a level quiz first."
                    : "We couldn't make any questions for this level. Please try another one.");
                return;
            }

            // Post/Redirect/Get: refreshing the quiz page must not create another attempt
            Response.Redirect("~/Member/Quiz?attempt=" + attemptId);
        }

        // ---------- View 1: answer ----------

        private void ShowQuestions(int attemptId)
        {
            // Only your own attempt: the user ID comes from the Session, never from the URL
            DataTable attempt = Db.Query(@"
                SELECT a.Status, a.Mode, a.LevelID, a.TotalQuestions, l.LevelName
                FROM QuizAttempts a JOIN Levels l ON l.LevelID = a.LevelID
                WHERE a.AttemptID = @attemptId AND a.UserID = @userId",
                Db.P("@attemptId", attemptId), Db.P("@userId", CurrentUser.UserId));

            if (attempt.Rows.Count == 0) { ShowStart("We couldn't find that quiz. It may have been discarded."); return; }

            DataRow a = attempt.Rows[0];
            if ((string)a["Status"] != "InProgress")
            {
                Response.Redirect("~/Member/QuizResult?id=" + attemptId);
            }

            AttemptId = attemptId;
            litTitle.Text = Server.HtmlEncode((string)a["LevelName"]) +
                            ((string)a["Mode"] == "Mistakes" ? " &middot; mistakes review" : " quiz");
            litTotal.Text = Convert.ToString(a["TotalQuestions"]);

            // CorrectOption is deliberately not selected: correct answers never reach the browser.
            // SelectedOption is: answers saved earlier are ticked again.
            rptQuestions.DataSource = Db.Query(@"
                SELECT QuestionNo, Prompt, OptionA, OptionB, OptionC, OptionD, SelectedOption
                FROM QuizAttemptQuestions WHERE AttemptID = @attemptId ORDER BY QuestionNo",
                Db.P("@attemptId", attemptId));
            rptQuestions.DataBind();
            mvQuiz.ActiveViewIndex = 1;
        }

        protected void rptQuestions_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType != ListItemType.Item && e.Item.ItemType != ListItemType.AlternatingItem) return;

            DataRowView row = (DataRowView)e.Item.DataItem;
            RadioButtonList answers = (RadioButtonList)e.Item.FindControl("rblAnswer");
            // A RadioButtonList writes its item text as HTML, so encode it (an option may contain < or &)
            foreach (char letter in "ABCD")
                answers.Items.Add(new ListItem(Server.HtmlEncode((string)row["Option" + letter]), letter.ToString()));

            // Screen readers announce the four options as one group, named by the question above them
            answers.Attributes["role"] = "radiogroup";
            answers.Attributes["aria-labelledby"] = "qzPrompt" + row["QuestionNo"];

            string saved = row["SelectedOption"] as string;
            if (saved != null && answers.Items.FindByValue(saved) != null) answers.SelectedValue = saved;
        }

        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;   // the validators also ran in the browser

            int attemptId;
            if (!int.TryParse(Request.QueryString["attempt"], out attemptId))
            {
                Response.Redirect("~/Member/Quiz");
            }

            // Still yours, and not submitted yet?
            object status = Db.Scalar("SELECT Status FROM QuizAttempts WHERE AttemptID = @a AND UserID = @u",
                                      Db.P("@a", attemptId), Db.P("@u", CurrentUser.UserId));
            if (status == null) Response.Redirect("~/Member/Quiz");
            if ((string)status != "InProgress") Response.Redirect("~/Member/QuizResult?id=" + attemptId);

            // 1. Save each selected option (most are saved already as they were picked; this catches any that weren't)
            foreach (RepeaterItem item in rptQuestions.Items)
            {
                HiddenField number = (HiddenField)item.FindControl("hfNo");
                RadioButtonList answers = (RadioButtonList)item.FindControl("rblAnswer");
                int questionNo;
                if (!int.TryParse(number.Value, out questionNo)) continue;
                if (answers.SelectedValue.Length != 1 || "ABCD".IndexOf(answers.SelectedValue) < 0) continue;

                Db.Execute(@"
                    UPDATE QuizAttemptQuestions SET SelectedOption = @selected
                    WHERE AttemptID = @attemptId AND QuestionNo = @questionNo",
                    Db.P("@selected", answers.SelectedValue), Db.P("@attemptId", attemptId), Db.P("@questionNo", questionNo));
            }

            // 2. Mark it: score, mastery and strength all happen inside the procedure
            try
            {
                Db.Execute(@"
                    DECLARE @score INT, @total INT;
                    EXEC sp_CompleteQuizAttempt @AttemptID = @a, @UserID = @u,
                         @Score = @score OUTPUT, @TotalQuestions = @total OUTPUT;",
                    Db.P("@a", attemptId), Db.P("@u", CurrentUser.UserId));
            }
            catch (SqlException ex) when (ex.Number == 50002)
            {
                // Submitted in another tab a moment ago: just show that result
                Response.Redirect("~/Member/QuizResult?id=" + attemptId);
                return;
            }

            Response.Redirect("~/Member/QuizResult?id=" + attemptId);
        }
    }
}
