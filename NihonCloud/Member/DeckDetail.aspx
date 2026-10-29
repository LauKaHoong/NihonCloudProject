<%@ Page Title="Deck" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="DeckDetail.aspx.cs" Inherits="NihonCloud.Member.DeckDetail" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <a runat="server" href="~/Member/Decks" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Back to my decks</a>
    <div class="nc-page-head">
        <h1 class="nc-wrap"><asp:Literal ID="litDeckName" runat="server" /></h1>
        <p>Add or remove the characters in this deck.</p>
    </div>

    <%-- add a character --%>
    <asp:Panel runat="server" CssClass="nc-panel nc-panel-tint mb-4" DefaultButton="btnAddCharacter">
        <h2 class="h6 mb-3">Add characters to this deck</h2>
        <div class="row g-2">
            <div class="col-md-6">
                <asp:Label runat="server" AssociatedControlID="ddlAvailableCharacters" CssClass="visually-hidden" Text="Character to add" />
                <asp:DropDownList ID="ddlAvailableCharacters" runat="server" CssClass="form-select" lang="ja"></asp:DropDownList>
            </div>
            <div class="col-auto">
                <asp:Button ID="btnAddCharacter" runat="server" CssClass="btn btn-primary" Text="Add character" OnClick="btnAddCharacter_Click" />
            </div>
        </div>
        <asp:Label ID="lblMessage" runat="server" CssClass="text-danger small mt-2 d-block" Visible="false" EnableViewState="false"></asp:Label>
    </asp:Panel>

    <%-- characters already in the deck --%>
    <h2 class="h5 mb-3">Characters in this deck</h2>
    <asp:Panel ID="pnlEmpty" runat="server" CssClass="text-muted mb-4" Visible="false">
        No characters yet. Add some above.
    </asp:Panel>
    <div class="nc-card-grid">
        <asp:Repeater ID="rptDeckCharacters" runat="server">
            <ItemTemplate>
                <div class="nc-tile nc-card-tile">
                    <span class="nc-tile-glyph" lang="ja"><%#: Eval("Symbol") %></span>
                    <span class="nc-tile-sub"><%#: Eval("Romaji") %><%# Eval("Meaning") == DBNull.Value ? "" : " · " + Server.HtmlEncode((string)Eval("Meaning")) %></span>
                    <span class="badge nc-badge-soft my-2"><%#: Eval("LevelName") %></span>
                    <asp:Button ID="btnRemove" runat="server" CssClass="btn btn-outline-danger btn-sm" Text="Remove"
                        CommandArgument='<%# Eval("CharacterID") %>' OnClick="btnRemove_Click"
                        OnClientClick="return confirm('Remove this character from the deck?');" />
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <%-- rename or delete the deck --%>
    <asp:Panel runat="server" CssClass="nc-panel mt-4" DefaultButton="btnRename">
        <h2 class="h6 mb-3">Deck settings</h2>
        <div class="row g-2 align-items-start">
            <div class="col-md-6">
                <asp:Label runat="server" AssociatedControlID="txtNewName" CssClass="visually-hidden" Text="Deck name" />
                <asp:TextBox ID="txtNewName" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" MaxLength="100" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtNewName" ValidationGroup="rename"
                    ErrorMessage="Please enter a deck name." CssClass="text-danger small" Display="Dynamic" />
            </div>
            <div class="col-auto">
                <asp:Button ID="btnRename" runat="server" CssClass="btn btn-outline-primary" Text="Rename"
                    ValidationGroup="rename" OnClick="btnRename_Click" />
            </div>
            <div class="col-auto ms-md-auto">
                <asp:Button ID="btnDeleteDeck" runat="server" CssClass="btn btn-outline-danger" Text="Delete deck"
                    CausesValidation="false" OnClick="btnDeleteDeck_Click"
                    OnClientClick="return confirm('Delete this deck? The characters stay in the library.');" />
            </div>
        </div>
        <asp:Label ID="lblRenameMessage" runat="server" CssClass="text-danger small mt-2 d-block" Visible="false" EnableViewState="false"></asp:Label>
    </asp:Panel>
</asp:Content>
