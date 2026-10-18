using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System;
using System.Data;

namespace NihonCloud.Member
{
    public partial class DeckDetail : MemberPage
    {
        private int deckId;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!int.TryParse(Request.QueryString["id"], out deckId))
            {
                Response.Redirect("Decks.aspx");
                return;
            }

            // Verify the deck belongs to the current user
            DataTable deck = Db.Query(
                "SELECT DeckName FROM CustomDecks WHERE DeckID = @deckId AND UserID = @userId",
                Db.P("@deckId", deckId), Db.P("@userId", CurrentUser.UserId));

            if (deck.Rows.Count == 0)
            {
                Response.Redirect("Decks.aspx");
                return;
            }

            if (!IsPostBack)
            {
                litDeckName.Text = Server.HtmlEncode((string)deck.Rows[0]["DeckName"]);
                LoadDeckCharacters();
                LoadAvailableCharacters();
            }
        }

        private void LoadDeckCharacters()
        {
            DataTable chars = Db.Query(@"
                SELECT c.CharacterID, c.Symbol, c.Romaji, c.Meaning, l.LevelName
                FROM CustomDeckItems di
                JOIN Characters c ON c.CharacterID = di.CharacterID
                JOIN Levels l ON l.LevelID = c.LevelID
                WHERE di.DeckID = @deckId
                ORDER BY c.CharacterID",
                Db.P("@deckId", deckId));

            rptDeckCharacters.DataSource = chars;
            rptDeckCharacters.DataBind();
        }

        private void LoadAvailableCharacters()
        {
            // Only allow adding characters from unlocked levels that aren't already in this deck
            DataTable available = Db.Query(@"
                SELECT c.CharacterID, c.Symbol, c.Romaji, c.Meaning, l.LevelName
                FROM Characters c
                JOIN Levels l ON l.LevelID = c.LevelID
                WHERE c.LevelID <= (SELECT CurrentLevelID FROM Users WHERE UserID = @userId)
                  AND c.CharacterID NOT IN (SELECT CharacterID FROM CustomDeckItems WHERE DeckID = @deckId)
                ORDER BY c.LevelID, c.CharacterID",
                Db.P("@userId", CurrentUser.UserId), Db.P("@deckId", deckId));

            // Format a nice dropdown text like "a (Hiragana)" or symbol + meaning
            available.Columns.Add("DisplayText", typeof(string), "Symbol + ' - ' + Romaji + ' (' + LevelName + ')'");

            ddlAvailableCharacters.DataSource = available;
            ddlAvailableCharacters.DataTextField = "DisplayText";
            ddlAvailableCharacters.DataValueField = "CharacterID";
            ddlAvailableCharacters.DataBind();
        }

        protected void btnAddCharacter_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(ddlAvailableCharacters.SelectedValue))
            {
                lblMessage.Text = "No character selected or available to add.";
                lblMessage.Visible = true;
                return;
            }

            int characterId = Convert.ToInt32(ddlAvailableCharacters.SelectedValue);

            // SAFETY CHECK: Make sure it's not already added (prevents duplicate key errors if button is spammed)
            int existingCount = Convert.ToInt32(Db.Scalar(
                "SELECT COUNT(*) FROM CustomDeckItems WHERE DeckID = @deckId AND CharacterID = @charId",
                Db.P("@deckId", deckId), Db.P("@charId", characterId)));

            if (existingCount == 0)
            {
                Db.Execute(
                    "INSERT INTO CustomDeckItems (DeckID, CharacterID) VALUES (@deckId, @charId)",
                    Db.P("@deckId", deckId), Db.P("@charId", characterId));
            }

            lblMessage.Visible = false;
            LoadDeckCharacters();
            LoadAvailableCharacters();
        }

        protected void btnRemove_Click(object sender, EventArgs e)
        {
            System.Web.UI.WebControls.Button btn = (System.Web.UI.WebControls.Button)sender;
            int characterId = Convert.ToInt32(btn.CommandArgument);

            Db.Execute(
                "DELETE FROM CustomDeckItems WHERE DeckID = @deckId AND CharacterID = @charId",
                Db.P("@deckId", deckId), Db.P("@charId", characterId));

            LoadDeckCharacters();
            LoadAvailableCharacters();
        }
    }
}