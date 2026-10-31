<%@ Page Title="Progress" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="NihonCloud.Member.Dashboard" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-page-head">
        <h1>Progress</h1>
        <p>Welcome back, <asp:Literal ID="litName" runat="server" />. Here is how far you have come.</p>
    </div>

    <%-- Streak, quizzes completed, average score --%>
    <div class="row g-3 mb-4">
        <asp:Repeater ID="rptStats" runat="server">
            <ItemTemplate>
                <div class="col-12 col-sm-4">
                    <div class="nc-stat h-100">
                        <div class="nc-stat-value"><%#: Eval("Value") %></div>
                        <div class="nc-stat-label"><%#: Eval("Label") %></div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <%-- Overall progress across every level --%>
    <asp:Panel ID="pnlCurrent" runat="server" CssClass="nc-panel mb-4">
        <p class="text-uppercase small fw-bold text-primary mb-1">Your progress</p>
        <h2 class="h4 mb-1"><asp:Literal ID="litCurrentLevel" runat="server" /></h2>
        <p class="text-muted mb-3"><asp:Literal ID="litCurrentSummary" runat="server" /></p>
        <div class="progress nc-progress-thin">
            <asp:Panel ID="barMastered" runat="server" CssClass="progress-bar" />
        </div>
    </asp:Panel>

    <%-- Every level, with the member's progress --%>
    <section class="nc-panel mb-4" aria-labelledby="allLevels">
        <h2 id="allLevels" class="h5 mb-2">All levels</h2>
        <asp:Repeater ID="rptLevels" runat="server">
            <HeaderTemplate>
                <ul class="list-unstyled mb-0">
            </HeaderTemplate>
            <ItemTemplate>
                <li class="py-2 border-top">
                    <div class="d-flex flex-wrap justify-content-between gap-2 mb-1">
                        <strong><%#: Eval("LevelName") %></strong>
                        <span class="small text-muted"><%#: Eval("Summary") %></span>
                    </div>
                    <div class="progress" role="progressbar" aria-label='<%#: Eval("LevelName") + " mastered" %>'
                         aria-valuemin="0" aria-valuemax="100" aria-valuenow='<%# Eval("Percent") %>'>
                        <div class="progress-bar" style='width: <%# Eval("Percent") %>%'></div>
                    </div>
                </li>
            </ItemTemplate>
            <FooterTemplate>
                </ul>
            </FooterTemplate>
        </asp:Repeater>
    </section>

    <%-- The member's last ten submitted quizzes --%>
    <section class="mb-4" aria-labelledby="recentQuizzes">
        <h2 id="recentQuizzes" class="h5 mb-2">Recent quizzes</h2>
        <asp:Panel ID="pnlQuizzes" runat="server" CssClass="nc-table-wrap">
            <asp:Repeater ID="rptQuizzes" runat="server">
                <HeaderTemplate>
                    <table class="table table-hover">
                        <thead>
                            <tr><th scope="col">Date</th><th scope="col">Quiz</th><th scope="col">Score</th><th scope="col"><span class="visually-hidden">Result</span></th></tr>
                        </thead>
                        <tbody>
                </HeaderTemplate>
                <ItemTemplate>
                            <tr>
                                <td class="text-nowrap"><%#: ((DateTime)Eval("CompletedAt")).ToString("d MMM yyyy, HH:mm") %></td>
                                <td><%#: Eval("LevelName") %><%#: (string)Eval("Mode") == "Mistakes" ? " · mistakes review" : " quiz" %></td>
                                <td><span class='badge <%# ScoreBadge(Eval("Mode"), Eval("Percentage"), Eval("PassMark")) %>'><%# Eval("Score") %> / <%# Eval("TotalQuestions") %></span></td>
                                <td class="text-end"><a class="btn btn-outline-primary btn-sm" href='<%# ResolveUrl("~/Member/QuizResult?id=" + Eval("AttemptID")) %>'>View</a></td>
                            </tr>
                </ItemTemplate>
                <FooterTemplate>
                        </tbody>
                    </table>
                </FooterTemplate>
            </asp:Repeater>
        </asp:Panel>
        <asp:Panel ID="pnlNoQuizzes" runat="server" CssClass="nc-panel" Visible="false">
            <p class="mb-0">You haven't finished a quiz yet. <a runat="server" href="~/Member/Quiz">Take your first quiz</a>.</p>
        </asp:Panel>
    </section>
</asp:Content>
