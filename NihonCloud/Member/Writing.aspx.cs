using System;
using System.Collections.Generic;
using System.Data;
using System.Web;

namespace NihonCloud.Member
{
    // Writing practice: watch the stroke order, then write the character three times.
    // Characters are picked in the Library, so without a character this page sends you there.
    public partial class Writing : MemberPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            int characterId;
            if (int.TryParse(Request.QueryString["id"], out characterId))
                ShowPractice(characterId);
            else
                Response.Redirect("~/Member/Library");
        }

        private void ShowPractice(int characterId)
        {
            DataTable found = Db.Query(@"
                SELECT c.CharacterID, c.LevelID, c.CharType, c.Symbol, c.Romaji, c.Meaning,
                       c.Kunyomi, c.KunyomiRomaji, c.Onyomi, c.OnyomiRomaji, c.StrokeCount, c.SortOrder, c.AudioPath,
                       l.LevelName
                FROM Characters c JOIN Levels l ON l.LevelID = c.LevelID
                WHERE c.CharacterID = @id", Db.P("@id", characterId));

            DataRow c = found.Rows.Count == 0 ? null : found.Rows[0];
            if (c == null) { Response.Redirect("~/Member/Library"); return; }
            int levelId = (int)c["LevelID"];
            lnkBack.NavigateUrl = "~/Member/Library?level=" + levelId;

            string symbol = (string)c["Symbol"];
            bool isKanji = (string)c["CharType"] == "Kanji";
            Page.Title = "Write " + symbol;

            litSymbol.Text = Server.HtmlEncode(symbol);
            // The level name already says the type ("Hiragana", "Kanji Grade 1")
            int strokes = Convert.ToInt32(c["StrokeCount"]);
            litTypeLevel.Text = Server.HtmlEncode($"{c["LevelName"]} · {strokes} {(strokes == 1 ? "stroke" : "strokes")}");
            litMeaning.Text = isKanji ? Server.HtmlEncode(Convert.ToString(c["Meaning"])) : "Sound: " + Server.HtmlEncode((string)c["Romaji"]);
            ShowReadings(c, isKanji);

            // What "Hear it" says: kana say themselves; kanji say their first kun'yomi, else on'yomi
            string reading = symbol;
            if (isKanji)
            {
                string readings = c["Kunyomi"] != DBNull.Value ? (string)c["Kunyomi"] : Convert.ToString(c["Onyomi"]);
                reading = readings.Split('、')[0].Trim();
            }

            string audioUrl = AudioFile.UrlOrNull(c["AudioPath"]);   // null for kana, or when the mp3 is not on this copy of the site

            ShowExamples(characterId, symbol);
            SetNeighbour(lnkPrevious, levelId, (int)c["SortOrder"], "<", "DESC");
            SetNeighbour(lnkNext, levelId, (int)c["SortOrder"], ">", "ASC");
            lnkForum.NavigateUrl = "~/Member/Forum?character=" + characterId;

            // id and saveUrl: where writing-practice.js saves a finished practice (WritingProgress.ashx)
            litScriptData.Text = "<script>var writing = { id: " + characterId +
                                 ", saveUrl: \"" + HttpUtility.JavaScriptStringEncode(ResolveUrl("~/Member/WritingProgress.ashx")) +
                                 "\", symbol: \"" + HttpUtility.JavaScriptStringEncode(symbol) +
                                 "\", reading: \"" + HttpUtility.JavaScriptStringEncode(reading) +
                                 "\", audio: " + (audioUrl == null ? "null" : "\"" + HttpUtility.JavaScriptStringEncode(audioUrl) + "\"") + " };</script>";
        }

        // Kanji show their readings; kana have none
        private void ShowReadings(DataRow c, bool isKanji)
        {
            phOnyomi.Visible = isKanji && c["Onyomi"] != DBNull.Value;
            phKunyomi.Visible = isKanji && c["Kunyomi"] != DBNull.Value;
            litOnyomi.Text = Convert.ToString(c["Onyomi"]);
            litOnyomiRomaji.Text = Convert.ToString(c["OnyomiRomaji"]);
            litKunyomi.Text = Convert.ToString(c["Kunyomi"]);
            litKunyomiRomaji.Text = Convert.ToString(c["KunyomiRomaji"]);
        }

        // Up to five example words, this character highlighted, each with a speaker button.
        // The button plays the recording when the file exists, otherwise the browser says the reading.
        private void ShowExamples(int characterId, string symbol)
        {
            DataTable examples = Db.Query(@"
                SELECT TOP 5 Word, Reading, Meaning, AudioPath FROM CharacterExamples
                WHERE CharacterID = @id ORDER BY SortOrder", Db.P("@id", characterId));

            if (examples.Rows.Count == 0) { pnlExample.Visible = false; return; }

            highlightSymbol = symbol;
            var words = new List<object>();
            foreach (DataRow ex in examples.Rows)
            {
                string word = (string)ex["Word"];
                string reading = ex["Reading"] == DBNull.Value ? "" : (string)ex["Reading"];
                words.Add(new
                {
                    Word = word,
                    Detail = reading.Length > 0 ? reading + " \u00B7 " + ex["Meaning"] : Convert.ToString(ex["Meaning"]),
                    Audio = AudioFile.UrlOrNull(ex["AudioPath"]),
                    Say = reading.Length > 0 ? reading : word
                });
            }
            rptExamples.DataSource = words;
            rptExamples.DataBind();
        }

        private string highlightSymbol;

        // An example word, encoded, with this page's character in bold
        protected string Highlight(object word)
        {
            string encodedSymbol = Server.HtmlEncode(highlightSymbol);
            return Server.HtmlEncode(Convert.ToString(word))
                .Replace(encodedSymbol, "<span class=\"text-primary fw-bold\">" + encodedSymbol + "</span>");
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