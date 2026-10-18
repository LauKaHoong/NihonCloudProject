<%@ Page Title="Deck Detail" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="DeckDetail.aspx.cs" Inherits="NihonCloud.Member.DeckDetail" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container mt-4">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <div>
                <h2><asp:Literal ID="litDeckName" runat="server" /></h2>
                <p class="text-muted">Manage characters inside this custom flashcard deck.</p>
            </div>
            <asp:HyperLink runat="server" NavigateUrl="~/Member/Decks" CssClass="btn btn-outline-secondary btn-sm">&larr; Back to My Decks</asp:HyperLink>
        </div>

        <!-- Add Character Section -->
        <div class="card p-3 mb-4 bg-light">
            <h5 class="mb-3">Add Characters to Deck</h5>
            <div class="row g-3">
                <div class="col-md-6">
                    <asp:DropDownList ID="ddlAvailableCharacters" runat="server" CssClass="form-select"></asp:DropDownList>
                </div>
                <div class="col-md-2">
                    <asp:Button ID="btnAddCharacter" runat="server" CssClass="btn btn-success w-100" Text="Add Character" OnClick="btnAddCharacter_Click" />
                </div>
            </div>
            <asp:Label ID="lblMessage" runat="server" CssClass="text-danger mt-2 d-block" Visible="false"></asp:Label>
        </div>

        <!-- Characters currently in this deck -->
        <h4 class="mb-3">Characters in this Deck</h4>
        <div class="row">
            <asp:Repeater ID="rptDeckCharacters" runat="server">
                <ItemTemplate>
                    <div class="col-md-3 mb-3">
                        <div class="card shadow-sm p-3 text-center">
                            <h1 class="display-4 fw-bold mb-1"><%# Eval("Symbol") %></h1>
                            <p class="text-muted mb-1"><%# Eval("Romaji") %> - <%# Eval("Meaning") %></p>
                            <span class="badge bg-secondary mb-2"><%# Eval("LevelName") %></span>
                            <asp:Button ID="btnRemove" runat="server" CssClass="btn btn-outline-danger btn-sm" Text="Remove" CommandArgument='<%# Eval("CharacterID") %>' OnClick="btnRemove_Click" />
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </div>
</asp:Content>