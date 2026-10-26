<%@ Page Title="Quiz" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Quiz.aspx.cs" Inherits="NihonCloud.Member.Quiz" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-warning d-block" Visible="false" />

    <asp:MultiView ID="mvQuiz" runat="server" ActiveViewIndex="0">

        <%-- View 0: choose a level and a mode --%>
        <asp:View ID="vStart" runat="server">
            <div class="nc-page-head">
                <h1>Quiz</h1>
                <p>Choose a level. Right answers make characters stronger; the next level unlocks when enough characters on your current level are strong.</p>
            </div>
            <div class="row"><div class="col-lg-6">
                <asp:Panel runat="server" CssClass="nc-panel" DefaultButton="btnStart">
                    <div class="mb-3">
                        <asp:Label runat="server" AssociatedControlID="ddlLevel" CssClass="form-label" Text="Level" />
                        <asp:DropDownList ID="ddlLevel" runat="server" CssClass="form-select"
                            DataTextField="LevelName" DataValueField="LevelID" />
                    </div>
                    <fieldset class="mb-3">
                        <legend class="form-label fs-6">Mode</legend>
                        <asp:RadioButtonList ID="rblMode" runat="server" RepeatLayout="Flow" CssClass="nc-choice-list">
                            <asp:ListItem Value="Level" Selected="True" Text="Level quiz (characters from the whole level)" />
                            <asp:ListItem Value="Mistakes" Text="Mistakes review (only characters you got wrong before)" />
                        </asp:RadioButtonList>
                    </fieldset>
                    <asp:Button ID="btnStart" runat="server" Text="Start quiz" CssClass="btn btn-primary"
                        CausesValidation="false" OnClick="btnStart_Click" />
                </asp:Panel>
            </div></div>
        </asp:View>

        <%-- View 1: answer the questions --%>
        <asp:View ID="vQuestions" runat="server">
            <a runat="server" href="~/Member/Quiz" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Choose another quiz</a>
            <div class="nc-page-head">
                <h1><asp:Literal ID="litTitle" runat="server" /></h1>
                <p>Answer every question, then submit.</p>
            </div>

            <asp:Repeater ID="rptQuestions" runat="server" OnItemDataBound="rptQuestions_ItemDataBound">
                <ItemTemplate>
                    <section class="nc-panel mb-3">
                        <asp:HiddenField ID="hfNo" runat="server" Value='<%# Eval("QuestionNo") %>' />
                        <p class="fw-semibold mb-2"><span class="text-muted"><%# Eval("QuestionNo") %>.</span> <span lang="ja"><%#: Eval("Prompt") %></span></p>
                        <asp:RadioButtonList ID="rblAnswer" runat="server" RepeatLayout="Flow" CssClass="nc-choice-list" lang="ja" />
                        <%-- not d-block: its !important would keep the hidden message showing --%>
                        <div><asp:RequiredFieldValidator ID="rfvAnswer" runat="server" ControlToValidate="rblAnswer"
                            ErrorMessage="Choose an answer." Display="Dynamic" CssClass="text-danger small" /></div>
                    </section>
                </ItemTemplate>
            </asp:Repeater>

            <asp:Button ID="btnSubmit" runat="server" Text="Submit answers" CssClass="btn btn-primary" OnClick="btnSubmit_Click" />
        </asp:View>
    </asp:MultiView>
</asp:Content>
