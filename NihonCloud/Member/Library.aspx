<%@ Page Title="Library" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Library.aspx.cs" Inherits="NihonCloud.Member.Library" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <h2>Character library</h2>

    <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-warning d-block" Visible="false" />

    <%-- Level pills: built in the code-behind, locked levels are greyed out --%>
    <ul class="nav nav-pills mb-3 flex-wrap">
        <asp:Literal ID="litLevels" runat="server" />
    </ul>

    <asp:Panel ID="pnlSearch" runat="server" DefaultButton="btnSearch" CssClass="row g-2 mb-3">
        <div class="col-12 col-md-6">
            <asp:Label runat="server" AssociatedControlID="txtSearch" CssClass="visually-hidden"
                Text="Search by character, romaji or meaning" />
            <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" MaxLength="30"
                placeholder="Search by character, romaji or meaning" />
        </div>
        <div class="col-auto">
            <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-primary"
                CausesValidation="false" OnClick="btnSearch_Click" />
            <a runat="server" href="~/Member/Library" class="btn btn-outline-secondary">Clear</a>
        </div>
    </asp:Panel>

    <p class="text-muted"><asp:Literal ID="litCount" runat="server" /></p>

    <div class="row g-3">
        <asp:Repeater ID="rptChars" runat="server">
            <ItemTemplate>
                <div class="col-4 col-sm-3 col-md-2">
                    <a href='<%# CharacterLink(Eval("CharacterID")) %>' class="card text-center h-100 text-decoration-none">
                        <div class="card-body px-1">
                            <div class="fs-2 text-body" lang="ja"><%#: Eval("Symbol") %></div>
                            <div class="small text-muted"><%#: Eval("Hint") %></div>
                        </div>
                    </a>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <nav aria-label="Library pages" class="mt-4">
        <ul class="pagination">
            <asp:Literal ID="litPager" runat="server" />
        </ul>
    </nav>
</asp:Content>
