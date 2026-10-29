<%@ Page Title="Question" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="QuestionEdit.aspx.cs" Inherits="NihonCloud.Admin.QuestionEdit" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-admin">
        <a runat="server" href="~/Admin/Questions" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Back to questions</a>
        <div class="nc-page-head">
            <h1><asp:Literal ID="litHeading" runat="server" /></h1>
            <p>Fields marked * are required. The correct answer is one of the four options.</p>
        </div>

        <asp:Panel ID="pnlForm" runat="server" DefaultButton="btnSave" CssClass="row mb-4">
            <div class="col-lg-8">
                <asp:ValidationSummary runat="server" CssClass="alert alert-danger" HeaderText="Please fix the following:" DisplayMode="BulletList" />

                <section class="nc-panel mb-3">
                    <h2 class="h6 mb-3">Question</h2>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <asp:Label runat="server" AssociatedControlID="ddlLevel" Text="Level *" CssClass="form-label" />
                            <asp:DropDownList ID="ddlLevel" runat="server" CssClass="form-select" AutoPostBack="true"
                                OnSelectedIndexChanged="ddlLevel_SelectedIndexChanged" CausesValidation="false"
                                DataTextField="LevelName" DataValueField="LevelID" AppendDataBoundItems="true">
                                <asp:ListItem Value="" Text="Choose a level" />
                            </asp:DropDownList>
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="ddlLevel" InitialValue=""
                                ErrorMessage="Choose a level." CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                        <div class="col-md-6 mb-3">
                            <asp:Label runat="server" AssociatedControlID="ddlCharacter" Text="About a character (optional)" CssClass="form-label" />
                            <asp:DropDownList ID="ddlCharacter" runat="server" CssClass="form-select" />
                        </div>
                        <div class="col-12">
                            <asp:Label runat="server" AssociatedControlID="txtQuestion" Text="Question *" CssClass="form-label" />
                            <asp:TextBox ID="txtQuestion" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="3" MaxLength="300" style="max-width: 100%;" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtQuestion"
                                ErrorMessage="Question is required." CssClass="invalid-feedback" Display="Dynamic" />
                            <asp:RegularExpressionValidator runat="server" ControlToValidate="txtQuestion"
                                ValidationExpression="^[\s\S]{0,300}$"
                                ErrorMessage="Question must be 300 characters or fewer." CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                    </div>
                </section>

                <section class="nc-panel mb-3">
                    <h2 class="h6 mb-3">Answers</h2>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <asp:Label runat="server" AssociatedControlID="txtA" Text="Option A *" CssClass="form-label" />
                            <asp:TextBox ID="txtA" runat="server" CssClass="form-control" MaxLength="200" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtA"
                                ErrorMessage="Option A is required." CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                        <div class="col-md-6 mb-3">
                            <asp:Label runat="server" AssociatedControlID="txtB" Text="Option B *" CssClass="form-label" />
                            <asp:TextBox ID="txtB" runat="server" CssClass="form-control" MaxLength="200" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtB"
                                ErrorMessage="Option B is required." CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                        <div class="col-md-6 mb-3">
                            <asp:Label runat="server" AssociatedControlID="txtC" Text="Option C *" CssClass="form-label" />
                            <asp:TextBox ID="txtC" runat="server" CssClass="form-control" MaxLength="200" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtC"
                                ErrorMessage="Option C is required." CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                        <div class="col-md-6 mb-3">
                            <asp:Label runat="server" AssociatedControlID="txtD" Text="Option D *" CssClass="form-label" />
                            <asp:TextBox ID="txtD" runat="server" CssClass="form-control" MaxLength="200" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtD"
                                ErrorMessage="Option D is required." CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                        <asp:CustomValidator ID="cvOptions" runat="server"
                            ErrorMessage="The four options must all be different." Display="None" />
                        <div class="col-md-6 mb-3">
                            <asp:Label runat="server" AssociatedControlID="ddlCorrect" Text="Correct answer *" CssClass="form-label" />
                            <asp:DropDownList ID="ddlCorrect" runat="server" CssClass="form-select">
                                <asp:ListItem Value="" Text="Choose the correct option" />
                                <asp:ListItem Value="A" Text="Option A" />
                                <asp:ListItem Value="B" Text="Option B" />
                                <asp:ListItem Value="C" Text="Option C" />
                                <asp:ListItem Value="D" Text="Option D" />
                            </asp:DropDownList>
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="ddlCorrect" InitialValue=""
                                ErrorMessage="Choose the correct answer." CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                    </div>
                    <asp:CheckBox ID="chkEnabled" runat="server" Checked="true" />
                    <asp:Label runat="server" AssociatedControlID="chkEnabled" Text="Use this question in quizzes" CssClass="ms-1" />
                </section>

                <asp:Button ID="btnSave" runat="server" Text="Save" CssClass="btn btn-primary" OnClick="btnSave_Click" />
                <a runat="server" href="~/Admin/Questions" class="btn btn-outline-secondary">Cancel</a>
            </div>
        </asp:Panel>
    </div>

    <script src='<%= ResolveUrl("~/Scripts/nihon-forms.js") %>'></script>
</asp:Content>
