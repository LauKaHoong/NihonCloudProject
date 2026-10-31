<%@ Page Title="Learn to write Japanese" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="NihonCloud._Default" %>

<asp:Content ID="HeadBlock" ContentPlaceHolderID="HeadContent" runat="server">
    <asp:PlaceHolder runat="server">
        <link href="<%: NihonCloud.StyleSheet.Url("~/Content/landing.css") %>" rel="stylesheet" />
    </asp:PlaceHolder>
</asp:Content>

<%-- The landing page uses the full-width area of the master page, so its bands can run edge to edge --%>
<asp:Content ID="FullBlock" ContentPlaceHolderID="FullWidth" runat="server">
    <%-- ============ 2. HERO ============ --%>
    <section class="lp-hero" aria-labelledby="lpTitle">

        <div class="container">
            <div class="row align-items-center g-5">
                <div class="col-lg-6">
                    <h1 id="lpTitle" class="lp-h lp-hero-title">
                        <span class="lp-beat"><b>1</b>See it.</span>
                        <span class="lp-beat"><b>2</b>Hear it.</span>
                        <span class="lp-beat"><b>3</b>Write it.</span>
                    </h1>
                    <p class="lp-lead">Learn to write Japanese by hand, one stroke at a time.</p>
                    <p class="lp-small"><asp:Literal ID="litHeroSub" runat="server" /></p>

                    <div id="divHeroGuest" runat="server" class="lp-actions">
                        <a runat="server" href="~/Register" class="lp-btn lp-btn-primary">Register free</a>
                        <a runat="server" href="~/Login" class="lp-btn lp-btn-ghost">Log in</a>
                    </div>
                    <div id="divHeroMember" runat="server" visible="false" class="lp-actions">
                        <a runat="server" href="~/Member/Practice" class="lp-btn lp-btn-primary">Go to Practice</a>
                    </div>
                </div>

                <div class="col-lg-6">
                    <div id="lpStage" class="lp-stage" aria-label="Characters drawing themselves, stroke by stroke">
                        <div class="lp-stage-top">
                            <span class="lp-chip" id="lpStageType">&nbsp;</span>
                            <span class="lp-stage-count" id="lpStageCount" aria-hidden="true"></span>
                        </div>
                        <div class="lp-sheet lp-canvas" id="lpCanvas">
                            <div id="lpHeroBox" class="lp-hero-box"></div>
                            <div id="lpNumbers" class="lp-numbers" aria-hidden="true"></div>
                            <%-- Shown until the script has loaded, and for anyone who has scripts off --%>
                            <noscript><span class="lp-fallback" lang="ja">日</span></noscript>
                        </div>
                        <div class="lp-stage-foot">
                            <div class="lp-stage-reveal" id="lpReveal" aria-hidden="true">
                                <div class="lp-reading" id="lpReading"></div>
                                <div class="lp-meaning" id="lpMeaning"></div>
                            </div>
                            <button type="button" id="lpPause" class="lp-pause" aria-pressed="false">Pause</button>
                        </div>
                        <p class="visually-hidden" id="lpLive" aria-live="polite"></p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <%-- ============ 3. TRY IT NOW ============ --%>
    <section class="lp-section lp-tint" id="try" aria-labelledby="lpTryTitle">
        <div class="container">
            <div class="row align-items-center g-5">
                <div class="col-lg-5">
                    <h2 id="lpTryTitle" class="lp-h">Try it now</h2>
                    <p class="lp-body">Trace the faint outline with your finger or mouse. Wrong strokes won’t count, and you’ll get a hint if you’re stuck.</p>
                    <div class="lp-actions">
                        <button type="button" id="lpTryAgain" class="lp-btn lp-btn-ghost lp-btn-small">Start over</button>
                        <button type="button" id="lpTryNext" class="lp-btn lp-btn-ghost lp-btn-small">Try another</button>
                    </div>
                </div>
                <div class="col-lg-7">
                    <div class="lp-panel lp-try">
                        <div id="lpTryBox" class="lp-sheet lp-try-box"></div>
                        <p class="lp-try-status" id="lpTryStatus" aria-live="polite">Loading the canvas…</p>
                        <div class="lp-try-cta" id="lpTryCta" hidden>
                            <a runat="server" href="~/Register" class="lp-btn lp-btn-primary">Register free to keep going</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <%-- ============ 4a. SEE AND HEAR (text left, demo right) ============ --%>
    <section id="bandHear" runat="server" class="lp-section" aria-labelledby="lpHearTitle">
        <div class="container">
            <div class="row align-items-center g-5">
                <div class="col-lg-6">
                    <h2 id="lpHearTitle" class="lp-h">Every character, drawn and spoken</h2>
                    <p class="lp-body"><asp:Literal ID="litHearText" runat="server" /></p>
                </div>
                <div class="col-lg-6">
                    <div class="lp-panel lp-hear">
                        <div class="lp-sheet lp-hear-glyph" lang="ja"><asp:Literal ID="litHearSymbol" runat="server" /></div>
                        <div class="lp-hear-info">
                            <div class="lp-hear-meaning"><asp:Literal ID="litHearMeaning" runat="server" /></div>
                            <div class="lp-hear-word" lang="ja"><asp:Literal ID="litHearWord" runat="server" Mode="Encode" /><asp:PlaceHolder ID="phHearReading" runat="server" Visible="false"> <span class="lp-hear-reading"><asp:Literal ID="litHearReading" runat="server" Mode="Encode" /></span></asp:PlaceHolder></div>
                        </div>
                        <button type="button" id="lpHear" class="lp-audio-btn">
                            <svg viewBox="0 0 24 24" width="22" height="22" aria-hidden="true" focusable="false"><path d="M4 9v6h4l5 4V5L8 9H4z" fill="currentColor"/><path d="M16 8.5a5 5 0 0 1 0 7M18.5 6a8.5 8.5 0 0 1 0 12" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
                            <span>Play sound</span>
                        </button>
                        <p class="lp-hear-note" id="lpHearNote" aria-live="polite"></p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <%-- ============ 4b. LEVELS (demo left, text right) ============ --%>
    <section id="bandLevels" runat="server" class="lp-section lp-tint" aria-labelledby="lpLevelsTitle">
        <div class="container">
            <div class="row align-items-center g-5">
                <div class="col-lg-6 order-lg-2">
                    <h2 id="lpLevelsTitle" class="lp-h">Climb one level at a time</h2>
                    <p class="lp-body">Start with hiragana, move on to katakana, then work through kanji grade by grade. Every level is open from day one, so you can start wherever you like and move on when you’re ready.</p>
                </div>
                <div class="col-lg-6 order-lg-1">
                    <%-- a winding road with one numbered stop per level; the sizes and the road come from BuildPath --%>
                    <div class="lp-panel lp-path" style="height:<%: PathHeight %>px" role="list" aria-label="The levels, in order">
                        <svg class="lp-path-road" viewBox="0 0 <%: PathWidth %> <%: PathHeight %>" aria-hidden="true" focusable="false"><path class="lp-road-open" d="<%: RoadPath %>"/></svg>
                        <asp:Repeater ID="rptPath" runat="server">
                            <ItemTemplate>
                                <div class="lp-node is-open" role="listitem" style='left:<%# Eval("Left") %>%;top:<%# Eval("Top") %>px'>
                                    <span class="lp-node-dot" aria-hidden="true"><%# Eval("Number") %></span>
                                    <span class="lp-node-label"><strong><%#: Eval("Name") %></strong><small><%#: Eval("Count") %> characters</small></span>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <%-- ============ 4c. QUIZZES AND FLASHCARDS (text left, demo right) ============ --%>
    <section id="bandCards" runat="server" class="lp-section" aria-labelledby="lpCardsTitle">
        <div class="container">
            <div class="row align-items-center g-5">
                <div class="col-lg-6">
                    <h2 id="lpCardsTitle" class="lp-h">Remember what you learn</h2>
                    <p class="lp-body">Every quiz is freshly made and focuses on characters you haven’t seen yet or have got wrong. Daily practice brings back the ones you find hardest.</p>
                </div>
                <div class="col-lg-6">
                    <div class="lp-card-wrap">
                        <button type="button" id="lpFlash" class="lp-flash" aria-pressed="false" aria-label="Flashcard. Press to turn it over.">
                            <span class="lp-flash-inner">
                                <span class="lp-flash-face lp-flash-front">
                                    <span class="lp-flash-glyph" lang="ja"><asp:Literal ID="litFlashSymbol" runat="server" /></span>
                                    <span class="lp-flash-hint">What does it mean? Tap to flip</span>
                                </span>
                                <span class="lp-flash-face lp-flash-back">
                                    <span class="lp-flash-meaning"><asp:Literal ID="litFlashMeaning" runat="server" /></span>
                                    <span class="lp-flash-reading"><asp:Literal ID="litFlashReading" runat="server" /></span>
                                    <span class="lp-flash-word" lang="ja"><asp:Literal ID="litFlashWord" runat="server" /></span>
                                    <span class="lp-flash-hint">Tap to flip back</span>
                                </span>
                            </span>
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <%-- ============ 5. PREVIEW STRIP ============ --%>
    <section class="lp-section lp-tint" aria-labelledby="lpStripTitle">
        <div class="container">
            <div class="lp-block">
                <h2 id="lpStripTitle" class="lp-h">Take a peek inside</h2>
                <p class="lp-body">Anyone can try these characters. Register free to learn all of hiragana, and every other level whenever you’re ready.</p>
            </div>
            <div class="lp-block">
                <%-- a few kana, then a few kanji --%>
                <asp:Repeater ID="rptTiles" runat="server">
                    <HeaderTemplate><ul class="lp-tiles"></HeaderTemplate>
                    <ItemTemplate>
                        <li>
                            <div class="lp-tile is-open">
                                <span class="lp-tile-sym" lang="ja"><%#: Eval("Symbol") %></span>
                                <span class="lp-tile-hint"><%#: Eval("Hint") %></span>
                            </div>
                        </li>
                    </ItemTemplate>
                    <FooterTemplate></ul></FooterTemplate>
                </asp:Repeater>
                <%-- one button for the whole library --%>
                <p class="mt-4"><a runat="server" href="~/Register" class="lp-btn lp-btn-primary"><asp:Literal ID="litRegisterLabel" runat="server" Mode="Encode" /></a></p>
            </div>
        </div>
    </section>

    <%-- ============ 6. STATS ============ --%>
    <section id="secStats" runat="server" class="lp-section lp-stats" aria-label="NihonCloud in numbers">
        <div class="container">
            <%-- data-count: landing.js counts up to it --%>
            <asp:Repeater ID="rptStats" runat="server">
                <HeaderTemplate><ul class="lp-stat-list"></HeaderTemplate>
                <ItemTemplate>
                    <li class="lp-stat">
                        <span class="lp-stat-num" data-count='<%# Eval("Value") %>'><%#: Eval("Shown") %></span>
                        <span class="lp-stat-label"><%#: Eval("Label") %></span>
                    </li>
                </ItemTemplate>
                <FooterTemplate></ul></FooterTemplate>
            </asp:Repeater>
        </div>
    </section>

    <%-- ============ 7. CLOSING CALL TO ACTION ============ --%>
    <section class="lp-closing" aria-labelledby="lpCloseTitle">
        <div class="container text-center">
            <h2 id="lpCloseTitle" class="lp-h">Ready to write your first character?</h2>
            <div id="divCloseGuest" runat="server" class="lp-actions lp-actions-center">
                <a runat="server" href="~/Register" class="lp-btn lp-btn-light">Register free</a>
                <a runat="server" href="~/Login" class="lp-link-light">I already have an account</a>
            </div>
            <div id="divCloseMember" runat="server" visible="false" class="lp-actions lp-actions-center">
                <a runat="server" href="~/Member/Practice" class="lp-btn lp-btn-light">Go to Practice</a>
            </div>
        </div>
    </section>

    <asp:Literal ID="litData" runat="server" />
    <script src='<%= ResolveUrl("~/Scripts/hanzi-writer.min.js") %>'></script>
    <script src='<%= ResolveUrl("~/Scripts/landing.js") %>'></script>
</asp:Content>






