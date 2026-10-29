<%@ Page Title="Forum" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Forum.aspx.cs" Inherits="NihonCloud.Member.Forum" %>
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

        <p class="text-muted"><asp:Literal ID="litCount" runat="server" /></p>

        <asp:Repeater ID="rptPosts" runat="server">
            <ItemTemplate>
                <article class="nc-panel mb-3">
                    <div class="d-flex justify-content-between align-items-start gap-3">
                        <div class="flex-grow-1 nc-wrap">
                            <h2 class="h5 mb-1">
                                <a href='<%# ResolveUrl("~/Member/Forum?post=" + Eval("PostID")) %>'><%#: Eval("Title") %></a>
                                <%# CharacterTag(Eval("CharacterID"), Eval("Symbol")) %>
                            </h2>
                            <p class="small text-muted mb-2">
                                <%#: Eval("Username") %> &middot;
                                <time datetime='<%# Eval("CreatedAt", "{0:yyyy-MM-ddTHH:mm}") %>'><%# Eval("CreatedAt", "{0:d MMM yyyy, HH:mm}") %></time>
                            </p>
                            <p class="mb-0" style="white-space: pre-line;"><%#: Eval("Preview") %></p>
                        </div>
                        <span class="badge nc-badge-soft text-nowrap"><%# Eval("Replies") %> <%# (int)Eval("Replies") == 1 ? "reply" : "replies" %></span>
                    </div>
                </article>
            </ItemTemplate>
        </asp:Repeater>

        <nav aria-label="Forum pages">
            <ul class="pagination"><asp:Literal ID="litPager" runat="server" /></ul>
        </nav>
    </asp:Panel>

    <%-- one post and its replies (?post=) --%>
    <asp:Panel ID="pnlPost" runat="server" Visible="false">
        <a runat="server" href="~/Member/Forum" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Back to the forum</a>

        <article class="nc-panel mb-4">
            <div class="d-flex flex-wrap justify-content-between align-items-start gap-2">
                <div class="nc-wrap">
                    <h1 class="h3 mb-1"><asp:Literal ID="litTitle" runat="server" /> <asp:Literal ID="litTag" runat="server" /></h1>
                    <p class="small text-muted"><asp:Literal ID="litByline" runat="server" /></p>
                </div>
                <asp:PlaceHolder ID="phOwner" runat="server" Visible="false">
                    <div class="d-flex gap-2">
                        <asp:HyperLink ID="lnkEdit" runat="server" CssClass="btn btn-outline-secondary btn-sm">Edit</asp:HyperLink>
                        <asp:Button ID="btnDeletePost" runat="server" Text="Delete" CssClass="btn btn-outline-danger btn-sm"
                            CausesValidation="false" OnClick="btnDeletePost_Click"
                            OnClientClick="return confirm('Delete this post and all its replies? This cannot be undone.');" />
                    </div>
                </asp:PlaceHolder>
            </div>
            <p class="mb-0 nc-wrap" style="white-space: pre-line;"><asp:Literal ID="litContent" runat="server" /></p>
        </article>

        <section id="replies" aria-labelledby="repliesHeading">
            <h2 id="repliesHeading" class="h5 mb-3"><asp:Literal ID="litReplyCount" runat="server" /></h2>

            <asp:Repeater ID="rptReplies" runat="server" OnItemCommand="rptReplies_ItemCommand">
                <ItemTemplate>
                    <article class="nc-panel mb-2">
                        <div class="d-flex justify-content-between align-items-start gap-2">
                            <p class="small text-muted mb-1">
                                <%#: Eval("Username") %> &middot;
                                <time datetime='<%# Eval("CreatedAt", "{0:yyyy-MM-ddTHH:mm}") %>'><%# Eval("CreatedAt", "{0:d MMM yyyy, HH:mm}") %></time>
                            </p>
                            <asp:Button runat="server" CommandName="DeleteReply" CommandArgument='<%# Eval("ReplyID") %>'
                                Visible='<%# IsMine(Eval("UserID")) %>'
                                Text="Delete" CssClass="btn btn-outline-danger btn-sm" CausesValidation="false"
                                OnClientClick="return confirm('Delete your reply? This cannot be undone.');" />
                        </div>
                        <p class="mb-0 nc-wrap" style="white-space: pre-line;"><%#: Eval("Content") %></p>
                    </article>
                </ItemTemplate>
            </asp:Repeater>

            <asp:Panel ID="pnlReply" runat="server" CssClass="nc-panel nc-panel-tint mt-3" DefaultButton="btnReply">
                <asp:Label runat="server" AssociatedControlID="txtReply" CssClass="form-label" Text="Your reply" />
                <asp:TextBox ID="txtReply" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" TextMode="MultiLine" Rows="4" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtReply" ValidationGroup="reply"
                    ErrorMessage="Write something before replying." CssClass="invalid-feedback" Display="Dynamic" />
                <asp:RegularExpressionValidator runat="server" ControlToValidate="txtReply" ValidationGroup="reply"
                    ValidationExpression="^[\s\S]{0,4000}$"
                    ErrorMessage="Replies can be at most 4,000 characters." CssClass="invalid-feedback" Display="Dynamic" />
                <asp:Button ID="btnReply" runat="server" Text="Post reply" CssClass="btn btn-primary mt-3"
                    ValidationGroup="reply" OnClick="btnReply_Click" />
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

        <asp:Panel ID="pnlEditorForm" runat="server" CssClass="nc-panel col-lg-8" DefaultButton="btnSave">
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
                <asp:TextBox ID="txtCharacter" runat="server" CssClass="form-control" MaxLength="5" style="max-width: 7rem;" lang="ja" />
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
    </asp:Panel>

    <script src='<%= ResolveUrl("~/Scripts/nihon-forms.js") %>'></script>
</asp:Content>
