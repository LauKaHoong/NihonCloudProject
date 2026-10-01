<%@ Page Title="" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Writing.aspx.cs" Inherits="NihonCloud.Member.Writing" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-warning d-block" Visible="false" />

    <asp:MultiView ID="mvWriting" runat="server" ActiveViewIndex="0">

        <%-- View 0: choose a character --%>
        <asp:View ID="vChoose" runat="server">
            <h2>Writing practice</h2>
            <p class="text-muted">Choose a character. You can practise any level you have unlocked.</p>
            <div class="mb-3 col-md-4">
                <asp:Label runat="server" AssociatedControlID="ddlLevel" Text="Level" />
                <asp:DropDownList ID="ddlLevel" runat="server" CssClass="form-select" AutoPostBack="true"
                    DataTextField="LevelName" DataValueField="LevelID"
                    OnSelectedIndexChanged="ddlLevel_SelectedIndexChanged" />
            </div>
            <asp:Repeater ID="rptCharacters" runat="server">
                <HeaderTemplate><div class="d-flex flex-wrap gap-2"></HeaderTemplate>
                <ItemTemplate>
                    <a class="btn btn-outline-secondary char-button" lang="ja"
                       href='<%# ResolveUrl("~/Member/Writing?id=" + Eval("CharacterID")) %>'
                       title='<%#: Eval("Hint") %>'><%#: Eval("Symbol") %></a>
                </ItemTemplate>
                <FooterTemplate></div></FooterTemplate>
            </asp:Repeater>
        </asp:View>

        <%-- View 1: practise one character --%>
        <asp:View ID="vPractice" runat="server">
            <p><a runat="server" href="~/Member/Writing">&larr; All characters</a></p>

            <div class="row g-4 align-items-start">
                <div class="col-md-5">
                    <div class="display-1" lang="ja"><asp:Literal ID="litSymbol" runat="server" /></div>
                    <p class="text-muted mb-2"><asp:Literal ID="litTypeLevel" runat="server" /></p>
                    <p class="fs-4 mb-1"><asp:Literal ID="litMeaning" runat="server" /></p>
                    <p class="mb-2"><asp:Literal ID="litReadings" runat="server" /></p>
                    <button type="button" class="btn btn-outline-primary btn-sm" onclick="NihonStroke.speak(writing.reading)">Hear it</button>

                    <asp:Panel ID="pnlExample" runat="server" CssClass="card mt-3">
                        <div class="card-body">
                            <p class="small text-muted mb-1">Example word</p>
                            <p class="fs-3 mb-0" lang="ja"><asp:Literal ID="litExampleWord" runat="server" /></p>
                            <p class="mb-0"><asp:Literal ID="litExampleMeaning" runat="server" /></p>
                        </div>
                    </asp:Panel>

                    <div class="mt-3 d-flex gap-2">
                        <asp:HyperLink ID="lnkPrevious" runat="server" CssClass="btn btn-light">&larr; Previous</asp:HyperLink>
                        <asp:HyperLink ID="lnkNext" runat="server" CssClass="btn btn-light">Next &rarr;</asp:HyperLink>
                    </div>
                </div>

                <div class="col-md-7 text-center">
                    <div id="watchBox" class="stroke-box mx-auto" style="width: 260px; height: 260px;"></div>
                    <div class="mt-2 d-flex gap-2 justify-content-center">
                        <button type="button" class="btn btn-primary" onclick="watch.play()">Play strokes</button>
                        <button type="button" class="btn btn-outline-primary" onclick="watch.nextStroke(showStep)">Next stroke</button>
                    </div>
                    <p id="watchStatus" class="small text-muted mt-1"></p>
                </div>
            </div>

            <h3 class="mt-4">Practise</h3>
            <p class="text-muted">Box 1 shows the outline. Box 2 hides it. Box 3 is from memory, with no hints.</p>
            <div class="row g-3 text-center">
                <div class="col-md-4">
                    <div class="fw-semibold mb-1">1 &middot; Trace</div>
                    <div id="box1" class="stroke-box mx-auto" style="width: 200px; height: 200px;"></div>
                    <div id="status1" class="small text-muted mt-1"></div>
                </div>
                <div class="col-md-4">
                    <div class="fw-semibold mb-1">2 &middot; Guided</div>
                    <div id="box2" class="stroke-box mx-auto" style="width: 200px; height: 200px;"></div>
                    <div id="status2" class="small text-muted mt-1"></div>
                </div>
                <div class="col-md-4">
                    <div class="fw-semibold mb-1">3 &middot; Memory</div>
                    <div id="box3" class="stroke-box mx-auto" style="width: 200px; height: 200px;"></div>
                    <div id="status3" class="small text-muted mt-1"></div>
                </div>
            </div>

            <div id="result" class="alert mt-4 d-none"></div>
            <button type="button" id="btnAgain" class="btn btn-secondary d-none" onclick="startPractice()">Try again</button>
        </asp:View>
    </asp:MultiView>

    <script src="https://cdn.jsdelivr.net/npm/hanzi-writer@3.7.3/dist/hanzi-writer.min.js"></script>
    <script src='<%= ResolveUrl("~/Scripts/nihon-stroke.js") %>'></script>
    <asp:Literal ID="litScriptData" runat="server" />
    <script src='<%= ResolveUrl("~/Scripts/writing-practice.js") %>'></script>
</asp:Content>
