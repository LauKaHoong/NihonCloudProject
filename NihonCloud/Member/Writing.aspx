<%@ Page Title="Writing" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Writing.aspx.cs" Inherits="NihonCloud.Member.Writing" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <%-- One character: see it, hear it, write it. Characters are chosen in the Library. --%>
    <asp:HyperLink ID="lnkBack" runat="server" CssClass="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Back to the library</asp:HyperLink>

    <div class="row g-3 align-items-stretch">
        <div class="col-md-5">
            <section class="nc-panel h-100">
                <h1 class="display-1 mb-1" lang="ja"><asp:Literal ID="litSymbol" runat="server" /></h1>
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

    <h2 class="h4 mt-4">Practice</h2>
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
    <%-- whether the finished practice was saved to the member's progress --%>
    <p id="saveStatus" class="small text-muted" aria-live="polite"></p>
    <button type="button" id="btnAgain" class="btn btn-secondary d-none" onclick="startPractice()">Try again</button>

    <script src='<%= ResolveUrl("~/Scripts/hanzi-writer.min.js") %>'></script>
    <script src='<%= ResolveUrl("~/Scripts/nihon-stroke.js") %>'></script>
    <script src='<%= ResolveUrl("~/Scripts/nihon-audio.js") %>'></script>
    <asp:Literal ID="litScriptData" runat="server" />
    <%-- ?v= changes whenever the file is saved, so browsers never keep running an old copy --%>
    <script src='<%= ResolveUrl("~/Scripts/writing-practice.js") %>?v=<%= System.IO.File.GetLastWriteTimeUtc(Server.MapPath("~/Scripts/writing-practice.js")).Ticks %>'></script>
</asp:Content>


