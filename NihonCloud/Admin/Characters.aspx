<%@ Page Title="Manage characters" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Characters.aspx.cs" Inherits="NihonCloud.Admin.Characters" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-admin">
        <a runat="server" href="~/Admin/Dashboard" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Back to dashboard</a>
        <div class="nc-page-head d-flex flex-wrap justify-content-between align-items-end gap-2">
            <div>
                <h1>Manage characters</h1>
                <p class="mb-0">Add, edit or delete the characters members learn.</p>
            </div>
            <a runat="server" href="~/Admin/CharacterEdit" class="btn btn-primary">Add character</a>
        </div>

        <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-success d-block" Visible="false" EnableViewState="false" />

        <asp:Panel ID="pnlSearch" runat="server" DefaultButton="btnSearch" CssClass="nc-panel nc-panel-tint mb-3">
            <div class="row g-2">
                <div class="col-12 col-md-auto">
                    <asp:Label runat="server" AssociatedControlID="txtSearch" CssClass="visually-hidden"
                        Text="Search by character, romaji or meaning" />
                    <asp:TextBox ID="txtSearch" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" MaxLength="30" Columns="35"
                        placeholder="Character, romaji or meaning" />
                </div>
                <div class="col-12 col-md-auto">
                    <asp:Label runat="server" AssociatedControlID="ddlLevel" CssClass="visually-hidden" Text="Level" />
                    <asp:DropDownList ID="ddlLevel" runat="server" CssClass="form-select"
                        DataTextField="LevelName" DataValueField="LevelID" AppendDataBoundItems="true">
                        <asp:ListItem Value="" Text="All levels" />
                    </asp:DropDownList>
                </div>
                <%-- on a phone the two buttons share the row under the boxes evenly --%>
                <div class="col-12 col-md-auto d-flex gap-2">
                    <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-primary flex-fill flex-md-grow-0"
                        CausesValidation="false" OnClick="btnSearch_Click" />
                    <a runat="server" href="~/Admin/Characters" class="btn btn-outline-secondary flex-fill flex-md-grow-0">Clear</a>
                </div>
            </div>
        </asp:Panel>

        <p class="text-muted"><asp:Literal ID="litCount" runat="server" /></p>

        <asp:Panel ID="pnlTable" runat="server" CssClass="nc-table-wrap mb-4">
            <asp:GridView ID="gvCharacters" runat="server" AutoGenerateColumns="false" CssClass="table table-hover mb-0" GridLines="None"
                AllowPaging="true" PageSize="50" OnPageIndexChanging="gvCharacters_PageIndexChanging"
                OnRowCommand="gvCharacters_RowCommand">
                <PagerStyle CssClass="nc-pager" />
                <Columns>
                    <asp:TemplateField HeaderText="Character">
                        <ItemTemplate><span class="nc-tile-glyph" lang="ja"><%#: Eval("Symbol") %></span></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Romaji">
                        <ItemTemplate>
                            <div class="fw-bold"><%#: Eval("Romaji") %></div>
                            <div class="small text-muted"><%#: Eval("CharType") %></div>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="Meaning" HeaderText="Meaning" NullDisplayText="-" />
                    <asp:BoundField DataField="LevelName" HeaderText="Level" />
                    <asp:BoundField DataField="StrokeCount" HeaderText="Strokes" />
                    <asp:TemplateField HeaderText="Audio">
                        <ItemTemplate>
                            <%# Eval("AudioPath") == DBNull.Value ? "<span class=\"text-muted\">-</span>" : "<span class=\"badge nc-badge-good\">Yes</span>" %>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField>
                        <ItemStyle CssClass="text-end text-nowrap" />
                        <ItemTemplate>
                            <a href='<%# ResolveUrl("~/Admin/CharacterEdit?id=" + Eval("CharacterID")) %>' class="btn btn-outline-secondary btn-sm me-1">Edit</a>
                            <asp:Button runat="server" CommandName="DeleteCharacter" CommandArgument='<%# Eval("CharacterID") %>'
                                Text="Delete" CssClass="btn btn-outline-danger btn-sm" CausesValidation="false"
                                OnClientClick="return confirm('Delete this character? Its example words, quiz questions and all progress on it will be deleted too.');" />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </asp:Panel>
    </div>
</asp:Content>
