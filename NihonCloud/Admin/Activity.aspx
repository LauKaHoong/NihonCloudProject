<%@ Page Title="Activity" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Activity.aspx.cs" Inherits="NihonCloud.Admin.Activity" %>
<%@ Register Src="~/Controls/Pager.ascx" TagPrefix="nc" TagName="Pager" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-admin">
        <a runat="server" href="~/Admin/Dashboard" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Back to dashboard</a>
        <div class="nc-page-head">
            <h1>Activity</h1>
            <p>Everything members have done on the site, newest first: new accounts, finished quizzes, forum posts and replies.</p>
        </div>

        <%-- type: All, Members, Quizzes, Forum --%>
        <ul class="nav nav-pills mb-3 flex-wrap gap-1">
            <asp:Repeater ID="rptTypes" runat="server">
                <ItemTemplate>
                    <li class="nav-item">
                        <a class='<%# (bool)Eval("Active") ? "nav-link active" : "nav-link" %>'
                           aria-current='<%# (bool)Eval("Active") ? "page" : "false" %>' href='<%#: Eval("Url") %>'><%#: Eval("Text") %></a>
                    </li>
                </ItemTemplate>
            </asp:Repeater>
        </ul>

        <asp:Panel ID="pnlSearch" runat="server" DefaultButton="btnSearch" CssClass="nc-panel nc-panel-tint mb-3">
            <div class="row g-2">
                <div class="col-12 col-md-auto">
                    <asp:Label runat="server" AssociatedControlID="txtSearch" CssClass="visually-hidden" Text="Search by name or username" />
                    <asp:TextBox ID="txtSearch" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" MaxLength="50" Columns="30"
                        placeholder="Search by name or username" />
                </div>
                <div class="col-12 col-md-auto">
                    <asp:Label runat="server" AssociatedControlID="ddlRange" CssClass="visually-hidden" Text="Time range" />
                    <asp:DropDownList ID="ddlRange" runat="server" CssClass="form-select">
                        <asp:ListItem Value="7" Text="Last 7 days" />
                        <asp:ListItem Value="30" Text="Last 30 days" />
                        <asp:ListItem Value="all" Text="All time" />
                    </asp:DropDownList>
                </div>
                <div class="col-auto">
                    <asp:Button ID="btnSearch" runat="server" Text="Show" CssClass="btn btn-primary"
                        CausesValidation="false" OnClick="btnSearch_Click" />
                    <asp:HyperLink ID="lnkClear" runat="server" CssClass="btn btn-outline-secondary">Clear</asp:HyperLink>
                </div>
            </div>
        </asp:Panel>

        <p class="text-muted"><asp:Literal ID="litCount" runat="server" /></p>

        <asp:Panel ID="pnlTable" runat="server" CssClass="nc-table-wrap mb-3">
            <table class="table table-hover mb-0">
                <thead>
                    <tr>
                        <th scope="col">When</th>
                        <th scope="col">Member</th>
                        <th scope="col">Activity</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptActivity" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td class="text-nowrap small text-muted"><%# Eval("At", "{0:d MMM yyyy, HH:mm}") %></td>
                                <td>
                                    <div class="fw-bold"><%#: Eval("FullName") %></div>
                                    <div class="small text-muted"><%#: Eval("Username") %></div>
                                </td>
                                <td class="nc-wrap"><%# Describe(Container.DataItem) %></td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>
        </asp:Panel>

        <nav aria-label="Activity pages">
            <ul class="pagination"><nc:Pager ID="pager" runat="server" /></ul>
        </nav>
    </div>
</asp:Content>
