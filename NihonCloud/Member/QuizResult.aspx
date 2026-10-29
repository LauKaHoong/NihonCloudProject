<%@ Page Title="Quiz result" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="QuizResult.aspx.cs" Inherits="NihonCloud.Member.QuizResult" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <asp:PlaceHolder ID="phNotFoundHead" runat="server" Visible="false">
        <div class="nc-page-head"><h1>Quiz result</h1></div>
    </asp:PlaceHolder>
    <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-warning d-block" Visible="false" />

    <asp:Panel ID="pnlResult" runat="server">
        <a runat="server" href="~/Member/Quiz" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Back to quizzes</a>
        <div class="nc-page-head">
            <h1>Quiz result</h1>
            <p><asp:Literal ID="litLevel" runat="server" /></p>
        </div>

        <section class="nc-panel nc-score mb-4">
            <%-- The ring fills to the score. The dash length is the circle's circumference (2 x pi x 52). --%>
            <svg class="nc-score-ring <%= RingClass %>" viewBox="0 0 120 120" role="img" aria-label="Score <%= Percent %>%">
                <circle class="nc-score-track" cx="60" cy="60" r="52" />
                <circle class="nc-score-fill" cx="60" cy="60" r="52"
                    stroke-dasharray="326.73" stroke-dashoffset="<%= RingOffset %>" transform="rotate(-90 60 60)" />
                <text x="60" y="60" class="nc-score-percent"><%= Percent %>%</text>
            </svg>
            <div class="nc-score-text">
                <p class="nc-stat-value mb-1"><asp:Literal ID="litScore" runat="server" /></p>
                <p class="text-muted mb-3"><asp:Literal ID="litPassMark" runat="server" /></p>
                <asp:Panel ID="pnlOutcome" runat="server" CssClass="alert alert-info mb-0">
                    <asp:Literal ID="litOutcome" runat="server" />
                </asp:Panel>
                <asp:Panel ID="pnlPerfect" runat="server" CssClass="alert alert-success mt-3 mb-0" Visible="false">
                    No mistakes. Every answer was correct.
                </asp:Panel>
            </div>
        </section>

        <asp:Panel ID="pnlWrong" runat="server" Visible="false">
            <h2 class="h5 mb-3">Your mistakes (<asp:Literal ID="litWrongCount" runat="server" />)</h2>
            <div class="row g-3">
                <asp:Repeater ID="rptWrong" runat="server">
                    <ItemTemplate>
                        <div class="col-md-6">
                            <article class="nc-panel nc-mistake h-100">
                                <p class="small text-muted mb-1">Question <%# Eval("QuestionNo") %></p>
                                <p class="fw-semibold mb-3" lang="ja"><%#: Eval("Prompt") %></p>
                                <p class="nc-answer nc-answer-wrong mb-2">
                                    <span class="nc-answer-mark" aria-hidden="true">&#10007;</span>
                                    <span><span class="nc-answer-label">Your answer</span> <span lang="ja"><%#: Eval("YourAnswer") %></span></span>
                                </p>
                                <p class="nc-answer nc-answer-right mb-0">
                                    <span class="nc-answer-mark" aria-hidden="true">&#10003;</span>
                                    <span><span class="nc-answer-label">Correct answer</span> <span lang="ja"><%#: Eval("CorrectAnswer") %></span></span>
                                </p>
                            </article>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </asp:Panel>

        <div class="d-flex flex-wrap gap-2 mt-4">
            <%-- Starts a new quiz on the same level with only the characters answered wrong --%>
            <asp:Button ID="btnReview" runat="server" Text="Review mistakes" CssClass="btn btn-primary"
                OnClick="btnReview_Click" Visible="false" />
            <a id="lnkBack" runat="server" href="~/Member/Quiz" class="btn btn-outline-secondary">Back to quizzes</a>
        </div>
    </asp:Panel>
</asp:Content>
