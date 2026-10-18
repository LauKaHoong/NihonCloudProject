using System;
using System.Data;
using System.Web.UI.WebControls;

namespace NihonCloud.Member
{
    public partial class Flashcards : MemberPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            LoadFilters();
            LoadFlashcards();
        }

        private void LoadFilters()
        {
            // 1. Load Levels Dropdown
            DataTable levels = Db.Query(@"
                SELECT DISTINCT l.LevelID, l.LevelName 
                FROM Levels l
                WHERE l.LevelID <= (SELECT CurrentLevelID FROM Users WHERE UserID = @userId)
                ORDER BY l.LevelID",
                Db.P("@userId", CurrentUser.UserId));

            ddlLevelFilter.DataSource = levels;
            ddlLevelFilter.DataTextField = "LevelName";
            ddlLevelFilter.DataValueField = "LevelID";
            ddlLevelFilter.DataBind();
            ddlLevelFilter.Items.Insert(0, new ListItem("All Unlocked Levels", "0"));

            // 2. Load Custom Decks Dropdown
            DataTable decks = Db.Query(
                "SELECT DeckID, DeckName FROM CustomDecks WHERE UserID = @userId ORDER BY DeckName",
                Db.P("@userId", CurrentUser.UserId));

            ddlDeckFilter.DataSource = decks;
            ddlDeckFilter.DataTextField = "DeckName";
            ddlDeckFilter.DataValueField = "DeckID";
            ddlDeckFilter.DataBind();
            ddlDeckFilter.Items.Insert(0, new ListItem("-- All Decks / Levels --", "0"));
        }

        protected void ddlFilter_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadFlashcards();
        }

        private void LoadFlashcards()
        {
            int selectedLevelId = 0;
            int.TryParse(ddlLevelFilter.SelectedValue, out selectedLevelId);

            int selectedDeckId = 0;
            int.TryParse(ddlDeckFilter.SelectedValue, out selectedDeckId);

            string query = @"
                SELECT c.CharacterID, c.Symbol, c.Meaning, c.Romaji, c.CharType, l.LevelName, l.LevelID
                FROM Characters c
                JOIN Levels l ON l.LevelID = c.LevelID ";

            if (selectedDeckId > 0)
            {
                query += " JOIN CustomDeckItems di ON di.CharacterID = c.CharacterID WHERE di.DeckID = @deckId ";
            }
            else
            {
                query += " WHERE c.LevelID <= (SELECT CurrentLevelID FROM Users WHERE UserID = @userId) ";
            }

            if (selectedLevelId > 0)
            {
                query += " AND c.LevelID = @levelId ";
            }

            query += " ORDER BY c.LevelID, c.CharacterID";

            DataTable availableCharacters;
            if (selectedDeckId > 0 && selectedLevelId > 0)
            {
                availableCharacters = Db.Query(query, Db.P("@deckId", selectedDeckId), Db.P("@levelId", selectedLevelId));
            }
            else if (selectedDeckId > 0)
            {
                availableCharacters = Db.Query(query, Db.P("@deckId", selectedDeckId));
            }
            else if (selectedLevelId > 0)
            {
                availableCharacters = Db.Query(query, Db.P("@userId", CurrentUser.UserId), Db.P("@levelId", selectedLevelId));
            }
            else
            {
                availableCharacters = Db.Query(query, Db.P("@userId", CurrentUser.UserId));
            }

            rptFlashcards.DataSource = availableCharacters;
            rptFlashcards.DataBind();
        }
    }
}