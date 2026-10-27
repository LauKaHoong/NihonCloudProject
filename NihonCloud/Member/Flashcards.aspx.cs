using System;
using System.Data;
using System.Web.UI.WebControls;

namespace NihonCloud.Member
{
    // Flashcards: every character of the member's unlocked levels, or the characters of one of their decks.
    // Both filters can be used together (a deck, only its characters from one level).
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
            ddlLevelFilter.DataSource = LevelAccess.UnlockedLevels();
            ddlLevelFilter.DataTextField = "LevelName";
            ddlLevelFilter.DataValueField = "LevelID";
            ddlLevelFilter.DataBind();
            ddlLevelFilter.Items.Insert(0, new ListItem("All Unlocked Levels", "0"));

            ddlDeckFilter.DataSource = Db.Query(
                "SELECT DeckID, DeckName FROM CustomDecks WHERE UserID = @userId ORDER BY DeckName",
                Db.P("@userId", CurrentUser.UserId));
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
            int levelId, deckId;
            int.TryParse(ddlLevelFilter.SelectedValue, out levelId);
            int.TryParse(ddlDeckFilter.SelectedValue, out deckId);

            // 0 = no filter. A deck must be the member's own; locked levels never show, even from a deck.
            DataTable cards = Db.Query(@"
                SELECT c.CharacterID, c.Symbol, c.Meaning, c.Romaji, c.CharType, l.LevelName, l.LevelID
                FROM Characters c
                JOIN Levels l ON l.LevelID = c.LevelID
                WHERE " + LevelAccess.UnlockedRule + @"
                  AND (@levelId = 0 OR c.LevelID = @levelId)
                  AND (@deckId = 0 OR c.CharacterID IN (SELECT di.CharacterID
                                                        FROM CustomDeckItems di JOIN CustomDecks d ON d.DeckID = di.DeckID
                                                        WHERE di.DeckID = @deckId AND d.UserID = @userId))
                ORDER BY l.SortOrder, c.SortOrder",
                LevelAccess.Parameters(Db.P("@levelId", levelId), Db.P("@deckId", deckId)));
            rptFlashcards.DataSource = cards;
            rptFlashcards.DataBind();

            lblEmpty.Visible = cards.Rows.Count == 0;
            lblEmpty.Text = deckId != 0 && levelId == 0
                ? "This deck has no characters yet. <a href=\"" + ResolveUrl("~/Member/DeckDetail?id=" + deckId) + "\">Add some to it</a>."
                : "No characters match these filters.";
        }
    }
}
