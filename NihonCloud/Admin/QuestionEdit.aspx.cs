using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI.WebControls;

namespace NihonCloud.Admin
{
    // Admin: add a custom quiz question (no id) or edit one (?id=).
    public partial class QuestionEdit : AdminPage
    {
        private int questionId;   // 0 when adding

        protected void Page_Load(object sender, EventArgs e)
        {
            int.TryParse(Request.QueryString["id"], out questionId);
            litHeading.Text = questionId == 0 ? "Add question" : "Edit question";
            Title = litHeading.Text;

            if (IsPostBack) return;

            ddlLevel.DataSource = Db.Query("SELECT LevelID, LevelName FROM Levels ORDER BY SortOrder");
            ddlLevel.DataBind();

            if (questionId == 0)
            {
                LoadCharacters();
                return;
            }

            DataTable found = Db.Query("SELECT * FROM QuizQuestions WHERE QuestionID = @id", Db.P("@id", questionId));
            if (found.Rows.Count == 0)
            {
                Response.Redirect("~/Admin/Questions");
                return;
            }

            DataRow q = found.Rows[0];
            ddlLevel.SelectedValue = q["LevelID"].ToString();
            LoadCharacters();
            if (ddlCharacter.Items.FindByValue(q["CharacterID"].ToString()) != null)
                ddlCharacter.SelectedValue = q["CharacterID"].ToString();
            txtQuestion.Text = (string)q["QuestionText"];
            txtA.Text = (string)q["OptionA"];
            txtB.Text = (string)q["OptionB"];
            txtC.Text = (string)q["OptionC"];
            txtD.Text = (string)q["OptionD"];
            ddlCorrect.SelectedValue = (string)q["CorrectOption"];
            chkEnabled.Checked = (bool)q["IsEnabled"];
        }

        // The characters of the chosen level (none until a level is chosen)
        private void LoadCharacters()
        {
            ddlCharacter.Items.Clear();
            ddlCharacter.Items.Add(new ListItem("None", ""));
            if (ddlLevel.SelectedValue == "") return;

            DataTable characters = Db.Query(@"
                SELECT CharacterID, Symbol + ' - ' + Romaji AS Display
                FROM Characters WHERE LevelID = @levelId ORDER BY SortOrder",
                Db.P("@levelId", Convert.ToInt32(ddlLevel.SelectedValue)));
            foreach (DataRow c in characters.Rows)
                ddlCharacter.Items.Add(new ListItem((string)c["Display"], c["CharacterID"].ToString()));
        }

        protected void ddlLevel_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadCharacters();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            var options = new List<string>();
            foreach (TextBox box in new[] { txtA, txtB, txtC, txtD })
            {
                string option = box.Text.Trim().ToLower();
                if (option != "" && options.Contains(option)) cvOptions.IsValid = false;
                options.Add(option);
            }

            if (!Page.IsValid) return;

            int levelId = Convert.ToInt32(ddlLevel.SelectedValue);

            // Only keep the character if it really is in the chosen level
            object characterId = null;
            int picked;
            if (int.TryParse(ddlCharacter.SelectedValue, out picked))
            {
                int inLevel = Convert.ToInt32(Db.Scalar(
                    "SELECT COUNT(*) FROM Characters WHERE CharacterID = @id AND LevelID = @levelId",
                    Db.P("@id", picked), Db.P("@levelId", levelId)));
                if (inLevel == 1) characterId = picked;
            }

            var values = new[]
            {
                Db.P("@levelId", levelId),
                Db.P("@characterId", characterId),
                Db.P("@text", txtQuestion.Text.Trim()),
                Db.P("@a", txtA.Text.Trim()),
                Db.P("@b", txtB.Text.Trim()),
                Db.P("@c", txtC.Text.Trim()),
                Db.P("@d", txtD.Text.Trim()),
                Db.P("@correct", ddlCorrect.SelectedValue),
                Db.P("@enabled", chkEnabled.Checked),
                Db.P("@id", questionId)
            };

            if (questionId == 0)
            {
                Db.Execute(@"
                    INSERT INTO QuizQuestions (LevelID, CharacterID, QuestionText, OptionA, OptionB, OptionC, OptionD, CorrectOption, IsEnabled)
                    VALUES (@levelId, @characterId, @text, @a, @b, @c, @d, @correct, @enabled)", values);
            }
            else
            {
                Db.Execute(@"
                    UPDATE QuizQuestions
                       SET LevelID = @levelId, CharacterID = @characterId, QuestionText = @text,
                           OptionA = @a, OptionB = @b, OptionC = @c, OptionD = @d,
                           CorrectOption = @correct, IsEnabled = @enabled
                     WHERE QuestionID = @id", values);
            }

            Response.Redirect("~/Admin/Questions?level=" + levelId + "&saved=1");
        }
    }
}
