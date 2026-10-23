<%@ Page Title="Quiz" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Quiz.aspx.cs" Inherits="NihonCloud.Member.Quiz" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-warning d-block" Visible="false" />

    <asp:MultiView ID="mvQuiz" runat="server" ActiveViewIndex="0">

        <%-- View 0: choose a level and a mode --%>
        <asp:View ID="vStart" runat="server">
            <h2>Quiz</h2>
            <p class="text-muted">Choose a level. Reach the pass mark on your current level to unlock the next one.</p>
            <div class="row"><div class="col-md-5">
                <div class="mb-3">
                    <asp:Label runat="server" AssociatedControlID="ddlLevel" Text="Level" />
                    <asp:DropDownList ID="ddlLevel" runat="server" CssClass="form-select"
                        DataTextField="LevelName" DataValueField="LevelID" />
                </div>
                <div class="mb-3">
                    <asp:RadioButtonList ID="rblMode" runat="server" RepeatLayout="Flow">
                        <asp:ListItem Value="Level" Selected="True" Text="Level quiz (counts towards unlocking the next level)" />
                        <asp:ListItem Value="Mistakes" Text="Mistakes review (only characters you got wrong before)" />
                    </asp:RadioButtonList>
                </div>
                <asp:Button ID="btnStart" runat="server" Text="Start quiz" CssClass="btn btn-primary"
                    CausesValidation="false" OnClick="btnStart_Click" />
            </div></div>
        </asp:View>

        <%-- View 1: answer the questions --%>
        <asp:View ID="vQuestions" runat="server">
            <h2><asp:Literal ID="litTitle" runat="server" /></h2>
            <p class="text-muted">Answer every question, then submit.</p>

            <asp:Repeater ID="rptQuestions" runat="server" OnItemDataBound="rptQuestions_ItemDataBound">
                <ItemTemplate>
                    <div class="card mb-3">
                        <div class="card-body">
                            <asp:HiddenField ID="hfNo" runat="server" Value='<%# Eval("QuestionNo") %>' />
                            <p class="fw-semibold mb-2"><span class="text-muted"><%# Eval("QuestionNo") %>.</span> <%#: Eval("Prompt") %></p>
                            <asp:RadioButtonList ID="rblAnswer" runat="server" RepeatLayout="Flow" />
                            <%-- not d-block: its !important would keep the hidden message showing --%>
                            <div><asp:RequiredFieldValidator ID="rfvAnswer" runat="server" ControlToValidate="rblAnswer"
                                ErrorMessage="Choose an answer." Display="Dynamic" CssClass="text-danger small" /></div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <asp:Button ID="btnSubmit" runat="server" Text="Submit answers" CssClass="btn btn-primary" OnClick="btnSubmit_Click" />
        </asp:View>
    </asp:MultiView>
</asp:Content>
