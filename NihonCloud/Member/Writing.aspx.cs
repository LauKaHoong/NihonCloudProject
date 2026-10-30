using System;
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
            if (c == null || !LevelAccess.IsLevelUnlocked((int)c["LevelID"])) { Response.Redirect("~/Member/Library"); return; }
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
            litReadings.Text = isKanji ? ReadingsHtml(c) : "";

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

        private string ReadingsHtml(DataRow c)
        {
            string html = "";
            if (c["Onyomi"] != DBNull.Value)
                html += $"On'yomi: <span lang=\"ja\">{Server.HtmlEncode((string)c["Onyomi"])}</span> ({Server.HtmlEncode(Convert.ToString(c["OnyomiRomaji"]))})<br />";
            if (c["Kunyomi"] != DBNull.Value)
                html += $"Kun'yomi: <span lang=\"ja\">{Server.HtmlEncode((string)c["Kunyomi"])}</span> ({Server.HtmlEncode(Convert.ToString(c["KunyomiRomaji"]))})";
            return html;
        }

        // Up to five example words, this character highlighted, each with a speaker button.
        // The button plays the recording when the file exists, otherwise the browser says the reading.
        private void ShowExamples(int characterId, string symbol)
        {
            DataTable examples = Db.Query(@"
                SELECT TOP 5 Word, Reading, Meaning, AudioPath FROM CharacterExamples
                WHERE CharacterID = @id ORDER BY SortOrder", Db.P("@id", characterId));

            if (examples.Rows.Count == 0) { pnlExample.Visible = false; return; }

            string encodedSymbol = Server.HtmlEncode(symbol);
            var html = new System.Text.StringBuilder();
            foreach (DataRow ex in examples.Rows)
            {
                string word = (string)ex["Word"];
                string reading = ex["Reading"] == DBNull.Value ? "" : (string)ex["Reading"];
                string wordHtml = Server.HtmlEncode(word)
                    .Replace(encodedSymbol, "<span class=\"text-primary fw-bold\">" + encodedSymbol + "</span>");
                string detail = reading.Length > 0 ? reading + " \u00B7 " + ex["Meaning"] : Convert.ToString(ex["Meaning"]);
                string url = AudioFile.UrlOrNull(ex["AudioPath"]);

                html.Append("<li class=\"d-flex align-items-center gap-2 py-2 border-top\">");
                html.Append("<div class=\"flex-grow-1\"><div class=\"fs-4\" lang=\"ja\">" + wordHtml + "</div>");
                html.Append("<div class=\"small\">" + Server.HtmlEncode(detail) + "</div></div>");
                html.Append("<button type=\"button\" class=\"btn btn-outline-primary btn-sm flex-shrink-0\"" +
                            (url != null ? " data-audio=\"" + Server.HtmlEncode(url) + "\"" : "") +
                            " data-say=\"" + Server.HtmlEncode(reading.Length > 0 ? reading : word) + "\"" +
                            " aria-label=\"Hear " + Server.HtmlEncode(word) + "\">" +
                            "<svg viewBox=\"0 0 24 24\" width=\"18\" height=\"18\" aria-hidden=\"true\" focusable=\"false\">" +
                            "<path d=\"M4 9v6h4l5 4V5L8 9H4z\" fill=\"currentColor\"/>" +
                            "<path d=\"M16 8.5a5 5 0 0 1 0 7M18.5 6a8.5 8.5 0 0 1 0 12\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\"/></svg></button>");
                html.Append("</li>");
            }
            litExamples.Text = html.ToString();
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