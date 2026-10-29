<%@ Page Title="Moderate forum" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Forum.aspx.cs" Inherits="NihonCloud.Admin.Forum" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-admin">
        <a href='<%= ResolveUrl(ShowingPost ? "~/Admin/Forum" : "~/Admin/Dashboard") %>' class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> <%= ShowingPost ? "Back to all posts" : "Back to dashboard" %></a>
        <div class="nc-page-head">
            <h1>Moderate forum</h1>
            <p>Remove posts or replies that are inappropriate or out of date.</p>
        </div>

        <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-success d-block" Visible="false" EnableViewState="false" />

        <%-- one post and its replies (?post=) --%>
        <asp:Panel ID="pnlPost" runat="server" Visible="false" CssClass="mb-4">
            <section class="nc-panel mb-4">
                <div class="d-flex flex-wrap justify-content-between align-items-start gap-2">
                    <div class="nc-wrap">
                        <h2 class="h4 mb-1"><asp:Literal ID="litTitle" runat="server" /></h2>
                        <p class="small text-muted"><asp:Literal ID="litByline" runat="server" /></p>
                    </div>
                    <asp:Button ID="btnDeletePost" runat="server" Text="Delete post" CssClass="btn btn-outline-danger btn-sm"
                        CausesValidation="false" OnClick="btnDeletePost_Click"
                        OnClientClick="return confirm('Delete this post and all its replies? This cannot be undone.');" />
                </div>
                <p class="mb-0 nc-wrap" style="white-space: pre-line;"><asp:Literal ID="litContent" runat="server" /></p>
            </section>

            <h3 class="h5 mb-3">Replies</h3>
            <div class="nc-table-wrap">
                <asp:GridView ID="gvReplies" runat="server" AutoGenerateColumns="false" CssClass="table table-hover mb-0" GridLines="None"
                    OnRowCommand="gvReplies_RowCommand" EmptyDataText="No replies yet." EmptyDataRowStyle-CssClass="text-muted">
                    <Columns>
                        <asp:TemplateField HeaderText="Reply">
                            <ItemTemplate>
                                <div class="small text-muted mb-1"><%#: Eval("Username") %> · <%# Eval("CreatedAt", "{0:d MMM yyyy, HH:mm}") %></div>
                                <div class="nc-wrap" style="white-space: pre-line;"><%#: Eval("Content") %></div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField>
                            <ItemStyle CssClass="text-end text-nowrap" />
                            <ItemTemplate>
                                <asp:Button runat="server" CommandName="DeleteReply" CommandArgument='<%# Eval("ReplyID") %>'
                                    Text="Delete" CssClass="btn btn-outline-danger btn-sm" CausesValidation="false"
                                    OnClientClick="return confirm('Delete this reply? This cannot be undone.');" />
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </asp:Panel>

        <%-- every post, newest first --%>
        <asp:Panel ID="pnlPosts" runat="server">
            <p class="text-muted"><asp:Literal ID="litCount" runat="server" /></p>

            <asp:Panel ID="pnlTable" runat="server" CssClass="nc-table-wrap mb-4">
                <asp:GridView ID="gvPosts" runat="server" AutoGenerateColumns="false" CssClass="table table-hover mb-0" GridLines="None"
                    AllowPaging="true" PageSize="20" OnPageIndexChanging="gvPosts_PageIndexChanging"
                    OnRowCommand="gvPosts_RowCommand">
                    <PagerStyle CssClass="nc-pager" />
                    <Columns>
                        <asp:TemplateField HeaderText="Post">
                            <ItemTemplate>
                                <a class="fw-bold nc-wrap" href='<%# ResolveUrl("~/Admin/Forum?post=" + Eval("PostID")) %>'><%#: Eval("Title") %></a>
                                <div class="small text-muted"><%#: Eval("Username") %> · <%# Eval("CreatedAt", "{0:d MMM yyyy, HH:mm}") %></div>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Replies">
                            <ItemTemplate><span class="badge nc-badge-soft"><%# Eval("Replies") %></span></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField>
                            <ItemStyle CssClass="text-end text-nowrap" />
                            <ItemTemplate>
                                <a href='<%# ResolveUrl("~/Admin/Forum?post=" + Eval("PostID")) %>' class="btn btn-outline-secondary btn-sm me-1">View</a>
                                <asp:Button runat="server" CommandName="DeletePost" CommandArgument='<%# Eval("PostID") %>'
                                    Text="Delete" CssClass="btn btn-outline-danger btn-sm" CausesValidation="false"
                                    OnClientClick="return confirm('Delete this post and all its replies? This cannot be undone.');" />
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </asp:Panel>
        </asp:Panel>
    </div>
</asp:Content>
