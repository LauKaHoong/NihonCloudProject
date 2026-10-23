<%@ Page Title="Quiz result" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="QuizResult.aspx.cs" Inherits="NihonCloud.Member.QuizResult" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-warning d-block" Visible="false" />

    <asp:Panel ID="pnlResult" runat="server">
        <a runat="server" href="~/Member/Quiz" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Back to quiz</a>
        <h2>Quiz result</h2>
        <p class="text-muted mb-1"><asp:Literal ID="litLevel" runat="server" /></p>
        <p class="display-4 mb-3"><asp:Literal ID="litScore" runat="server" /></p>

        <asp:Panel ID="pnlOutcome" runat="server" CssClass="alert alert-info">
            <asp:Literal ID="litOutcome" runat="server" />
        </asp:Panel>
        <asp:Panel ID="pnlPerfect" runat="server" CssClass="alert alert-success" Visible="false">
            No mistakes. Every answer was correct.
        </asp:Panel>

        <asp:Panel ID="pnlWrong" runat="server" Visible="false">
            <h3 class="h5 mt-4">Review your mistakes</h3>
            <asp:Repeater ID="rptWrong" runat="server">
                <ItemTemplate>
                    <div class="card mb-3">
                        <div class="card-body">
                            <p class="fw-semibold mb-2"><span class="text-muted"><%# Eval("QuestionNo") %>.</span> <span lang="ja"><%#: Eval("Prompt") %></span></p>
                            <p class="mb-1 text-danger">Your answer: <span lang="ja"><%#: Eval("YourAnswer") %></span></p>
                            <p class="mb-0 text-success">Correct answer: <span lang="ja"><%#: Eval("CorrectAnswer") %></span></p>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </asp:Panel>
        <a runat="server" href="~/Member/Quiz" class="btn btn-primary">Take another quiz</a>
        <a runat="server" href="~/Member/Dashboard" class="btn btn-outline-secondary">Dashboard</a>
    </asp:Panel>
</asp:Content>
