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
                <%-- kanji only: on'yomi and kun'yomi, each when the character has one --%>
                <p class="mb-3">
                    <asp:PlaceHolder ID="phOnyomi" runat="server" Visible="false">On'yomi: <span lang="ja"><asp:Literal ID="litOnyomi" runat="server" Mode="Encode" /></span> (<asp:Literal ID="litOnyomiRomaji" runat="server" Mode="Encode" />)<br /></asp:PlaceHolder>
                    <asp:PlaceHolder ID="phKunyomi" runat="server" Visible="false">Kun'yomi: <span lang="ja"><asp:Literal ID="litKunyomi" runat="server" Mode="Encode" /></span> (<asp:Literal ID="litKunyomiRomaji" runat="server" Mode="Encode" />)</asp:PlaceHolder>
                </p>
                <button type="button" class="btn btn-outline-primary btn-sm" onclick="NihonAudio.play(writing.audio, writing.reading)">Hear it</button>

                <asp:Panel ID="pnlExample" runat="server" CssClass="mt-3">
                    <p class="small text-muted mb-1">Example words</p>
                    <ul class="list-unstyled mb-0">
                        <asp:Repeater ID="rptExamples" runat="server">
                            <ItemTemplate>
                                <li class="d-flex align-items-center gap-2 py-2 border-top">
                                    <div class="flex-grow-1">
                                        <div class="fs-4" lang="ja"><%# Highlight(Eval("Word")) %></div>
                                        <div class="small"><%#: Eval("Detail") %></div>
                                    </div>
                                    <%-- data-audio is empty when there is no recording; nihon-audio.js then says the data-say text --%>
                                    <button type="button" class="btn btn-outline-primary btn-sm flex-shrink-0"
                                        data-audio='<%#: Eval("Audio") %>' data-say='<%#: Eval("Say") %>' aria-label='<%#: "Hear " + Eval("Word") %>'>
                                        <svg viewBox="0 0 24 24" width="18" height="18" aria-hidden="true" focusable="false">
                                            <path d="M4 9v6h4l5 4V5L8 9H4z" fill="currentColor"/>
                                            <path d="M16 8.5a5 5 0 0 1 0 7M18.5 6a8.5 8.5 0 0 1 0 12" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
                                        </svg>
                                    </button>
                                </li>
                            </ItemTemplate>
                        </asp:Repeater>
                    </ul>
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
                <div id="watchBox" class="stroke-box nc-sheet nc-stroke-watch mx-auto"></div>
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
                <div id="box1" class="stroke-box nc-sheet nc-stroke-practice mx-auto"></div>
                <div id="status1" class="small text-muted mt-2"></div>
            </div>
        </div>
        <div class="col-md-4">
            <div class="nc-panel">
                <div class="fw-semibold mb-2">2 &middot; Guided</div>
                <div id="box2" class="stroke-box nc-sheet nc-stroke-practice mx-auto"></div>
                <div id="status2" class="small text-muted mt-2"></div>
            </div>
        </div>
        <div class="col-md-4">
            <div class="nc-panel">
                <div class="fw-semibold mb-2">3 &middot; Memory</div>
                <div id="box3" class="stroke-box nc-sheet nc-stroke-practice mx-auto"></div>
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


