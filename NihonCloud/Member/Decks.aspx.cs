using System;
using System.Data;
using System.Data.SqlClient;

namespace NihonCloud.Member
{
    // The member's own decks: list them and make a new one. Each deck is opened, renamed
    // and deleted on DeckDetail. A member can't have two decks with the same name.
    public partial class Decks : MemberPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            if (Request.QueryString["deleted"] == "1")
            {
                lblMessage.Text = "Deck deleted.";
                lblMessage.CssClass = "text-success small mt-2 d-block";
                lblMessage.Visible = true;
            }
            LoadUserDecks();
        }

        // Does the member already have a deck with this name (ignoring case)? exceptDeckId: the deck being renamed.
        public static bool NameTaken(string name, int exceptDeckId)
        {
            return Convert.ToInt32(Db.Scalar(
                "SELECT COUNT(*) FROM CustomDecks WHERE UserID = @userId AND DeckName = @name AND DeckID <> @deckId",
                Db.P("@userId", CurrentUser.UserId), Db.P("@name", name), Db.P("@deckId", exceptDeckId))) > 0;
        }

        private void LoadUserDecks()
        {
            DataTable decks = Db.Query(
                "SELECT DeckID, DeckName, CreatedAt FROM CustomDecks WHERE UserID = @userId ORDER BY CreatedAt DESC",
                Db.P("@userId", CurrentUser.UserId));
            rptDecks.DataSource = decks;
            rptDecks.DataBind();
            pnlEmpty.Visible = decks.Rows.Count == 0;
        }

        protected void btnCreateDeck_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string deckName = txtDeckName.Text.Trim();
            if (NameTaken(deckName, 0))
            {
                ShowError("You already have a deck called that.");
                return;
            }

            try
            {
                Db.Execute("INSERT INTO CustomDecks (UserID, DeckName) VALUES (@userId, @deckName)",
                    Db.P("@userId", CurrentUser.UserId), Db.P("@deckName", deckName));
            }
            catch (SqlException ex) when (ex.Number == 2627 || ex.Number == 2601)
            {
                ShowError("You already have a deck called that.");   // made in another tab a moment ago
                return;
            }

            // Post/Redirect/Get: refreshing the page must not make the deck again
            Response.Redirect("~/Member/Decks");
        }

        private void ShowError(string text)
        {
            lblMessage.Text = text;
            lblMessage.CssClass = "text-danger small mt-2 d-block";
            lblMessage.Visible = true;
            LoadUserDecks();
        }
    }
}
