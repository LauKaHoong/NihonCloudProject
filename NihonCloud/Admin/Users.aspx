<%@ Page Title="Manage users" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Users.aspx.cs" Inherits="NihonCloud.Admin.Users" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-admin">
        <a runat="server" href="~/Admin/Dashboard" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Back to dashboard</a>
        <div class="nc-page-head">
            <h1>Manage users</h1>
            <p>Search accounts, disable or enable them, or remove them.</p>
        </div>

        <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-success d-block" Visible="false" EnableViewState="false" />

        <asp:Panel ID="pnlSearch" runat="server" DefaultButton="btnSearch" CssClass="nc-panel nc-panel-tint mb-3">
            <div class="row g-2">
                <div class="col-12 col-md-auto">
                    <asp:Label runat="server" AssociatedControlID="txtSearch" CssClass="visually-hidden"
                        Text="Search by name, username or email" />
                    <asp:TextBox ID="txtSearch" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" MaxLength="50" Columns="35"
                        placeholder="Search by name, username or email" />
                </div>
                <div class="col-12 col-md-auto">
                    <asp:Label runat="server" AssociatedControlID="ddlStatus" CssClass="visually-hidden" Text="Status" />
                    <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select">
                        <asp:ListItem Value="" Text="All users" />
                        <asp:ListItem Value="1" Text="Active" />
                        <asp:ListItem Value="0" Text="Disabled" />
                    </asp:DropDownList>
                </div>
                <%-- on a phone the two buttons share the row under the boxes evenly --%>
                <div class="col-12 col-md-auto d-flex gap-2">
                    <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-primary flex-fill flex-md-grow-0"
                        CausesValidation="false" OnClick="btnSearch_Click" />
                    <a runat="server" href="~/Admin/Users" class="btn btn-outline-secondary flex-fill flex-md-grow-0">Clear</a>
                </div>
            </div>
        </asp:Panel>

        <p class="text-muted"><asp:Literal ID="litCount" runat="server" /></p>

        <asp:Panel ID="pnlTable" runat="server" CssClass="nc-table-wrap mb-4">
            <asp:GridView ID="gvUsers" runat="server" AutoGenerateColumns="false" CssClass="table table-hover mb-0" GridLines="None"
                AllowPaging="true" PageSize="20" OnPageIndexChanging="gvUsers_PageIndexChanging"
                OnRowCommand="gvUsers_RowCommand">
                <PagerStyle CssClass="nc-pager" />
                <Columns>
                    <asp:TemplateField HeaderText="Name">
                        <ItemTemplate>
                            <div class="fw-bold"><%#: Eval("FullName") %></div>
                            <div class="small text-muted"><%#: Eval("Username") %></div>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="Email" HeaderText="Email" />
                    <asp:TemplateField HeaderText="Role">
                        <ItemTemplate>
                            <span class='<%# (string)Eval("Role") == "Admin" ? "badge nc-badge-soft" : "" %>'><%#: Eval("Role") %></span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Status">
                        <ItemTemplate>
                            <span class='badge <%# (bool)Eval("IsActive") ? "nc-badge-good" : "nc-badge-bad" %>'><%# (bool)Eval("IsActive") ? "Active" : "Disabled" %></span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="LastLoginAt" HeaderText="Last login" DataFormatString="{0:d MMM yyyy}" NullDisplayText="Never" />
                    <asp:TemplateField>
                        <ItemStyle CssClass="text-end text-nowrap" />
                        <ItemTemplate>
                            <%-- no buttons on your own row --%>
                            <asp:PlaceHolder runat="server" Visible='<%# !IsMe(Eval("UserID")) %>'>
                                <asp:Button runat="server" CommandName="ToggleActive" CommandArgument='<%# Eval("UserID") %>'
                                    Text='<%# (bool)Eval("IsActive") ? "Disable" : "Enable" %>'
                                    CssClass="btn btn-outline-secondary btn-sm me-1" CausesValidation="false" />
                                <asp:Button runat="server" CommandName="RemoveUser" CommandArgument='<%# Eval("UserID") %>'
                                    Text="Remove" CssClass="btn btn-outline-danger btn-sm" CausesValidation="false"
                                    OnClientClick="return confirm('Remove this user? This cannot be undone.');" />
                            </asp:PlaceHolder>
                            <asp:PlaceHolder runat="server" Visible='<%# IsMe(Eval("UserID")) %>'>
                                <span class="small text-muted">This is you</span>
                            </asp:PlaceHolder>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </asp:Panel>
    </div>
</asp:Content>
