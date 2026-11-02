<%@ Page Title="Forum" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Forum.aspx.cs" Inherits="NihonCloud.Member.Forum" %>
<%@ Register Src="~/Controls/Pager.ascx" TagPrefix="nc" TagName="Pager" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-success d-block" Visible="false" EnableViewState="false" />

    <%-- every post, latest activity first --%>
    <asp:Panel ID="pnlList" runat="server">
        <div class="nc-page-head d-flex flex-wrap justify-content-between align-items-end gap-3">
            <div>
                <h1>Forum</h1>
                <p>Ask about a character, share a tip, or help another learner.</p>
            </div>
            <div class="d-flex gap-2">
                <asp:HyperLink ID="lnkModerate" runat="server" NavigateUrl="~/Admin/Forum" CssClass="btn btn-outline-secondary" Visible="false">Moderate</asp:HyperLink>
                <asp:HyperLink ID="lnkNewPost" runat="server" CssClass="btn btn-primary">New post</asp:HyperLink>
            </div>
        </div>

        <asp:PlaceHolder ID="phFilter" runat="server" Visible="false">
            <div class="alert alert-info d-flex flex-wrap justify-content-between align-items-center gap-2">
                <span>Showing posts about <strong lang="ja"><asp:Literal ID="litFilterSymbol" runat="server" /></strong></span>
                <a runat="server" href="~/Member/Forum" class="btn btn-outline-primary btn-sm">Show all posts</a>
            </div>
        </asp:PlaceHolder>

        <p class="nc-forum-count"><asp:Literal ID="litCount" runat="server" /></p>

        <%-- nothing to show yet --%>
        <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
            <div class="nc-panel nc-forum-empty">
                <span class="nc-thread-mark is-icon" aria-hidden="true"><%= BubbleIcon %></span>
                <h2 class="h5 mb-1"><asp:Literal ID="litEmpty" runat="server" /></h2>
                <p class="text-muted mb-3">Ask a question or share a tip. Other learners can reply.</p>
                <asp:HyperLink ID="lnkEmptyNew" runat="server" CssClass="btn btn-primary">Write the first post</asp:HyperLink>
            </div>
        </asp:PlaceHolder>

        <%-- each post is one card; the whole card opens it (the character square on the left opens that character instead) --%>
        <asp:Repeater ID="rptPosts" runat="server">
            <HeaderTemplate><div class="nc-thread-list"></HeaderTemplate>
            <ItemTemplate>
                <article class="nc-thread">
                    <%# ThreadMark(Eval("CharacterID"), Eval("Symbol")) %>
                    <div class="nc-thread-body nc-wrap">
                        <h2 class="nc-thread-title">
                            <a class="stretched-link" href='<%# ResolveUrl("~/Member/Forum?post=" + Eval("PostID")) %>'><%#: Eval("Title") %></a>
                        </h2>
                        <p class="nc-thread-preview"><%#: Eval("Preview") %></p>
                        <div class="nc-thread-meta">
                            <%# Avatar(Eval("Username")) %>
                            <span class="nc-thread-author"><%#: Eval("Username") %></span>
                            <span aria-hidden="true">&middot;</span>
                            <%# Ago(Eval("CreatedAt")) %>
                            <%# Eval("LastReplyAt") == DBNull.Value ? "" : "<span aria-hidden=\"true\">&middot;</span> <span>last reply " + Ago(Eval("LastReplyAt")) + "</span>" %>
                        </div>
                    </div>
                    <div class='nc-thread-count<%# (int)Eval("Replies") == 0 ? " is-zero" : "" %>'>
                        <strong><%# Eval("Replies") %></strong>
                        <span><%# (int)Eval("Replies") == 1 ? "reply" : "replies" %></span>
                    </div>
                </article>
            </ItemTemplate>
            <FooterTemplate></div></FooterTemplate>
        </asp:Repeater>

        <nav aria-label="Forum pages">
            <ul class="pagination"><nc:Pager ID="pager" runat="server" /></ul>
        </nav>
    </asp:Panel>

    <%-- one post and its replies (?post=) --%>
    <asp:Panel ID="pnlPost" runat="server" Visible="false">
        <a runat="server" href="~/Member/Forum" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Back to forum</a>

        <article class="nc-panel nc-op">
            <div class="nc-op-head">
                <div class="nc-wrap flex-grow-1">
                    <h1 class="nc-op-title"><asp:Literal ID="litTitle" runat="server" /></h1>
                    <div class="nc-thread-meta"><asp:Literal ID="litByline" runat="server" /></div>
                </div>
                <asp:Literal ID="litTag" runat="server" />
            </div>
            <div class="nc-post-text nc-wrap"><asp:Literal ID="litContent" runat="server" /></div>
            <asp:PlaceHolder ID="phOwner" runat="server" Visible="false">
                <div class="nc-op-actions">
                    <asp:HyperLink ID="lnkEdit" runat="server" CssClass="btn btn-outline-secondary btn-sm">Edit</asp:HyperLink>
                    <asp:Button ID="btnDeletePost" runat="server" Text="Delete" CssClass="btn btn-outline-danger btn-sm"
                        CausesValidation="false" OnClick="btnDeletePost_Click"
                        OnClientClick="return confirm('Delete this post and all its replies? This cannot be undone.');" />
                </div>
            </asp:PlaceHolder>
        </article>

        <section id="replies" aria-labelledby="repliesHeading">
            <h2 id="repliesHeading" class="nc-replies-heading"><asp:Literal ID="litReplyCount" runat="server" /></h2>

            <%-- a thread: avatar beside a bubble, your own replies and the reply box on the right; the post's author and your own replies are marked --%>
            <asp:Repeater ID="rptReplies" runat="server" OnItemCommand="rptReplies_ItemCommand">
                <HeaderTemplate><ol class="nc-replies"></HeaderTemplate>
                <ItemTemplate>
                    <li class='nc-reply<%# IsMine(Eval("UserID")) ? " is-mine" : "" %>'>
                        <%# Avatar(Eval("Username"), true) %>
                        <div class="nc-reply-bubble">
                            <div class="nc-reply-head">
                                <span class="nc-thread-author"><%#: Eval("Username") %></span>
                                <%# IsAuthor(Eval("UserID")) ? "<span class=\"badge nc-badge-soft\">Author</span>" : "" %>
                                <%# IsMine(Eval("UserID")) ? "<span class=\"badge nc-badge-good\">You</span>" : "" %>
                                <span class="nc-reply-time"><%# Ago(Eval("CreatedAt")) %></span>
                                <asp:Button runat="server" CommandName="DeleteReply" CommandArgument='<%# Eval("ReplyID") %>'
                                    Visible='<%# IsMine(Eval("UserID")) %>'
                                    Text="Delete" CssClass="btn btn-sm nc-btn-quiet-danger ms-auto" CausesValidation="false"
                                    OnClientClick="return confirm('Delete your reply? This cannot be undone.');" />
                            </div>
                            <div class="nc-post-text nc-wrap"><%#: Eval("Content") %></div>
                        </div>
                    </li>
                </ItemTemplate>
                <FooterTemplate></ol></FooterTemplate>
            </asp:Repeater>

            <asp:Panel ID="pnlReply" runat="server" CssClass="nc-reply nc-reply-compose" DefaultButton="btnReply">
                <%= Avatar(NihonCloud.CurrentUser.Username, true) %>
                <div class="nc-reply-bubble">
                    <asp:Label runat="server" AssociatedControlID="txtReply" CssClass="form-label" Text="Your reply" />
                    <asp:TextBox ID="txtReply" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" TextMode="MultiLine" Rows="4"
                        placeholder="Share what helped you, or ask a follow-up question" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtReply" ValidationGroup="reply"
                        ErrorMessage="Write something before replying." CssClass="invalid-feedback" Display="Dynamic" />
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtReply" ValidationGroup="reply"
                        ValidationExpression="^[\s\S]{0,4000}$"
                        ErrorMessage="Replies can be at most 4,000 characters." CssClass="invalid-feedback" Display="Dynamic" />
                    <div class="text-end mt-3">
                        <asp:Button ID="btnReply" runat="server" Text="Post reply" CssClass="btn btn-primary"
                            ValidationGroup="reply" OnClick="btnReply_Click" />
                    </div>
                </div>
            </asp:Panel>
        </section>
    </asp:Panel>

    <%-- write a new post (?new=1) or edit your own (?edit=) --%>
    <asp:Panel ID="pnlEditor" runat="server" Visible="false">
        <asp:HyperLink ID="lnkEditorBack" runat="server" CssClass="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Cancel</asp:HyperLink>
        <div class="nc-page-head">
            <h1><asp:Literal ID="litEditorHeading" runat="server" /></h1>
            <p>Be kind and stay on topic. Other members will see your username.</p>
        </div>

        <div class="row g-4 align-items-start">
        <div class="col-lg-8">
        <asp:Panel ID="pnlEditorForm" runat="server" CssClass="nc-panel" DefaultButton="btnSave">
            <asp:ValidationSummary runat="server" ValidationGroup="post" CssClass="alert alert-danger"
                HeaderText="Please fix the following:" DisplayMode="BulletList" />

            <div class="mb-3">
                <asp:Label runat="server" AssociatedControlID="txtTitle" CssClass="form-label" Text="Title" />
                <asp:TextBox ID="txtTitle" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" MaxLength="150" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTitle" ValidationGroup="post"
                    ErrorMessage="Title is required." CssClass="invalid-feedback" Display="Dynamic" />
                <asp:RegularExpressionValidator runat="server" ControlToValidate="txtTitle" ValidationGroup="post"
                    ValidationExpression="^[\s\S]{0,150}$"
                    ErrorMessage="Title can be at most 150 characters." CssClass="invalid-feedback" Display="Dynamic" />
            </div>

            <div class="mb-3">
                <asp:Label runat="server" AssociatedControlID="txtCharacter" CssClass="form-label" Text="Character (optional)" />
                <asp:TextBox ID="txtCharacter" runat="server" CssClass="form-control nc-input-char" MaxLength="5" lang="ja" />
                <div class="form-text">Type one hiragana, katakana or kanji if your post is about it, for example あ or 水.</div>
                <asp:CustomValidator ID="cvCharacter" runat="server" ControlToValidate="txtCharacter" ValidationGroup="post"
                    ErrorMessage="That character is not in the library." CssClass="invalid-feedback" Display="Dynamic" />
            </div>

            <div class="mb-3">
                <asp:Label runat="server" AssociatedControlID="txtContent" CssClass="form-label" Text="Message" />
                <asp:TextBox ID="txtContent" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" TextMode="MultiLine" Rows="8" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtContent" ValidationGroup="post"
                    ErrorMessage="Message is required." CssClass="invalid-feedback" Display="Dynamic" />
                <asp:RegularExpressionValidator runat="server" ControlToValidate="txtContent" ValidationGroup="post"
                    ValidationExpression="^[\s\S]{0,4000}$"
                    ErrorMessage="Message can be at most 4,000 characters." CssClass="invalid-feedback" Display="Dynamic" />
            </div>

            <asp:Button ID="btnSave" runat="server" CssClass="btn btn-primary" ValidationGroup="post" OnClick="btnSave_Click" />
        </asp:Panel>
        </div>

        <%-- side tips --%>
        <aside class="col-lg-4">
            <div class="nc-panel nc-panel-tint nc-forum-tips">
                <h2 class="h6">Tips for a good post</h2>
                <ul>
                    <li>Make the title a clear question or a short summary.</li>
                    <li>Tag a character and it appears on a practice square beside your post, so others can open it and practice.</li>
                    <li>Say what you've already tried. It makes answers easier.</li>
                    <li>Be kind. Everyone here is learning.</li>
                </ul>
            </div>
        </aside>
        </div>
    </asp:Panel>

    <script src='<%= ResolveUrl("~/Scripts/nihon-forms.js") %>'></script>
</asp:Content>
