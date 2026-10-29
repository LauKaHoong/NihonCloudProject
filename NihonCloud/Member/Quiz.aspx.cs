using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace NihonCloud.Member
{
    // Quiz page: choose a level, answer the questions, submit. The server marks the quiz.
    public partial class Quiz : MemberPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            int attemptId;
            if (int.TryParse(Request.QueryString["attempt"], out attemptId))
                ShowQuestions(attemptId);
            else
                ShowStart(null);
        }

        // ---------- View 0: choose ----------

        private void ShowStart(string message)
        {
            if (message != null)
            {
                lblMessage.Text = message;
                lblMessage.Visible = true;
            }

            ddlLevel.DataSource = LevelAccess.UnlockedLevels();
            ddlLevel.DataBind();

            string currentLevel = Convert.ToString(
                Db.Scalar("SELECT CurrentLevelID FROM Users WHERE UserID = @id", Db.P("@id", CurrentUser.UserId)));
            if (ddlLevel.Items.FindByValue(currentLevel) != null) ddlLevel.SelectedValue = currentLevel;

            mvQuiz.ActiveViewIndex = 0;
        }

        protected void btnStart_Click(object sender, EventArgs e)
        {
            int levelId;
            if (!int.TryParse(ddlLevel.SelectedValue, out levelId) || !LevelAccess.IsLevelUnlocked(levelId))
            {
                lblMessage.Text = "That level is locked.";
                lblMessage.Visible = true;
                return;
            }

            string mode = rblMode.SelectedValue == "Mistakes" ? "Mistakes" : "Level";
            int attemptId = QuizGenerator.Create(CurrentUser.UserId, levelId, mode);

            if (attemptId == 0)
            {
                lblMessage.Text = mode == "Mistakes"
                    ? "You have no wrong answers to review on this level yet. Take a level quiz first."
                    : "No questions could be made for this level.";
                lblMessage.Visible = true;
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
                SELECT a.Status, a.Mode, a.LevelID, l.LevelName
                FROM QuizAttempts a JOIN Levels l ON l.LevelID = a.LevelID
                WHERE a.AttemptID = @attemptId AND a.UserID = @userId",
                Db.P("@attemptId", attemptId), Db.P("@userId", CurrentUser.UserId));

            if (attempt.Rows.Count == 0) { ShowStart("That quiz doesn't exist."); return; }

            DataRow a = attempt.Rows[0];
            if ((string)a["Status"] != "InProgress")
            {
                Response.Redirect("~/Member/QuizResult?id=" + attemptId);
            }
            if (!LevelAccess.IsLevelUnlocked((int)a["LevelID"])) { ShowStart("That level is locked."); return; }

            litTitle.Text = Server.HtmlEncode((string)a["LevelName"]) +
                            ((string)a["Mode"] == "Mistakes" ? " &middot; mistakes review" : " quiz");

            // CorrectOption is deliberately not selected: correct answers never reach the browser
            rptQuestions.DataSource = Db.Query(@"
                SELECT QuestionNo, Prompt, OptionA, OptionB, OptionC, OptionD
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

            // 1. Save each selected option (the procedure marks them)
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

            // 2. Mark it: score, mastery and level-up all happen inside the procedure
            bool leveledUp;
            try
            {
                DataTable done = Db.Query(@"
                    DECLARE @score INT, @total INT, @up BIT;
                    EXEC sp_CompleteQuizAttempt @AttemptID = @a, @UserID = @u,
                         @Score = @score OUTPUT, @TotalQuestions = @total OUTPUT, @LeveledUp = @up OUTPUT;
                    SELECT @score AS Score, @total AS Total, @up AS LeveledUp;",
                    Db.P("@a", attemptId), Db.P("@u", CurrentUser.UserId));
                leveledUp = (bool)done.Rows[0]["LeveledUp"];
            }
            catch (SqlException ex) when (ex.Number == 50002)
            {
                // Submitted in another tab a moment ago: just show that result
                Response.Redirect("~/Member/QuizResult?id=" + attemptId);
                return;
            }

            // Kept on the server, so typing it into the address can't fake an unlock
            Session["LevelUpAttempt"] = leveledUp ? (object)attemptId : null;
            Response.Redirect("~/Member/QuizResult?id=" + attemptId);
        }
    }
}