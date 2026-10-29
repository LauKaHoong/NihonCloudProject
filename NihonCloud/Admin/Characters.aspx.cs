using System;
using System.Collections.Generic;
using System.Data;
using System.Web;
using System.Web.UI.WebControls;

namespace NihonCloud.Admin
{
    // Admin: manage characters. Search and filter by level; Add / Edit go to CharacterEdit.
    // Deleting a character also deletes its examples, quiz questions and everyone's progress on it (cascade).
    public partial class Characters : AdminPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // The form posts back to this address. Set here because ASP.NET's own version re-reads
            // the raw search and would stop the page on a <.
            Form.Action = Request.Unvalidated.RawUrl;

            if (IsPostBack) return;

            ddlLevel.DataSource = Db.Query("SELECT LevelID, LevelName FROM Levels ORDER BY SortOrder");
            ddlLevel.DataBind();

            txtSearch.Text = Search;
            if (LevelId != 0) ddlLevel.SelectedValue = LevelId.ToString();

            if (Request.QueryString["saved"] == "1")
            {
                lblMessage.Text = "Character saved.";
                lblMessage.Visible = true;
            }

            LoadCharacters();
        }

        // The filters come from the address, so they stay the same after Delete
        private string Search
        {
            get
            {
                // Read without ASP.NET's request check: a search may contain < (it is only ever shown encoded)
                string search = (Request.Unvalidated.QueryString["q"] ?? "").Trim();
                return search.Length > 30 ? search.Substring(0, 30) : search;
            }
        }

        private int LevelId
        {
            get
            {
                int levelId;
                int.TryParse(Request.QueryString["level"], out levelId);
                return ddlLevel.Items.FindByValue(levelId.ToString()) != null ? levelId : 0;
            }
        }

        private void LoadCharacters()
        {
            string like = "%" + Search.Replace("[", "[[]").Replace("%", "[%]").Replace("_", "[_]") + "%";

            DataTable characters = Db.Query(@"
                SELECT c.CharacterID, c.Symbol, c.CharType, c.Romaji, c.Meaning, c.StrokeCount, c.AudioPath, l.LevelName
                FROM Characters c JOIN Levels l ON l.LevelID = c.LevelID
                WHERE (@levelId = 0 OR c.LevelID = @levelId)
                  AND (@search = '' OR c.Symbol = @search COLLATE Latin1_General_100_BIN2
                                    OR c.Romaji LIKE @like OR c.Meaning LIKE @like)
                ORDER BY l.SortOrder, c.SortOrder",
                Db.P("@levelId", LevelId), Db.P("@search", Search), Db.P("@like", like));

            litCount.Text = characters.Rows.Count == 0 ? "No characters found."
                          : characters.Rows.Count == 1 ? "1 character" : characters.Rows.Count.ToString("N0") + " characters";

            pnlTable.Visible = characters.Rows.Count > 0;
            gvCharacters.DataSource = characters;
            gvCharacters.DataBind();
        }

        // Search: go to the same page with the filters in the address (so F5 doesn't resubmit a form)
        protected void btnSearch_Click(object sender, EventArgs e)
        {
            var parts = new List<string>();
            string search = txtSearch.Text.Trim();
            if (search.Length > 0) parts.Add("q=" + HttpUtility.UrlEncode(search));
            if (ddlLevel.SelectedValue != "") parts.Add("level=" + ddlLevel.SelectedValue);
            Response.Redirect(ResolveUrl("~/Admin/Characters") + (parts.Count > 0 ? "?" + string.Join("&", parts) : ""));
        }

        protected void gvCharacters_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvCharacters.PageIndex = e.NewPageIndex;
            LoadCharacters();
        }

        protected void gvCharacters_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "DeleteCharacter") return;   // paging also comes through here

            int characterId = Convert.ToInt32(e.CommandArgument);
            // Its custom questions go too (cascade), so past quizzes stop pointing at them first
            Db.Execute(@"
                UPDATE QuizAttemptQuestions SET CustomQuestionID = NULL
                 WHERE CustomQuestionID IN (SELECT QuestionID FROM QuizQuestions WHERE CharacterID = @id);
                DELETE FROM Characters WHERE CharacterID = @id;",
                Db.P("@id", characterId));

            lblMessage.Text = "Character deleted.";
            lblMessage.Visible = true;
            LoadCharacters();
        }
    }
}
