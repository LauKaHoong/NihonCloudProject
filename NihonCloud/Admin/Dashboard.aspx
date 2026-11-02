<%@ Page Title="Admin dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="NihonCloud.Admin.Dashboard" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-admin">
        <div class="nc-page-head">
            <h1>Admin dashboard</h1>
            <p>An overview of the site, and the pages for managing users, content and the forum.</p>
        </div>

        <%-- site totals --%>
        <div class="row g-3 mb-4">
            <asp:Repeater ID="rptStats" runat="server">
                <ItemTemplate>
                    <div class="col-4">
                        <div class="nc-stat h-100">
                            <div class="nc-stat-value"><%#: Eval("Value") %></div>
                            <div class="nc-stat-label"><%#: Eval("Label") %></div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>

        <%-- only shown when something is broken that only an admin can fix (unanswered forum posts are a count on the Forum tile instead) --%>
        <asp:PlaceHolder ID="phAttention" runat="server" Visible="false">
            <section class="alert alert-warning mb-4" aria-labelledby="attentionHeading">
                <h2 id="attentionHeading" class="h6 mb-2">Needs attention</h2>
                <ul class="mb-0 ps-3">
                    <asp:Literal ID="litAttention" runat="server" />
                </ul>
            </section>
        </asp:PlaceHolder>

        <h2 class="h5 mb-3">Manage</h2>
        <div class="row g-3 mb-4">
            <div class="col-6 col-lg-3">
                <a class="nc-tile h-100" runat="server" href="~/Admin/Users">
                    <span class="nc-tile-glyph" lang="ja">人</span>
                    <span class="nc-tile-title">Users</span>
                    <span class="nc-tile-sub">View, disable or remove accounts</span>
                </a>
            </div>
            <div class="col-6 col-lg-3">
                <a class="nc-tile h-100" runat="server" href="~/Admin/Characters">
                    <span class="nc-tile-glyph" lang="ja">字</span>
                    <span class="nc-tile-title">Characters</span>
                    <span class="nc-tile-sub">Add, edit or delete library characters</span>
                </a>
            </div>
            <div class="col-6 col-lg-3">
                <a class="nc-tile h-100" runat="server" href="~/Admin/Questions">
                    <span class="nc-tile-glyph" lang="ja">問</span>
                    <span class="nc-tile-title">Quiz questions</span>
                    <span class="nc-tile-sub">Question types and custom questions</span>
                </a>
            </div>
            <div class="col-6 col-lg-3">
                <a class="nc-tile h-100" runat="server" href="~/Admin/Forum">
                    <span class="nc-tile-glyph" lang="ja">話</span>
                    <span class="nc-tile-title">Forum <asp:Label ID="lblUnanswered" runat="server" CssClass="badge nc-badge-soft ms-1 align-middle" Visible="false" /></span>
                    <span class="nc-tile-sub">Remove posts and replies</span>
                </a>
            </div>
        </div>

        <%-- the latest three of each, newest first; the Activity page has the full list --%>
        <div class="d-flex justify-content-between align-items-baseline mb-3">
            <h2 class="h5 mb-0">Recent activity</h2>
            <a runat="server" href="~/Admin/Activity" class="small">See all activity</a>
        </div>
        <div class="row g-3 mb-4">
            <div class="col-lg-4">
                <section class="nc-panel h-100 d-flex flex-column">
                    <h3 class="h6 mb-3">New members</h3>
                    <asp:Repeater ID="rptMembers" runat="server">
                        <ItemTemplate>
                            <div class="d-flex justify-content-between border-bottom py-2">
                                <div class="nc-wrap">
                                    <div class="fw-bold"><%#: Eval("FullName") %></div>
                                    <div class="small text-muted"><%#: Eval("Username") %></div>
                                </div>
                                <span class="small text-muted text-nowrap"><%# Eval("CreatedAt", "{0:d MMM yyyy}") %></span>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:Label ID="lblNoMembers" runat="server" CssClass="small text-muted" Text="No members yet." Visible="false" />
                    <a runat="server" href="~/Admin/Activity?type=members" class="small mt-auto pt-2">See all new members</a>
                </section>
            </div>
            <div class="col-lg-4">
                <section class="nc-panel h-100 d-flex flex-column">
                    <h3 class="h6 mb-3">Latest quizzes</h3>
                    <asp:Repeater ID="rptQuizzes" runat="server">
                        <ItemTemplate>
                            <div class="d-flex justify-content-between border-bottom py-2">
                                <div class="nc-wrap">
                                    <div class="fw-bold"><%#: Eval("Username") %></div>
                                    <div class="small text-muted"><%#: Eval("LevelName") %> · <%# Eval("CompletedAt", "{0:d MMM yyyy, HH:mm}") %></div>
                                </div>
                                <span class='badge align-self-center <%# (int)Eval("Score") * 100 >= (int)Eval("PassMark") * (int)Eval("TotalQuestions") ? "nc-badge-good" : "nc-badge-warn" %>'>
                                    <%# Eval("Score") %> / <%# Eval("TotalQuestions") %>
                                </span>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:Label ID="lblNoQuizzes" runat="server" CssClass="small text-muted" Text="No quizzes taken yet." Visible="false" />
                    <a runat="server" href="~/Admin/Activity?type=quizzes" class="small mt-auto pt-2">See all quizzes</a>
                </section>
            </div>
            <div class="col-lg-4">
                <section class="nc-panel h-100 d-flex flex-column">
                    <h3 class="h6 mb-3">Latest forum posts</h3>
                    <asp:Repeater ID="rptPosts" runat="server">
                        <ItemTemplate>
                            <div class="border-bottom py-2 nc-wrap">
                                <a class="fw-bold" href='<%# ResolveUrl("~/Admin/Forum?post=" + Eval("PostID")) %>'><%#: Eval("Title") %></a>
                                <div class="small text-muted"><%#: Eval("Username") %> · <%# Eval("CreatedAt", "{0:d MMM yyyy, HH:mm}") %></div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:Label ID="lblNoPosts" runat="server" CssClass="small text-muted" Text="No forum posts yet." Visible="false" />
                    <a runat="server" href="~/Admin/Activity?type=forum" class="small mt-auto pt-2">See all forum activity</a>
                </section>
            </div>
        </div>
    </div>
</asp:Content>
