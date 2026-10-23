<%@ Page Title="My Decks" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Decks.aspx.cs" Inherits="NihonCloud.Member.Decks" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container mt-4">
        <a runat="server" href="~/Member/Flashcards" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Back to flash cards</a>
        <h2>My Custom Decks</h2>
        <p class="text-muted">Create and manage your personalized flashcard collections.</p>

        <!-- Create Deck Form -->
        <div class="card p-3 mb-4 bg-light">
            <h5 class="mb-3">Create a New Deck</h5>
            <div class="row g-3">
                <div class="col-md-4">
                    <asp:TextBox ID="txtDeckName" runat="server" CssClass="form-control" Placeholder="Deck Name (e.g., Hard Kanji)"></asp:TextBox>
                </div>
                <div class="col-md-2">
                    <asp:Button ID="btnCreateDeck" runat="server" CssClass="btn btn-primary w-100" Text="Create Deck" OnClick="btnCreateDeck_Click" />
                </div>
            </div>
            <asp:Label ID="lblMessage" runat="server" CssClass="text-danger mt-2 d-block" Visible="false"></asp:Label>
        </div>

        <!-- List of User Decks -->
        <div class="row">
            <asp:Repeater ID="rptDecks" runat="server">
                <ItemTemplate>
                    <div class="col-md-4 mb-3">
                        <div class="card shadow-sm">
                            <div class="card-body">
                                <h5 class="card-title fw-bold"><%# Eval("DeckName") %></h5>
                                <p class="text-muted small">Created: <%# Eval("CreatedAt", "{0:yyyy-MM-dd}") %></p>
                                <a href='<%# "DeckDetail.aspx?id=" + Eval("DeckID") %>' class="btn btn-outline-primary btn-sm">View Deck</a>
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </div>
</asp:Content>