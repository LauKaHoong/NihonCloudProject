using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI.WebControls;

namespace NihonCloud.Member
{
    // Flashcards: characters filtered by search, level, the member's progress and one of their decks.
    // Every filter can be combined (a deck, only its characters the member got wrong, and so on).
    public partial class Flashcards : MemberPage
    {
        // "My progress" choices, as SQL on CharacterMastery m (LEFT JOINed, so m.CharacterID is NULL when never seen).
        // The same rules as the dashboard (vw_UserLevelProgress).
        private const string SeenSql = "(m.QuizSeen > 0 OR m.WritingAttempts > 0 OR m.LastReviewedAt IS NOT NULL)";
        private static readonly Dictionary<string, string> ProgressSql = new Dictionary<string, string>
        {
            { "new", "(m.CharacterID IS NULL OR NOT " + SeenSql + ")" },
            { "weak", "m.LastQuizCorrect = 0" },
            { "learning", SeenSql + " AND (m.LastQuizCorrect IS NULL OR (m.LastQuizCorrect = 1 AND m.QuizCorrect < 3 AND m.WrittenFromMemory = 0))" },
            { "mastered", "m.LastQuizCorrect = 1 AND (m.QuizCorrect >= 3 OR m.WrittenFromMemory = 1)" },
        };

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
            ddlLevelFilter.Items.Insert(0, new ListItem("All levels", "0"));
            SelectFirstLevel();

            ddlDeckFilter.DataSource = Db.Query(
                "SELECT DeckID, DeckName FROM CustomDecks WHERE UserID = @userId ORDER BY DeckName",
                Db.P("@userId", CurrentUser.UserId));
            ddlDeckFilter.DataTextField = "DeckName";
            ddlDeckFilter.DataValueField = "DeckID";
            ddlDeckFilter.DataBind();
            ddlDeckFilter.Items.Insert(0, new ListItem("No deck", "0"));
        }

        // Start on the first level rather than every character at once
        private void SelectFirstLevel()
        {
            ddlLevelFilter.SelectedIndex = ddlLevelFilter.Items.Count > 1 ? 1 : 0;
        }

        protected void ddlFilter_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadFlashcards();
        }

        // Picking a deck shows the whole deck, whatever level its characters are from
        protected void ddlDeckFilter_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (ddlDeckFilter.SelectedValue != "0") ddlLevelFilter.SelectedValue = "0";
            else BackToFirstLevelIfNothingNarrows();
            LoadFlashcards();
        }

        // A search looks through every level; the other filters still apply
        protected void btnSearch_Click(object sender, EventArgs e)
        {
            if (txtSearch.Text.Trim().Length > 0) ddlLevelFilter.SelectedValue = "0";
            else BackToFirstLevelIfNothingNarrows();
            LoadFlashcards();
        }

        // Leaving a deck or a search shouldn't drop the member into every character at once
        private void BackToFirstLevelIfNothingNarrows()
        {
            if (ddlLevelFilter.SelectedValue == "0" && ddlDeckFilter.SelectedValue == "0" && txtSearch.Text.Trim().Length == 0)
                SelectFirstLevel();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            rblProgress.SelectedValue = "";
            ddlDeckFilter.SelectedValue = "0";
            SelectFirstLevel();
            LoadFlashcards();
        }

        private void LoadFlashcards()
        {
            int levelId, deckId;
            int.TryParse(ddlLevelFilter.SelectedValue, out levelId);
            int.TryParse(ddlDeckFilter.SelectedValue, out deckId);

            string search = txtSearch.Text.Trim();
            if (search.Length > 30) search = search.Substring(0, 30);
            string like = "%" + search.Replace("[", "[[]").Replace("%", "[%]").Replace("_", "[_]") + "%";

            // Only fixed text goes into the SQL; every value is a parameter
            string progress;
            ProgressSql.TryGetValue(rblProgress.SelectedValue, out progress);

            // 0 = no filter. A deck must be the member's own.
            // Search: the exact character (as plain code points, so あ and ア stay different), or romaji, readings or meaning.
            DataTable cards = Db.Query(@"
                SELECT c.CharacterID, c.Symbol, c.Meaning, c.Romaji, c.CharType, l.LevelName, l.LevelID,
                       CASE WHEN " + ProgressSql["new"] + @" THEN 'new'
                            WHEN " + ProgressSql["weak"] + @" THEN 'weak'
                            WHEN " + ProgressSql["mastered"] + @" THEN 'mastered'
                            ELSE 'learning' END AS Progress
                FROM Characters c
                JOIN Levels l ON l.LevelID = c.LevelID
                LEFT JOIN CharacterMastery m ON m.CharacterID = c.CharacterID AND m.UserID = @userId
                WHERE " + LevelAccess.UnlockedRule + @"
                  AND (@levelId = 0 OR c.LevelID = @levelId)
                  AND (@deckId = 0 OR c.CharacterID IN (SELECT di.CharacterID
                                                        FROM CustomDeckItems di JOIN CustomDecks d ON d.DeckID = di.DeckID
                                                        WHERE di.DeckID = @deckId AND d.UserID = @userId))
                  AND (@search = N'' OR c.Symbol = @search COLLATE Latin1_General_100_BIN2
                       OR c.Romaji LIKE @like OR c.Meaning LIKE @like
                       OR c.KunyomiRomaji LIKE @like OR c.OnyomiRomaji LIKE @like)" +
                (progress == null ? "" : " AND " + progress) + @"
                ORDER BY l.SortOrder, c.SortOrder",
                LevelAccess.Parameters(Db.P("@levelId", levelId), Db.P("@deckId", deckId),
                                       Db.P("@search", search), Db.P("@like", like)));
            ShowLevel = levelId == 0;   // the level name on the front only helps when levels are mixed
            rptFlashcards.DataSource = cards;
            rptFlashcards.DataBind();

            int count = cards.Rows.Count;
            litCount.Text = count == 1 ? "1 card" : count.ToString("N0") + " cards";
            pnlBar.Visible = count > 0;

            bool onlyDeck = deckId != 0 && levelId == 0 && search.Length == 0 && progress == null;
            pnlEmpty.Visible = count == 0;
            litEmpty.Text = onlyDeck
                ? "This deck has no characters yet. <a href=\"" + ResolveUrl("~/Member/DeckDetail?id=" + deckId) + "\">Add some to it</a>."
                : "No characters match these filters. Try another level, or clear the filters.";
        }

        // ---------- card text ----------

        protected bool ShowLevel { get; private set; }

        // Kanji have a meaning; kana only have their sound, so the romaji is the answer
        protected static bool HasMeaning(object meaning, object romaji)
        {
            string m = meaning as string;
            return !string.IsNullOrEmpty(m) && m != Convert.ToString(romaji);
        }

        protected static string Answer(object meaning, object romaji)
        {
            return HasMeaning(meaning, romaji) ? (string)meaning : Convert.ToString(romaji);
        }

        protected static string ProgressLabel(object progress)
        {
            switch (Convert.ToString(progress))
            {
                case "weak": return "Got wrong last time";
                case "learning": return "Still learning";
                case "mastered": return "Mastered";
                default: return "New to me";
            }
        }
    }
}
