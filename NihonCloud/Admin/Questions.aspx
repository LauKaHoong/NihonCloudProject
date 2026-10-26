<%@ Page Title="Manage quiz questions" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Questions.aspx.cs" Inherits="NihonCloud.Admin.Questions" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-admin">
        <a runat="server" href="~/Admin/Dashboard" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Back to dashboard</a>
        <div class="nc-page-head">
            <h1>Manage quiz questions</h1>
            <p>Turn the generated question types on or off, and add your own questions.</p>
        </div>

        <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-success d-block" Visible="false" EnableViewState="false" />

        <%-- the question types the quiz builds from the character data --%>
        <h2 class="h5 mb-1">Question types</h2>
        <p class="small text-muted">The quiz writes these questions itself from each character's data.</p>
        <div class="nc-table-wrap mb-5">
            <asp:GridView ID="gvTypes" runat="server" AutoGenerateColumns="false" CssClass="table table-hover mb-0" GridLines="None"
                OnRowCommand="gvTypes_RowCommand">
                <Columns>
                    <asp:BoundField DataField="TypeName" HeaderText="Type" ItemStyle-CssClass="fw-bold" />
                    <asp:BoundField DataField="AppliesTo" HeaderText="For" />
                    <asp:BoundField DataField="PromptTemplate" HeaderText="Question asked" />
                    <asp:TemplateField HeaderText="Status">
                        <ItemTemplate>
                            <span class='badge <%# (bool)Eval("IsEnabled") ? "nc-badge-good" : "nc-badge-bad" %>'><%# (bool)Eval("IsEnabled") ? "On" : "Off" %></span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField>
                        <ItemStyle CssClass="text-end text-nowrap" />
                        <ItemTemplate>
                            <asp:Button runat="server" CommandName="ToggleType" CommandArgument='<%# Eval("TypeID") %>'
                                Text='<%# (bool)Eval("IsEnabled") ? "Turn off" : "Turn on" %>'
                                CssClass="btn btn-outline-secondary btn-sm" CausesValidation="false" />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </div>

        <div class="d-flex flex-wrap justify-content-between align-items-end gap-2 mb-2">
            <div>
                <h2 class="h5 mb-1">Custom questions</h2>
                <p class="small text-muted mb-0">Questions written by an admin, with four options each. Up to a third of each quiz is drawn from the enabled ones for its level.</p>
            </div>
            <a runat="server" href="~/Admin/QuestionEdit" class="btn btn-primary">Add question</a>
        </div>

        <asp:Panel ID="pnlFilter" runat="server" DefaultButton="btnFilter" CssClass="nc-panel nc-panel-tint mb-3">
            <div class="row g-2">
                <div class="col-12 col-md-auto">
                    <asp:Label runat="server" AssociatedControlID="ddlLevel" CssClass="visually-hidden" Text="Level" />
                    <asp:DropDownList ID="ddlLevel" runat="server" CssClass="form-select"
                        DataTextField="LevelName" DataValueField="LevelID" AppendDataBoundItems="true">
                        <asp:ListItem Value="" Text="All levels" />
                    </asp:DropDownList>
                </div>
                <div class="col-auto">
                    <asp:Button ID="btnFilter" runat="server" Text="Show" CssClass="btn btn-primary"
                        CausesValidation="false" OnClick="btnFilter_Click" />
                </div>
            </div>
        </asp:Panel>

        <p class="text-muted"><asp:Literal ID="litCount" runat="server" /></p>

        <asp:Panel ID="pnlTable" runat="server" CssClass="nc-table-wrap mb-4">
            <asp:GridView ID="gvQuestions" runat="server" AutoGenerateColumns="false" CssClass="table table-hover mb-0" GridLines="None"
                AllowPaging="true" PageSize="20" OnPageIndexChanging="gvQuestions_PageIndexChanging"
                OnRowCommand="gvQuestions_RowCommand">
                <PagerStyle CssClass="nc-pager" />
                <Columns>
                    <asp:BoundField DataField="QuestionText" HeaderText="Question" />
                    <asp:BoundField DataField="CorrectAnswer" HeaderText="Correct answer" />
                    <asp:BoundField DataField="LevelName" HeaderText="Level" />
                    <asp:TemplateField HeaderText="Character">
                        <ItemTemplate><span lang="ja"><%#: Eval("Symbol") == DBNull.Value ? "-" : Eval("Symbol") %></span></ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField HeaderText="Status">
                        <ItemTemplate>
                            <span class='badge <%# (bool)Eval("IsEnabled") ? "nc-badge-good" : "nc-badge-bad" %>'><%# (bool)Eval("IsEnabled") ? "On" : "Off" %></span>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:TemplateField>
                        <ItemStyle CssClass="text-end text-nowrap" />
                        <ItemTemplate>
                            <a href='<%# ResolveUrl("~/Admin/QuestionEdit?id=" + Eval("QuestionID")) %>' class="btn btn-outline-secondary btn-sm me-1">Edit</a>
                            <asp:Button runat="server" CommandName="DeleteQuestion" CommandArgument='<%# Eval("QuestionID") %>'
                                Text="Delete" CssClass="btn btn-outline-danger btn-sm" CausesValidation="false"
                                OnClientClick="return confirm('Delete this question? This cannot be undone.');" />
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
        </asp:Panel>
    </div>
</asp:Content>
