using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Data;

namespace NihonCloud.Member
{
    public partial class Decks : MemberPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;
            LoadUserDecks();
        }

        private void LoadUserDecks()
        {
            DataTable decks = Db.Query(
                "SELECT DeckID, DeckName, CreatedAt FROM CustomDecks WHERE UserID = @userId ORDER BY CreatedAt DESC",
                Db.P("@userId", CurrentUser.UserId));

            rptDecks.DataSource = decks;
            rptDecks.DataBind();
        }

        protected void btnCreateDeck_Click(object sender, EventArgs e)
        {
            string deckName = txtDeckName.Text.Trim();
            if (string.IsNullOrEmpty(deckName))
            {
                lblMessage.Text = "Please enter a deck name.";
                lblMessage.Visible = true;
                return;
            }

            Db.Execute(
                "INSERT INTO CustomDecks (UserID, DeckName) VALUES (@userId, @deckName)",
                Db.P("@userId", CurrentUser.UserId),
                Db.P("@deckName", deckName));

            txtDeckName.Text = "";
            lblMessage.Visible = false;
            LoadUserDecks();
        }
    }
}