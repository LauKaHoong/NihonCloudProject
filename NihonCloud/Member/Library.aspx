<%@ Page Title="Library" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Library.aspx.cs" Inherits="NihonCloud.Member.Library" %>
<%@ Register Src="~/Controls/Pager.ascx" TagPrefix="nc" TagName="Pager" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-page-head">
        <h1>Library</h1>
        <p>Pick a character to watch its stroke order, hear it and practice writing it. Choose a level or search to find more.</p>
    </div>

    <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-warning d-block" Visible="false" />

    <%-- "All levels", then every level; the one on screen is marked.
         On a phone the marked one moves to the front, with an x that goes back to all levels. --%>
    <ul class="nav nav-pills nc-filter-pills mb-3 flex-wrap gap-1">
        <asp:Repeater ID="rptLevels" runat="server">
            <ItemTemplate>
                <li class='<%# (bool)Eval("Active") ? "nav-item is-active" : "nav-item" %>'>
                    <a class='<%# (bool)Eval("Active") ? "nav-link active" : "nav-link" %>'
                       aria-current='<%# (bool)Eval("Active") ? "page" : "false" %>' href='<%#: Eval("Url") %>'><%#: Eval("Text") %></a>
                    <asp:HyperLink runat="server" CssClass="nc-pill-clear" NavigateUrl='<%# Eval("ClearUrl") %>'
                        Visible='<%# Eval("ClearUrl") != null %>' ToolTip="Show all levels"><svg viewBox="0 0 10 10" width="10" height="10" aria-hidden="true" focusable="false"><path d="M1.5 1.5l7 7M8.5 1.5l-7 7" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/></svg><span class="visually-hidden">Clear the <%#: Eval("Text") %> filter</span></asp:HyperLink>
                </li>
            </ItemTemplate>
        </asp:Repeater>
    </ul>

    <asp:Panel ID="pnlSearch" runat="server" DefaultButton="btnSearch" CssClass="row g-2 mb-3">
        <div class="col-12 col-md-6">
            <asp:Label runat="server" AssociatedControlID="txtSearch" CssClass="visually-hidden"
                Text="Search by character, romaji or meaning" />
            <asp:TextBox ID="txtSearch" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" MaxLength="30"
                placeholder="Search by character, romaji or meaning" />
        </div>
        <%-- on a phone the two buttons share the row under the box evenly --%>
        <div class="col-12 col-md-auto d-flex gap-2">
            <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-primary flex-fill flex-md-grow-0"
                CausesValidation="false" OnClick="btnSearch_Click" />
            <asp:HyperLink ID="lnkClear" runat="server" CssClass="btn btn-outline-secondary flex-fill flex-md-grow-0">Clear</asp:HyperLink>
        </div>
    </asp:Panel>

    <p class="text-muted"><asp:Literal ID="litCount" runat="server" /></p>

    <div class="nc-card-grid">
        <asp:Repeater ID="rptChars" runat="server">
            <ItemTemplate>
                <%# LevelHeading(Eval("LevelName")) %>
                <a href='<%# CharacterLink(Eval("CharacterID")) %>' class="nc-tile nc-card-tile">
                    <span class="nc-tile-glyph" lang="ja"><%#: Eval("Symbol") %></span>
                    <span class="nc-tile-sub"><%#: Eval("Hint") %></span>
                </a>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <nav aria-label="Library pages" class="mt-4">
        <ul class="pagination">
            <nc:Pager ID="pager" runat="server" />
        </ul>
    </nav>

    <script src='<%= ResolveUrl("~/Scripts/nihon-filters.js") %>'></script>
</asp:Content>


