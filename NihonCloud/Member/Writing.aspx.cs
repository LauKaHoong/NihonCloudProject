using System;
using System.Data;
using System.Web;

namespace NihonCloud.Member
{
    // M4 writing practice
    public partial class Writing : MemberPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            int characterId;
            if (int.TryParse(Request.QueryString["id"], out characterId))
                ShowPractice(characterId);
            else
                ShowChooser(null);
        }

        // ---------- View 0: choose a character ----------

        private void ShowChooser(string message)
        {
            if (message != null)
            {
                lblMessage.Text = message;
                lblMessage.Visible = true;
            }

            ddlLevel.DataSource = LevelAccess.UnlockedLevels();
            ddlLevel.DataBind();

            // Start on the member's current level
            string currentLevel = Convert.ToString(
                Db.Scalar("SELECT CurrentLevelID FROM Users WHERE UserID = @id", Db.P("@id", CurrentUser.UserId)));
            if (ddlLevel.Items.FindByValue(currentLevel) != null) ddlLevel.SelectedValue = currentLevel;

            BindCharacters();
            mvWriting.ActiveViewIndex = 0;
        }

        protected void ddlLevel_SelectedIndexChanged(object sender, EventArgs e)
        {
            BindCharacters();
        }

        private void BindCharacters()
        {
            int levelId;
            if (!int.TryParse(ddlLevel.SelectedValue, out levelId) || !LevelAccess.IsLevelUnlocked(levelId)) return;

            rptCharacters.DataSource = Db.Query(@"
                SELECT CharacterID, Symbol, COALESCE(Meaning, Romaji) AS Hint
                FROM Characters WHERE LevelID = @levelId ORDER BY SortOrder",
                Db.P("@levelId", levelId));
            rptCharacters.DataBind();
        }

        // ---------- View 1: practise one character ----------

        private void ShowPractice(int characterId)
        {
            DataTable found = Db.Query(@"
                SELECT c.CharacterID, c.LevelID, c.CharType, c.Symbol, c.Romaji, c.Meaning,
                       c.Kunyomi, c.KunyomiRomaji, c.Onyomi, c.OnyomiRomaji, c.StrokeCount, c.SortOrder,
                       l.LevelName
                FROM Characters c JOIN Levels l ON l.LevelID = c.LevelID
                WHERE c.CharacterID = @id", Db.P("@id", characterId));

            if (found.Rows.Count == 0) { ShowChooser("That character doesn't exist."); return; }

            DataRow c = found.Rows[0];
            int levelId = (int)c["LevelID"];
            if (!LevelAccess.IsLevelUnlocked(levelId))
            {
                ShowChooser("That character's level is locked. Pass the previous level's quiz to unlock it.");
                return;
            }

            string symbol = (string)c["Symbol"];
            bool isKanji = (string)c["CharType"] == "Kanji";
            Page.Title = "Write " + symbol;

            litSymbol.Text = Server.HtmlEncode(symbol);
            litTypeLevel.Text = Server.HtmlEncode($"{c["CharType"]} · {c["LevelName"]} · {c["StrokeCount"]} strokes");
            litMeaning.Text = isKanji ? Server.HtmlEncode(Convert.ToString(c["Meaning"])) : "Sound: " + Server.HtmlEncode((string)c["Romaji"]);
            litReadings.Text = isKanji ? ReadingsHtml(c) : "";

            // What "Hear it" says: kana say themselves; kanji say their first kun'yomi, else on'yomi
            string reading = symbol;
            if (isKanji)
            {
                string readings = c["Kunyomi"] != DBNull.Value ? (string)c["Kunyomi"] : Convert.ToString(c["Onyomi"]);
                reading = readings.Split('、')[0].Trim();
            }

            ShowExample(characterId, symbol);
            SetNeighbour(lnkPrevious, levelId, (int)c["SortOrder"], "<", "DESC");
            SetNeighbour(lnkNext, levelId, (int)c["SortOrder"], ">", "ASC");

            litScriptData.Text = "<script>var writing = { symbol: \"" + HttpUtility.JavaScriptStringEncode(symbol) +
                                 "\", reading: \"" + HttpUtility.JavaScriptStringEncode(reading) + "\" };</script>";
            mvWriting.ActiveViewIndex = 1;
        }

        private string ReadingsHtml(DataRow c)
        {
            string html = "";
            if (c["Onyomi"] != DBNull.Value)
                html += $"On'yomi: <span lang=\"ja\">{Server.HtmlEncode((string)c["Onyomi"])}</span> ({Server.HtmlEncode(Convert.ToString(c["OnyomiRomaji"]))})<br />";
            if (c["Kunyomi"] != DBNull.Value)
                html += $"Kun'yomi: <span lang=\"ja\">{Server.HtmlEncode((string)c["Kunyomi"])}</span> ({Server.HtmlEncode(Convert.ToString(c["KunyomiRomaji"]))})";
            return html;
        }

        // First example word, with this character highlighted
        private void ShowExample(int characterId, string symbol)
        {
            DataTable example = Db.Query(@"
                SELECT TOP 1 Word, Reading, Meaning FROM CharacterExamples
                WHERE CharacterID = @id ORDER BY SortOrder", Db.P("@id", characterId));

            if (example.Rows.Count == 0) { pnlExample.Visible = false; return; }

            DataRow ex = example.Rows[0];
            string wordHtml = Server.HtmlEncode((string)ex["Word"])
                .Replace(Server.HtmlEncode(symbol), "<span class=\"text-primary fw-bold\">" + Server.HtmlEncode(symbol) + "</span>");
            litExampleWord.Text = wordHtml;
            litExampleMeaning.Text = Server.HtmlEncode($"{ex["Reading"]} · {ex["Meaning"]}");
        }

        // Previous / next character in the same level
        private void SetNeighbour(System.Web.UI.WebControls.HyperLink link, int levelId, int sortOrder, string comparison, string direction)
        {
            object id = Db.Scalar(
                $"SELECT TOP 1 CharacterID FROM Characters WHERE LevelID = @levelId AND SortOrder {comparison} @sortOrder ORDER BY SortOrder {direction}",
                Db.P("@levelId", levelId), Db.P("@sortOrder", sortOrder));

            link.Visible = id != null;
            if (id != null) link.NavigateUrl = "~/Member/Writing?id=" + id;
        }
    }
}