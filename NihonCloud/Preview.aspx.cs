using System;
using System.Data;

namespace NihonCloud
{
    // G2: guests see only the characters flagged IsPreview, and can watch their strokes
    // and hear them. Members already have the full library, so they are sent there.
    public partial class Preview : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (CurrentUser.IsLoggedIn) Response.Redirect("~/Member/Library");
            if (IsPostBack) return;

            // Kana show their sound, kanji their meaning
            DataTable preview = Db.Query(@"
                SELECT c.Symbol, c.CharType, c.Kunyomi, c.Onyomi,
                       CASE WHEN c.CharType = 'Kanji' THEN ISNULL(c.Meaning, c.Romaji) ELSE c.Romaji END AS Hint
                FROM Characters c JOIN Levels l ON l.LevelID = c.LevelID
                WHERE c.IsPreview = 1
                ORDER BY l.SortOrder, c.SortOrder");

            // What "Hear it" says: kana say themselves; kanji say their first kun'yomi, else on'yomi
            // (same rule as the writing page)
            preview.Columns.Add("Reading", typeof(string));
            foreach (DataRow row in preview.Rows)
            {
                string reading = (string)row["Symbol"];
                if ((string)row["CharType"] == "Kanji")
                {
                    string readings = row["Kunyomi"] != DBNull.Value ? (string)row["Kunyomi"] : Convert.ToString(row["Onyomi"]);
                    if (!string.IsNullOrWhiteSpace(readings)) reading = readings.Split('、')[0].Trim();
                }
                row["Reading"] = reading;
            }

            rptKana.DataSource = new DataView(preview) { RowFilter = "CharType <> 'Kanji'" };
            rptKana.DataBind();
            rptKanji.DataSource = new DataView(preview) { RowFilter = "CharType = 'Kanji'" };
            rptKanji.DataBind();

            // "+1,078 more characters": everything that is not in the preview
            int more = Convert.ToInt32(Db.Scalar("SELECT COUNT(*) FROM Characters WHERE IsPreview = 0"));
            litMore.Text = "+" + more.ToString("N0");

            litScripts.Text =
                "<script src=\"https://cdn.jsdelivr.net/npm/hanzi-writer@3.7.3/dist/hanzi-writer.min.js\"></script>\n" +
                "<script src=\"" + ResolveUrl("~/Scripts/nihon-stroke.js") + "\"></script>\n" +
                "<script src=\"" + ResolveUrl("~/Scripts/home-demo.js") + "\"></script>";
        }
    }
}