using System;
using System.Data;
using System.Web.UI.WebControls;

namespace NihonCloud.Admin
{
    // Admin: quiz questions. Turn the generated question types on/off (QuizGenerator only uses
    // enabled types), and list / delete the custom questions. Add / Edit go to QuestionEdit.
    public partial class Questions : AdminPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            ddlLevel.DataSource = Db.Query("SELECT LevelID, LevelName FROM Levels ORDER BY SortOrder");
            ddlLevel.DataBind();
            if (LevelId != 0) ddlLevel.SelectedValue = LevelId.ToString();

            if (Request.QueryString["saved"] == "1")
            {
                lblMessage.Text = "Question saved.";
                lblMessage.Visible = true;
            }

            LoadTypes();
            LoadQuestions();
        }

        // The level filter comes from the address, so it stays the same after Delete
        private int LevelId
        {
            get
            {
                int levelId;
                int.TryParse(Request.QueryString["level"], out levelId);
                return ddlLevel.Items.FindByValue(levelId.ToString()) != null ? levelId : 0;
            }
        }

        private void LoadTypes()
        {
            gvTypes.DataSource = Db.Query(
                "SELECT TypeID, TypeName, AppliesTo, REPLACE(PromptTemplate, '{prompt}', '...') AS PromptTemplate, IsEnabled FROM QuizQuestionTypes ORDER BY TypeID");
            gvTypes.DataBind();
        }

        private void LoadQuestions()
        {
            DataTable questions = Db.Query(@"
                SELECT q.QuestionID, q.QuestionText, q.IsEnabled, l.LevelName, c.Symbol,
                       CASE q.CorrectOption WHEN 'A' THEN q.OptionA WHEN 'B' THEN q.OptionB
                                            WHEN 'C' THEN q.OptionC ELSE q.OptionD END AS CorrectAnswer
                FROM QuizQuestions q
                JOIN Levels l ON l.LevelID = q.LevelID
                LEFT JOIN Characters c ON c.CharacterID = q.CharacterID
                WHERE @levelId = 0 OR q.LevelID = @levelId
                ORDER BY l.SortOrder, q.QuestionID",
                Db.P("@levelId", LevelId));

            litCount.Text = questions.Rows.Count == 0 ? "No custom questions yet."
                          : questions.Rows.Count == 1 ? "1 question" : questions.Rows.Count + " questions";

            pnlTable.Visible = questions.Rows.Count > 0;
            gvQuestions.DataSource = questions;
            gvQuestions.DataBind();
        }

        protected void btnFilter_Click(object sender, EventArgs e)
        {
            Response.Redirect(ResolveUrl("~/Admin/Questions") +
                (ddlLevel.SelectedValue != "" ? "?level=" + ddlLevel.SelectedValue : ""));
        }

        protected void gvTypes_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "ToggleType") return;

            // Keep at least one kana and one kanji type on, or those levels could not build a quiz
            int changed = Db.Execute(@"
                UPDATE t SET IsEnabled = CASE WHEN t.IsEnabled = 1 THEN 0 ELSE 1 END
                FROM QuizQuestionTypes t
                WHERE t.TypeID = @id
                  AND (t.IsEnabled = 0 OR EXISTS (SELECT 1 FROM QuizQuestionTypes o
                                                  WHERE o.AppliesTo = t.AppliesTo AND o.TypeID <> t.TypeID AND o.IsEnabled = 1))",
                Db.P("@id", Convert.ToInt32(e.CommandArgument)));

            if (changed == 1)
            {
                lblMessage.Text = "Question type updated.";
            }
            else
            {
                lblMessage.Text = "At least one question type must stay on for kana and for kanji.";
                lblMessage.CssClass = "alert alert-warning d-block";
            }
            lblMessage.Visible = true;
            LoadTypes();
        }

        protected void gvQuestions_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvQuestions.PageIndex = e.NewPageIndex;
            LoadQuestions();
        }

        protected void gvQuestions_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "DeleteQuestion") return;   // paging also comes through here

            // Past quizzes keep their copy of the question; they just stop pointing at it
            Db.Execute(@"
                UPDATE QuizAttemptQuestions SET CustomQuestionID = NULL WHERE CustomQuestionID = @id;
                DELETE FROM QuizQuestions WHERE QuestionID = @id;",
                Db.P("@id", Convert.ToInt32(e.CommandArgument)));

            lblMessage.Text = "Question deleted.";
            lblMessage.Visible = true;
            LoadQuestions();
        }
    }
}
