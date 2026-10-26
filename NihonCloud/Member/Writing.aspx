<%@ Page Title="Writing" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Writing.aspx.cs" Inherits="NihonCloud.Member.Writing" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-warning d-block" Visible="false" />

    <asp:MultiView ID="mvWriting" runat="server" ActiveViewIndex="0">

        <%-- View 0: choose a character --%>
        <asp:View ID="vChoose" runat="server">
            <div class="nc-page-head">
                <h1>Writing</h1>
                <p>Choose a character. You can practise any level you have unlocked.</p>
            </div>
            <div class="mb-3 col-md-4">
                <asp:Label runat="server" AssociatedControlID="ddlLevel" CssClass="form-label" Text="Level" />
                <asp:DropDownList ID="ddlLevel" runat="server" CssClass="form-select" AutoPostBack="true"
                    DataTextField="LevelName" DataValueField="LevelID"
                    OnSelectedIndexChanged="ddlLevel_SelectedIndexChanged" />
            </div>
            <asp:Repeater ID="rptCharacters" runat="server">
                <HeaderTemplate><div class="nc-card-grid"></HeaderTemplate>
                <ItemTemplate>
                    <a class="nc-tile nc-card-tile"
                       href='<%# ResolveUrl("~/Member/Writing?id=" + Eval("CharacterID")) %>'>
                        <span class="nc-tile-glyph" lang="ja"><%#: Eval("Symbol") %></span>
                        <span class="nc-tile-sub"><%#: Eval("Hint") %></span>
                    </a>
                </ItemTemplate>
                <FooterTemplate></div></FooterTemplate>
            </asp:Repeater>
        </asp:View>

        <%-- View 1: practise one character --%>
        <asp:View ID="vPractice" runat="server">
            <a runat="server" href="~/Member/Writing" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Back to all characters</a>

            <div class="row g-3 align-items-stretch">
                <div class="col-md-5">
                    <section class="nc-panel h-100">
                        <div class="display-1 mb-1" lang="ja"><asp:Literal ID="litSymbol" runat="server" /></div>
                        <p class="text-muted mb-2"><asp:Literal ID="litTypeLevel" runat="server" /></p>
                        <p class="fs-4 mb-1"><asp:Literal ID="litMeaning" runat="server" /></p>
                        <p class="mb-3"><asp:Literal ID="litReadings" runat="server" /></p>
                        <button type="button" class="btn btn-outline-primary btn-sm" onclick="NihonAudio.play(writing.audio, writing.reading)">Hear it</button>

                        <asp:Panel ID="pnlExample" runat="server" CssClass="mt-3">
                            <p class="small text-muted mb-1">Example words</p>
                            <ul class="list-unstyled mb-0"><asp:Literal ID="litExamples" runat="server" /></ul>
                        </asp:Panel>

                        <div class="mt-3 d-flex gap-2">
                            <asp:HyperLink ID="lnkPrevious" runat="server" CssClass="btn btn-outline-secondary btn-sm">&larr; Previous</asp:HyperLink>
                            <asp:HyperLink ID="lnkNext" runat="server" CssClass="btn btn-outline-secondary btn-sm">Next &rarr;</asp:HyperLink>
                        </div>
                        <asp:HyperLink ID="lnkForum" runat="server" CssClass="d-inline-block small mt-3">Questions about this character? Ask in the forum</asp:HyperLink>
                    </section>
                </div>

                <div class="col-md-7">
                    <section class="nc-panel nc-panel-tint h-100 text-center">
                        <h2 class="h6 text-muted mb-2">Stroke order</h2>
                        <div id="watchBox" class="stroke-box nc-sheet mx-auto" style="width: 260px; height: 260px;"></div>
                        <div class="mt-3 d-flex gap-2 justify-content-center">
                            <button type="button" class="btn btn-primary" onclick="watch.play()">Play strokes</button>
                            <button type="button" class="btn btn-outline-primary" onclick="watch.nextStroke(showStep)">Next stroke</button>
                        </div>
                        <p id="watchStatus" class="small text-muted mt-2 mb-0"></p>
                    </section>
                </div>
            </div>

            <h2 class="h4 mt-4">Practise</h2>
            <p class="text-muted">Box 1 shows the outline. Box 2 hides it. Box 3 is from memory, with no hints.</p>
            <div class="row g-3 text-center">
                <div class="col-md-4">
                    <div class="nc-panel">
                        <div class="fw-semibold mb-2">1 &middot; Trace</div>
                        <div id="box1" class="stroke-box nc-sheet mx-auto" style="width: 200px; height: 200px;"></div>
                        <div id="status1" class="small text-muted mt-2"></div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="nc-panel">
                        <div class="fw-semibold mb-2">2 &middot; Guided</div>
                        <div id="box2" class="stroke-box nc-sheet mx-auto" style="width: 200px; height: 200px;"></div>
                        <div id="status2" class="small text-muted mt-2"></div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="nc-panel">
                        <div class="fw-semibold mb-2">3 &middot; Memory</div>
                        <div id="box3" class="stroke-box nc-sheet mx-auto" style="width: 200px; height: 200px;"></div>
                        <div id="status3" class="small text-muted mt-2"></div>
                    </div>
                </div>
            </div>

            <div id="result" class="alert mt-4 d-none"></div>
            <button type="button" id="btnAgain" class="btn btn-secondary d-none" onclick="startPractice()">Try again</button>
        </asp:View>
    </asp:MultiView>

    <script src='<%= ResolveUrl("~/Scripts/hanzi-writer.min.js") %>'></script>
    <script src='<%= ResolveUrl("~/Scripts/nihon-stroke.js") %>'></script>
    <script src='<%= ResolveUrl("~/Scripts/nihon-audio.js") %>'></script>
    <asp:Literal ID="litScriptData" runat="server" />
    <script src='<%= ResolveUrl("~/Scripts/writing-practice.js") %>'></script>
</asp:Content>


