using System;
using System.Data;
using System.IO;

namespace NihonCloud.Admin
{
    // Admin: add a character (no id) or edit one (?id=). New characters go to the end of their level.
    // Stroke order needs nothing here: the writing page loads it by the character itself.
    public partial class CharacterEdit : AdminPage
    {
        private const int MaxAudioBytes = 2 * 1024 * 1024;

        private int characterId;              // 0 when adding
        protected string CurrentAudioUrl;     // the saved recording, if the file is on this site

        protected void Page_Load(object sender, EventArgs e)
        {
            int.TryParse(Request.QueryString["id"], out characterId);
            litHeading.Text = characterId == 0 ? "Add character" : "Edit character";
            Title = litHeading.Text;

            if (characterId != 0)
            {
                CurrentAudioUrl = AudioFile.UrlOrNull(
                    Db.Scalar("SELECT AudioPath FROM Characters WHERE CharacterID = @id", Db.P("@id", characterId)));
                phCurrentAudio.Visible = CurrentAudioUrl != null;
            }

            if (IsPostBack) return;

            ddlLevel.DataSource = Db.Query("SELECT LevelID, LevelName FROM Levels ORDER BY SortOrder");
            ddlLevel.DataBind();

            if (characterId != 0) LoadCharacter();
        }

        private void LoadCharacter()
        {
            DataTable found = Db.Query("SELECT * FROM Characters WHERE CharacterID = @id", Db.P("@id", characterId));
            if (found.Rows.Count == 0)
            {
                Response.Redirect("~/Admin/Characters");
                return;
            }

            DataRow c = found.Rows[0];
            ddlLevel.SelectedValue = c["LevelID"].ToString();
            ddlType.SelectedValue = (string)c["CharType"];
            txtSymbol.Text = (string)c["Symbol"];
            txtRomaji.Text = (string)c["Romaji"];
            txtStrokes.Text = c["StrokeCount"].ToString();
            txtMeaning.Text = Convert.ToString(c["Meaning"]);
            txtKunyomi.Text = Convert.ToString(c["Kunyomi"]);
            txtKunyomiRomaji.Text = Convert.ToString(c["KunyomiRomaji"]);
            txtOnyomi.Text = Convert.ToString(c["Onyomi"]);
            txtOnyomiRomaji.Text = Convert.ToString(c["OnyomiRomaji"]);
            chkPreview.Checked = (bool)c["IsPreview"];
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string symbol = txtSymbol.Text.Trim();

            // Checks the validators in the markup can't do
            int taken = Convert.ToInt32(Db.Scalar(
                "SELECT COUNT(*) FROM Characters WHERE Symbol = @symbol AND CharacterID <> @id",
                Db.P("@symbol", symbol), Db.P("@id", characterId)));
            cvSymbolTaken.IsValid = taken == 0;

            if (symbol.Length > 1)
            {
                cvSymbolType.IsValid = false;
                cvSymbolType.ErrorMessage = "Enter one character only.";
            }
            else if (symbol.Length == 1 && ddlType.SelectedValue != "" && !MatchesType(symbol[0], ddlType.SelectedValue))
            {
                cvSymbolType.IsValid = false;
                cvSymbolType.ErrorMessage = "That character is not " + ddlType.SelectedValue.ToLower() + ".";
            }

            cvMeaning.IsValid = ddlType.SelectedValue != "Kanji" || txtMeaning.Text.Trim() != "";

            if (fuAudio.HasFile)
            {
                string error = CheckAudio();
                cvAudio.IsValid = error == null;
                cvAudio.ErrorMessage = error;
            }

            if (!Page.IsValid) return;

            int levelId = Convert.ToInt32(ddlLevel.SelectedValue);
            var values = new[]
            {
                Db.P("@levelId", levelId),
                Db.P("@type", ddlType.SelectedValue),
                Db.P("@symbol", symbol),
                Db.P("@romaji", txtRomaji.Text.Trim()),
                Db.P("@meaning", OrNull(txtMeaning.Text)),
                Db.P("@kun", OrNull(txtKunyomi.Text)),
                Db.P("@kunRomaji", OrNull(txtKunyomiRomaji.Text)),
                Db.P("@on", OrNull(txtOnyomi.Text)),
                Db.P("@onRomaji", OrNull(txtOnyomiRomaji.Text)),
                Db.P("@strokes", Convert.ToInt32(txtStrokes.Text)),
                Db.P("@preview", chkPreview.Checked),
                Db.P("@id", characterId)
            };

            if (characterId == 0)
            {
                characterId = Convert.ToInt32(Db.Scalar(@"
                    INSERT INTO Characters (LevelID, CharType, Symbol, Romaji, Meaning, Kunyomi, KunyomiRomaji,
                                            Onyomi, OnyomiRomaji, StrokeCount, IsPreview, SortOrder)
                    VALUES (@levelId, @type, @symbol, @romaji, @meaning, @kun, @kunRomaji, @on, @onRomaji, @strokes, @preview,
                            (SELECT ISNULL(MAX(SortOrder), 0) + 1 FROM Characters WHERE LevelID = @levelId));
                    SELECT CAST(SCOPE_IDENTITY() AS INT);", values));
            }
            else
            {
                // Moving to another level puts the character at the end of that level
                Db.Execute(@"
                    UPDATE Characters
                       SET SortOrder = CASE WHEN LevelID = @levelId THEN SortOrder
                                            ELSE (SELECT ISNULL(MAX(SortOrder), 0) + 1 FROM Characters WHERE LevelID = @levelId) END,
                           LevelID = @levelId, CharType = @type, Symbol = @symbol, Romaji = @romaji, Meaning = @meaning,
                           Kunyomi = @kun, KunyomiRomaji = @kunRomaji, Onyomi = @on, OnyomiRomaji = @onRomaji,
                           StrokeCount = @strokes, IsPreview = @preview
                     WHERE CharacterID = @id", values);
            }

            // The recording is saved under the character's ID. Old files are kept because
            // example words can share a recording with their character.
            if (fuAudio.HasFile)
            {
                string fileName = "c" + characterId + "_" + DateTime.Now.ToString("yyyyMMddHHmmss") + ".mp3";
                fuAudio.SaveAs(Server.MapPath("~/media/audio/" + fileName));
                Db.Execute("UPDATE Characters SET AudioPath = @path WHERE CharacterID = @id",
                    Db.P("@path", "/media/audio/" + fileName), Db.P("@id", characterId));
            }

            Response.Redirect("~/Admin/Characters?level=" + levelId + "&saved=1");
        }

        // Hiragana, katakana and kanji each have their own Unicode block
        private static bool MatchesType(char c, string type)
        {
            if (type == "Hiragana") return c >= 0x3041 && c <= 0x309F;
            if (type == "Katakana") return c >= 0x30A1 && c <= 0x30FF;
            return (c >= 0x4E00 && c <= 0x9FFF) || (c >= 0x3400 && c <= 0x4DBF);
        }

        // null if the upload is a usable mp3, otherwise the message to show
        private string CheckAudio()
        {
            if (!Path.GetExtension(fuAudio.FileName).Equals(".mp3", StringComparison.OrdinalIgnoreCase))
                return "Audio must be an .mp3 file.";
            if (fuAudio.PostedFile.ContentLength > MaxAudioBytes)
                return "Audio must be 2 MB or smaller.";

            // An mp3 starts with an ID3 tag or an MPEG frame header
            byte[] head = new byte[3];
            Stream stream = fuAudio.PostedFile.InputStream;
            int read = stream.Read(head, 0, 3);
            stream.Position = 0;
            bool id3 = read == 3 && head[0] == 'I' && head[1] == 'D' && head[2] == '3';
            bool frame = read >= 2 && head[0] == 0xFF && (head[1] & 0xE0) == 0xE0;
            return id3 || frame ? null : "That file is not a valid mp3.";
        }

        private static object OrNull(string text)
        {
            text = text.Trim();
            return text == "" ? null : text;
        }
    }
}
