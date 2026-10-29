<%@ Page Title="Practice" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Practice.aspx.cs" Inherits="NihonCloud.Member.Practice" %>

<asp:Content ID="PracticeContent" ContentPlaceHolderID="MainContent" runat="server">

    <div class="nc-page-head">
        <h1>Today</h1>
        <p>Hello, <asp:Literal ID="litName" runat="server" />. <asp:Literal ID="litLead" runat="server" /></p>
    </div>

    <%-- streak, today's progress, level progress --%>
    <div class="row g-3 mb-4">
        <asp:Literal ID="litStats" runat="server" />
    </div>

    <%-- today's practice: says how many, not which ones --%>
    <section class="nc-panel mb-4" aria-labelledby="pcTitle">
        <div class="d-flex flex-wrap align-items-center justify-content-between gap-3">
            <div>
                <h2 id="pcTitle" class="h5 mb-1"><asp:Literal ID="litHubTitle" runat="server" /></h2>
                <p class="text-muted mb-0"><asp:Literal ID="litHubText" runat="server" /></p>
            </div>
            <div class="d-flex flex-wrap align-items-center gap-2">
                <label for="<%= ddlNewFrom.ClientID %>" class="small text-muted mb-0">New from</label>
                <asp:DropDownList ID="ddlNewFrom" runat="server" CssClass="form-select form-select-sm w-auto"
                    ToolTip="Which level new characters come from. Automatic goes in order: hiragana, katakana, then kanji."
                    AutoPostBack="true" OnSelectedIndexChanged="ddlNewFrom_SelectedIndexChanged" />
                <label for="<%= ddlGoal.ClientID %>" class="small text-muted mb-0 ms-2">Per day</label>
                <asp:DropDownList ID="ddlGoal" runat="server" CssClass="form-select form-select-sm w-auto"
                    AutoPostBack="true" OnSelectedIndexChanged="ddlGoal_SelectedIndexChanged">
                    <asp:ListItem Value="10">10 cards</asp:ListItem>
                    <asp:ListItem Value="15">15 cards</asp:ListItem>
                    <asp:ListItem Value="20">20 cards</asp:ListItem>
                </asp:DropDownList>
            </div>
        </div>
        <div class="mt-3">
            <asp:Literal ID="litStart" runat="server" />
        </div>
        <p class="small text-muted mt-2 mb-0">New from: Automatic goes in order. Pick a level to learn its characters first. A change applies today if you haven't started, otherwise from tomorrow.</p>
    </section>

    <asp:Literal ID="litWeak" runat="server" />

    <h2 class="h5 mb-3">Practice another way</h2>
    <div class="row g-3 mb-4">
        <asp:Literal ID="litTools" runat="server" />
    </div>

</asp:Content>



