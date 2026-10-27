using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;

namespace NihonCloud.Member
{
    // One of the member's decks (?id=): add and remove characters, rename it, or delete it.
    // Only the member's own deck; anything else goes back to the list.
    public partial class DeckDetail : MemberPage
    {
        private int deckId;

        protected void Page_Load(object sender, EventArgs e)
        {
            int.TryParse(Request.QueryString["id"], out deckId);

            object name = Db.Scalar("SELECT DeckName FROM CustomDecks WHERE DeckID = @deckId AND UserID = @userId",
                Db.P("@deckId", deckId), Db.P("@userId", CurrentUser.UserId));
            if (name == null)
            {
                Response.Redirect("~/Member/Decks");
                return;
            }

            Title = (string)name;   // set on every request: the page title isn't kept between postbacks
            if (IsPostBack) return;

            if (Request.QueryString["renamed"] == "1") ShowMessage(lblRenameMessage, "Deck renamed.", false);
            litDeckName.Text = Server.HtmlEncode((string)name);
            txtNewName.Text = (string)name;
            LoadDeckCharacters();
            LoadAvailableCharacters();
        }

        // The labels don't keep view state, so a message shows once and is gone after the next click
        private static void ShowMessage(Label label, string text, bool isError)
        {
            label.Text = text;
            label.CssClass = (isError ? "text-danger" : "text-success") + " small mt-2 d-block";
            label.Visible = true;
        }

        private void LoadDeckCharacters()
        {
            DataTable characters = Db.Query(@"
                SELECT c.CharacterID, c.Symbol, c.Romaji, c.Meaning, l.LevelName
                FROM CustomDeckItems di
                JOIN Characters c ON c.CharacterID = di.CharacterID
                JOIN Levels l ON l.LevelID = c.LevelID
                WHERE di.DeckID = @deckId
                ORDER BY l.SortOrder, c.SortOrder",
                Db.P("@deckId", deckId));

            rptDeckCharacters.DataSource = characters;
            rptDeckCharacters.DataBind();
            pnlEmpty.Visible = characters.Rows.Count == 0;
        }

        // Characters of unlocked levels that aren't in this deck yet
        private void LoadAvailableCharacters()
        {
            ddlAvailableCharacters.DataSource = Db.Query(@"
                SELECT c.CharacterID, c.Symbol + ' - ' + c.Romaji + ' (' + l.LevelName + ')' AS DisplayText
                FROM Characters c
                JOIN Levels l ON l.LevelID = c.LevelID
                WHERE " + LevelAccess.UnlockedRule + @"
                  AND c.CharacterID NOT IN (SELECT CharacterID FROM CustomDeckItems WHERE DeckID = @deckId)
                ORDER BY l.SortOrder, c.SortOrder",
                LevelAccess.Parameters(Db.P("@deckId", deckId)));
            ddlAvailableCharacters.DataTextField = "DisplayText";
            ddlAvailableCharacters.DataValueField = "CharacterID";
            ddlAvailableCharacters.DataBind();
        }

        protected void btnAddCharacter_Click(object sender, EventArgs e)
        {
            int characterId;
            if (!int.TryParse(ddlAvailableCharacters.SelectedValue, out characterId))
            {
                ShowMessage(lblMessage, "No character selected or available to add.", true);
                return;
            }

            // Only an unlocked character, and only once (a double click adds nothing the second time)
            Db.Execute(@"
                INSERT INTO CustomDeckItems (DeckID, CharacterID)
                SELECT @deckId, c.CharacterID
                FROM Characters c JOIN Levels l ON l.LevelID = c.LevelID
                WHERE c.CharacterID = @characterId AND " + LevelAccess.UnlockedRule + @"
                  AND NOT EXISTS (SELECT 1 FROM CustomDeckItems WHERE DeckID = @deckId AND CharacterID = @characterId)",
                LevelAccess.Parameters(Db.P("@deckId", deckId), Db.P("@characterId", characterId)));

            LoadDeckCharacters();
            LoadAvailableCharacters();
        }

        protected void btnRemove_Click(object sender, EventArgs e)
        {
            int characterId = Convert.ToInt32(((Button)sender).CommandArgument);
            Db.Execute("DELETE FROM CustomDeckItems WHERE DeckID = @deckId AND CharacterID = @characterId",
                Db.P("@deckId", deckId), Db.P("@characterId", characterId));

            LoadDeckCharacters();
            LoadAvailableCharacters();
        }

        protected void btnRename_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string name = txtNewName.Text.Trim();
            if (Decks.NameTaken(name, deckId))
            {
                ShowMessage(lblRenameMessage, "You already have a deck called that.", true);
                return;
            }

            try
            {
                Db.Execute("UPDATE CustomDecks SET DeckName = @name WHERE DeckID = @deckId AND UserID = @userId",
                    Db.P("@name", name), Db.P("@deckId", deckId), Db.P("@userId", CurrentUser.UserId));
            }
            catch (SqlException ex) when (ex.Number == 2627 || ex.Number == 2601)
            {
                ShowMessage(lblRenameMessage, "You already have a deck called that.", true);   // made in another tab a moment ago
                return;
            }
            Response.Redirect("~/Member/DeckDetail?id=" + deckId + "&renamed=1");
        }

        protected void btnDeleteDeck_Click(object sender, EventArgs e)
        {
            // Its characters leave the deck with it (cascade); the characters themselves stay
            Db.Execute("DELETE FROM CustomDecks WHERE DeckID = @deckId AND UserID = @userId",
                Db.P("@deckId", deckId), Db.P("@userId", CurrentUser.UserId));
            Response.Redirect("~/Member/Decks?deleted=1");
        }
    }
}
