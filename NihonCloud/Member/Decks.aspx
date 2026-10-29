<%@ Page Title="My decks" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Decks.aspx.cs" Inherits="NihonCloud.Member.Decks" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <a runat="server" href="~/Member/Flashcards" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Back to flashcards</a>
    <div class="nc-page-head">
        <h1>My decks</h1>
        <p>Make your own sets of characters to study as flashcards.</p>
    </div>

    <%-- create a deck --%>
    <asp:Panel runat="server" CssClass="nc-panel nc-panel-tint mb-4" DefaultButton="btnCreateDeck">
        <h2 class="h6 mb-3">Create a new deck</h2>
        <div class="row g-2 align-items-start">
            <div class="col-md-6">
                <asp:Label runat="server" AssociatedControlID="txtDeckName" CssClass="visually-hidden" Text="Deck name" />
                <asp:TextBox ID="txtDeckName" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" MaxLength="100" placeholder="Deck name (e.g. Hard kanji)"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtDeckName" ValidationGroup="deck"
                    ErrorMessage="Please enter a deck name." CssClass="text-danger small" Display="Dynamic" />
            </div>
            <div class="col-auto">
                <asp:Button ID="btnCreateDeck" runat="server" CssClass="btn btn-primary" Text="Create deck"
                    ValidationGroup="deck" OnClick="btnCreateDeck_Click" />
            </div>
        </div>
        <asp:Label ID="lblMessage" runat="server" CssClass="text-danger small mt-2 d-block" Visible="false"></asp:Label>
    </asp:Panel>

    <%-- the member's decks --%>
    <asp:Panel ID="pnlEmpty" runat="server" CssClass="text-muted mb-4" Visible="false">
        No decks yet. Create one above.
    </asp:Panel>
    <div class="row g-3">
        <asp:Repeater ID="rptDecks" runat="server">
            <ItemTemplate>
                <div class="col-md-6 col-lg-4">
                    <a class="nc-tile h-100" href='<%# ResolveUrl("~/Member/DeckDetail?id=" + Eval("DeckID")) %>'>
                        <span class="nc-tile-title nc-wrap"><%#: Eval("DeckName") %></span>
                        <span class="nc-tile-sub">Created <%# Eval("CreatedAt", "{0:d MMM yyyy}") %></span>
                        <span class="small fw-bold text-primary mt-2">Open deck &rarr;</span>
                    </a>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>
</asp:Content>
