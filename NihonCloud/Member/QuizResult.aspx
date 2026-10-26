<%@ Page Title="Quiz result" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="QuizResult.aspx.cs" Inherits="NihonCloud.Member.QuizResult" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-warning d-block" Visible="false" />

    <asp:Panel ID="pnlResult" runat="server">
        <a runat="server" href="~/Member/Quiz" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Back to quiz</a>
        <div class="nc-page-head">
            <h1>Quiz result</h1>
            <p><asp:Literal ID="litLevel" runat="server" /></p>
        </div>

        <section class="nc-panel mb-4">
            <p class="small text-muted mb-1">Your score</p>
            <p class="nc-stat-value mb-3"><asp:Literal ID="litScore" runat="server" /></p>
            <asp:Panel ID="pnlOutcome" runat="server" CssClass="alert alert-info mb-0">
                <asp:Literal ID="litOutcome" runat="server" />
            </asp:Panel>
            <asp:Panel ID="pnlPerfect" runat="server" CssClass="alert alert-success mt-3 mb-0" Visible="false">
                No mistakes. Every answer was correct.
            </asp:Panel>
        </section>

        <asp:Panel ID="pnlWrong" runat="server" Visible="false">
            <h2 class="h5 mb-3">Review your mistakes</h2>
            <asp:Repeater ID="rptWrong" runat="server">
                <ItemTemplate>
                    <section class="nc-panel mb-3">
                        <p class="fw-semibold mb-2"><span class="text-muted"><%# Eval("QuestionNo") %>.</span> <span lang="ja"><%#: Eval("Prompt") %></span></p>
                        <p class="mb-1 text-danger">Your answer: <span lang="ja"><%#: Eval("YourAnswer") %></span></p>
                        <p class="mb-0 text-success">Correct answer: <span lang="ja"><%#: Eval("CorrectAnswer") %></span></p>
                    </section>
                </ItemTemplate>
            </asp:Repeater>
        </asp:Panel>

        <div class="d-flex flex-wrap gap-2 mt-4">
            <a runat="server" href="~/Member/Quiz" class="btn btn-primary">Take another quiz</a>
            <a runat="server" href="~/Member/Dashboard" class="btn btn-outline-secondary">See your progress</a>
        </div>
    </asp:Panel>
</asp:Content>
