<%@ Page Title="Learn to write Japanese" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="NihonCloud._Default" %>

<asp:Content ID="HeadBlock" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
/* NihonCloud landing page. One idea: the page is a sheet of Japanese practice paper (a square with a cross).
   Indigo is the only accent. Change --lp-accent here and --nc-primary in nihoncloud.css to re-colour the site. */
:root {
    --lp-accent: #534AB7;
    --lp-accent-dark: #3C3489;
    --lp-accent-soft: rgba(83, 74, 183, .10);
    --lp-ink: #26252B;
    --lp-muted: #5F5E5A;
    --lp-line: #E4E0D6;
    --lp-paper: #FBF9F4;
    --lp-tint: #F3F0FA;
    --lp-sheet: #FFFEFB;
    --lp-guide: #D9D3EC;
    --lp-head: "Segoe UI", system-ui, -apple-system, "Yu Gothic UI", "Yu Gothic", "Meiryo", "Hiragino Sans", "Noto Sans JP", sans-serif;
}

[hidden] { display: none !important; }

/* ---------- type and shared parts ---------- */

.lp-h { font-family: var(--lp-head); font-weight: 700; line-height: 1.12; letter-spacing: -.012em; color: var(--lp-ink); }
h2.lp-h { font-size: clamp(1.9rem, 3.6vw, 2.7rem); margin: 0 0 1rem; }
.lp-body { font-size: 1.12rem; line-height: 1.7; color: var(--lp-muted); max-width: 33rem; margin: 0; }

.lp-section { padding: clamp(3.5rem, 7vw, 6rem) 0; }
.lp-tint { background: var(--lp-tint); }

.lp-actions { display: flex; flex-wrap: wrap; gap: .8rem; margin-top: 1.75rem; align-items: center; }
.lp-actions-center { justify-content: center; }

.lp-btn {
    display: inline-flex; align-items: center; justify-content: center;
    /* 2px of bottom padding lifts the centred letters 1px, since the font sits low in its line */
    min-height: 54px; padding: 0 1.9rem 2px;
    border: 2px solid transparent; border-radius: 999px;
    font-family: inherit; font-size: 1.05rem; font-weight: 700; line-height: 1; text-align: center;
    text-decoration: none; cursor: pointer;
    transition: transform .15s ease, box-shadow .15s ease, background-color .15s ease, border-color .15s ease, color .15s ease;
}
.lp-btn:hover { transform: translateY(-2px); text-decoration: none; }
.lp-btn:active { transform: translateY(0); }
.lp-btn-primary { background: var(--lp-accent); color: #fff; box-shadow: 0 3px 0 var(--lp-accent-dark), 0 14px 24px -14px rgba(60, 52, 137, .9); }
.lp-btn-primary:hover { background: #5B52C4; color: #fff; }
/* Soft-filled, like the quieter buttons on the rest of the site: a light fill and a darker lower edge,
   so next to a filled button it looks the same size */
.lp-btn-ghost { background: #ECE9F8; color: var(--lp-accent-dark); border-color: #ECE9F8; box-shadow: 0 3px 0 #C3BBE6; }
.lp-btn-ghost:hover { background: #E1DCF4; border-color: #E1DCF4; color: var(--lp-accent-dark); }
/* on the lavender band it would almost vanish, so there it is white (same edge and size) */
.lp-tint .lp-btn-ghost { background: #fff; border-color: #fff; }
.lp-tint .lp-btn-ghost:hover { background: #E1DCF4; border-color: #E1DCF4; }
.lp-btn-light { background: #fff; color: var(--lp-accent-dark); box-shadow: 0 3px 0 rgba(0, 0, 0, .25); }
.lp-btn-light:hover { color: var(--lp-accent-dark); }
.lp-btn-small { min-height: 46px; padding: 0 1.35rem 2px; font-size: 1rem; }

.lp-link { font-weight: 700; color: var(--lp-accent); text-decoration: none; border-bottom: 2px solid var(--lp-guide); }
.lp-link:hover { color: var(--lp-accent-dark); border-bottom-color: var(--lp-accent); text-decoration: none; }
.lp-link-light { color: #fff; font-weight: 600; text-decoration: underline; text-underline-offset: 4px; }
.lp-link-light:hover { color: #fff; text-decoration-thickness: 2px; }

/* the practice sheet: white paper, dashed cross, used by every drawing area */
.lp-sheet {
    position: relative;
    background-color: var(--lp-sheet);
    background-image:
        repeating-linear-gradient(to bottom, var(--lp-guide) 0 7px, transparent 7px 14px),
        repeating-linear-gradient(to right, var(--lp-guide) 0 7px, transparent 7px 14px);
    background-size: 1.5px 100%, 100% 1.5px;
    background-position: center, center;
    background-repeat: no-repeat;
    border: 2px solid #CFC8E8;
    border-radius: 14px;
}

.lp-panel {
    background: #fff;
    border: 1px solid var(--lp-line);
    border-radius: 28px;
    padding: 1.5rem;
    box-shadow: 0 1px 0 #fff inset, 0 28px 50px -34px rgba(60, 52, 137, .55);
}

/* ---------- hero ---------- */

.lp-hero {
    position: relative;
    padding: clamp(2.5rem, 6vw, 5rem) 0 clamp(3.5rem, 7vw, 6rem);
    background-color: var(--lp-paper);
    background-image:
        linear-gradient(rgba(83, 74, 183, .07) 1px, transparent 1px),
        linear-gradient(90deg, rgba(83, 74, 183, .07) 1px, transparent 1px);
    background-size: 44px 44px;
    -webkit-mask-image: none;
}
.lp-hero::after {   /* the grid fades out into the page below */
    content: ""; position: absolute; left: 0; right: 0; bottom: 0; height: 40%;
    background: linear-gradient(to bottom, rgba(251, 249, 244, 0), var(--lp-paper));
    pointer-events: none;
}
.lp-hero .container { position: relative; z-index: 1; }

.lp-hero-title { margin: 0 0 1.4rem; font-size: clamp(3rem, 7.4vw, 5.4rem); line-height: 1.04; }
.lp-beat { display: flex; align-items: center; gap: clamp(.7rem, 1.6vw, 1.1rem); }
.lp-beat b {
    flex: none; display: inline-grid; place-items: center;
    width: clamp(1.9rem, 3.4vw, 2.7rem); height: clamp(1.9rem, 3.4vw, 2.7rem); border-radius: 50%;
    background: var(--lp-accent); color: #fff;
    font: 700 clamp(1rem, 1.8vw, 1.35rem)/1 var(--lp-head);
}

.lp-lead { font-size: clamp(1.2rem, 2.1vw, 1.5rem); font-weight: 600; line-height: 1.4; color: var(--lp-ink); max-width: 28rem; margin: 0 0 .7rem; }
.lp-small { font-size: 1.02rem; line-height: 1.7; color: var(--lp-muted); max-width: 30rem; margin: 0; }

.lp-stage { position: relative; max-width: 480px; margin: 0 auto; padding: 1.1rem 1.25rem 1rem; background: #fff; border: 1px solid var(--lp-line); border-radius: 32px; box-shadow: 0 34px 60px -36px rgba(60, 52, 137, .7); }
.lp-stage-top { display: flex; align-items: center; justify-content: space-between; min-height: 2rem; margin-bottom: .8rem; }
.lp-chip { display: inline-block; padding: .25rem .9rem; border-radius: 999px; background: var(--lp-accent-soft); color: var(--lp-accent-dark); font-size: .9rem; font-weight: 700; }
.lp-stage-count { font-size: .9rem; font-weight: 600; color: var(--lp-muted); }

.lp-canvas { aspect-ratio: 1 / 1; overflow: hidden; border-radius: 18px; transition: border-color .2s ease; }
.lp-stage.is-paused .lp-canvas { border-color: var(--lp-accent); }
.lp-hero-box { position: absolute; inset: 0; display: grid; place-items: center; transition: opacity .45s ease; }
.lp-hero-box.is-out { opacity: 0; }
.lp-hero-box svg { display: block; }
.lp-numbers { display: none; }
.lp-fallback { font-family: var(--lp-head); font-size: clamp(6rem, 18vw, 9rem); color: var(--lp-ink); line-height: 1; }

.lp-stage-foot { display: flex; align-items: center; justify-content: space-between; gap: 1rem; margin-top: .9rem; }
.lp-stage-reveal { min-height: 4.4rem; opacity: 0; transform: translateY(6px); transition: opacity .5s ease, transform .5s ease; }
.lp-stage-reveal.is-on { opacity: 1; transform: none; }
.lp-reading { font-family: var(--lp-head); font-size: 2rem; line-height: 1.15; color: var(--lp-accent); }
.lp-meaning { font-size: 1.05rem; color: var(--lp-muted); }
.lp-meaning:empty { display: none; }

.lp-pause {
    flex: none; display: inline-flex; align-items: center; gap: .4rem;
    padding: .45rem 1rem; border: 2px solid var(--lp-guide); border-radius: 999px;
    background: #fff; color: var(--lp-accent-dark); font: 700 .9rem/1 inherit; cursor: pointer;
    transition: border-color .15s ease, background-color .15s ease;
}
.lp-pause:hover { border-color: var(--lp-accent); background: var(--lp-accent-soft); }

/* ---------- try it now ---------- */

.lp-try { text-align: center; padding: 1.75rem; }
.lp-try-box { width: min(100%, 340px); aspect-ratio: 1 / 1; margin: 0 auto; display: grid; place-items: center; overflow: hidden; border-radius: 18px; }
.lp-try-box svg { display: block; touch-action: none; }
.lp-try-status { min-height: 3rem; margin: 1.1rem 0 .25rem; color: var(--lp-muted); font-size: 1.05rem; }
.lp-try-cta { margin-top: .4rem; }

/* ---------- see and hear ---------- */

.lp-hear { display: grid; grid-template-columns: auto 1fr; gap: 1rem 1.75rem; align-items: center; padding: 1.75rem; }
.lp-hear-glyph { display: grid; place-items: center; width: clamp(7rem, 17vw, 9rem); aspect-ratio: 1; font-family: var(--lp-head); font-size: clamp(4.2rem, 11vw, 6rem); line-height: 1; color: var(--lp-ink); }
.lp-hear-meaning { font-family: var(--lp-head); font-size: 1.7rem; line-height: 1.2; color: var(--lp-accent); }
.lp-hear-word { font-size: 1.25rem; margin-top: .3rem; }
.lp-hear-reading { margin-left: .4rem; font-size: .95rem; color: var(--lp-muted); }
.lp-audio-btn {
    grid-column: 1 / -1; display: inline-flex; align-items: center; justify-content: center; gap: .6rem;
    /* same 2px bottom padding as .lp-btn, so the label sits in the middle */
    min-height: 54px; padding: 0 1.5rem 2px; border: 2px solid var(--lp-accent); border-radius: 999px;
    background: var(--lp-accent-soft); color: var(--lp-accent-dark); font-family: inherit; font-size: 1.05rem; font-weight: 700; line-height: 1; text-align: center; cursor: pointer;
    transition: background-color .15s ease, transform .15s ease;
}
.lp-audio-btn:hover { background: rgba(83, 74, 183, .18); transform: translateY(-2px); }
.lp-hear-note { grid-column: 1 / -1; min-height: 1.4rem; margin: 0; font-size: .9rem; color: var(--lp-muted); text-align: center; }

/* ---------- level path ---------- */

.lp-path { position: relative; width: 340px; max-width: 100%; margin: 0 auto; padding: 0; overflow: hidden; }
.lp-path-road { position: absolute; inset: 0; width: 100%; height: 100%; }
.lp-road-open { fill: none; stroke: var(--lp-accent); stroke-width: 10; stroke-linecap: round; }
.lp-road-locked { fill: none; stroke: #CFC9E3; stroke-width: 10; stroke-linecap: round; stroke-dasharray: 1 17; }
.lp-node { position: absolute; display: flex; flex-direction: column; align-items: center; gap: 6px; transform: translate(-50%, -28px); }
.lp-node-dot { display: grid; place-items: center; width: 56px; height: 56px; border-radius: 50%; font-family: var(--lp-head); font-size: 1.4rem; }
.lp-node.is-open .lp-node-dot { background: var(--lp-accent); color: #fff; box-shadow: 0 0 0 7px rgba(83, 74, 183, .16); }
.lp-node.is-locked .lp-node-dot { background: #ECE8F6; color: #8B84C9; }
.lp-node-label { display: flex; flex-direction: column; align-items: center; padding: .1rem .6rem; border-radius: 10px; background: rgba(255, 255, 255, .95); white-space: nowrap; line-height: 1.25; }
.lp-node-label strong { font-size: .9rem; color: var(--lp-ink); }
.lp-node-label small { font-size: .76rem; color: var(--lp-muted); }

/* ---------- flashcard ---------- */

.lp-card-wrap { max-width: 400px; margin: 0 auto; perspective: 1200px; }
.lp-flash { display: block; width: 100%; aspect-ratio: 4 / 3; padding: 0; border: 0; background: none; cursor: pointer; border-radius: 22px; }
.lp-flash-inner { position: relative; display: block; width: 100%; height: 100%; transform-style: preserve-3d; transition: transform .6s cubic-bezier(.4, .2, .2, 1); }
.lp-flash.is-flipped .lp-flash-inner { transform: rotateY(180deg); }
.lp-flash-face {
    position: absolute; inset: 0; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: .5rem; padding: 1rem;
    border: 1px solid var(--lp-line); border-radius: 22px; background: #fff;
    box-shadow: 0 26px 46px -32px rgba(60, 52, 137, .6);
    backface-visibility: hidden; -webkit-backface-visibility: hidden;
}
.lp-flash-back { transform: rotateY(180deg); background: var(--lp-accent); border-color: var(--lp-accent); color: #fff; }
.lp-flash-glyph { font-family: var(--lp-head); font-size: 6.2rem; line-height: 1; color: var(--lp-ink); }
.lp-flash-meaning { font-family: var(--lp-head); font-size: 2.2rem; line-height: 1.15; color: #fff; }
.lp-flash-reading { font-size: 1.05rem; color: rgba(255, 255, 255, .85); }
.lp-flash-word { font-size: 1.1rem; color: #fff; }
.lp-flash-hint { font-size: .85rem; color: var(--lp-muted); }
.lp-flash-back .lp-flash-hint { color: rgba(255, 255, 255, .75); }
.lp-flash:focus-visible { outline-offset: 5px; }

/* ---------- preview strip ---------- */

.lp-tiles { display: grid; grid-template-columns: repeat(auto-fill, minmax(112px, 1fr)); gap: 1rem; margin: 1.75rem 0 0; padding: 0; list-style: none; }
.lp-tile {
    display: flex; flex-direction: column; align-items: center; justify-content: center; gap: .3rem;
    aspect-ratio: 1; padding: .5rem; border: 2px solid #CFC8E8; border-radius: 12px; background: var(--lp-sheet);
    color: var(--lp-ink); text-align: center; text-decoration: none;
    box-shadow: 0 3px 0 #CFC8E8;
    transition: transform .15s ease, border-color .15s ease, box-shadow .15s ease;
}
.lp-tile:hover { transform: translateY(-3px); border-color: var(--lp-accent); box-shadow: 0 6px 0 var(--lp-accent); color: var(--lp-ink); text-decoration: none; }
.lp-tile-sym { font-family: var(--lp-head); font-size: 2.7rem; line-height: 1; }
.lp-tile-hint { font-size: .82rem; color: var(--lp-muted); line-height: 1.25; }
.lp-tile.is-open { cursor: default; }
.lp-tile.is-open:hover { transform: none; border-color: #CFC8E8; box-shadow: 0 3px 0 #CFC8E8; }
.lp-tile.is-locked { background: transparent; border-style: dashed; box-shadow: none; }
.lp-tile.is-locked:hover { box-shadow: none; transform: translateY(-2px); }
.lp-lock { color: #8B84C9; }
.lp-tile.is-more { border-style: solid; border-color: var(--lp-accent); background: #fff; }
.lp-tile-more { font-family: var(--lp-head); font-size: 1.8rem; line-height: 1; color: var(--lp-accent); }

/* ---------- numbers ---------- */

.lp-stats { background: #fff; border-top: 1px solid var(--lp-line); padding: clamp(2.75rem, 5vw, 4rem) 0; }
.lp-stat-list { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); margin: 0; padding: 0; list-style: none; text-align: center; }
.lp-stat { padding: .5rem 1rem; }
.lp-stat + .lp-stat { border-left: 1px solid var(--lp-line); }
.lp-stat-num { display: block; font-family: var(--lp-head); font-size: clamp(2.6rem, 5.5vw, 3.8rem); line-height: 1.1; color: var(--lp-accent); }
.lp-stat-label { display: block; margin-top: .3rem; color: var(--lp-muted); }

/* ---------- closing ---------- */

.lp-closing { padding: clamp(3.75rem, 7vw, 6rem) 0; background: var(--lp-accent-dark); color: #fff; }
.lp-closing .lp-h { color: #fff; font-size: clamp(2rem, 4.2vw, 3rem); margin: 0 0 .4rem; }
.lp-closing .lp-actions { margin-top: 1.75rem; flex-direction: column; gap: 1.1rem; }
main:has(.lp-closing) .body-content { padding-bottom: 0; }
main:has(.lp-closing) + footer .nc-footer { border-top: 0; margin-top: 0; }

/* ---------- small screens ---------- */

/* The wide gap between columns reaches past the container's edge, so it is only kept where the page has room for it */
@media (max-width: 1199.98px) { .row.g-5 { --bs-gutter-x: 1.5rem; } }

@media (max-width: 575.98px) {
    .lp-stage { border-radius: 26px; padding: .9rem; }
    .lp-hear { grid-template-columns: 1fr; justify-items: center; text-align: center; }
    .lp-actions .lp-btn { flex: 1 1 100%; }
    .lp-tiles { grid-template-columns: repeat(3, 1fr); gap: .7rem; }
    .lp-tile-sym { font-size: 2.2rem; }
    .lp-stat + .lp-stat { border-left: 0; border-top: 1px solid var(--lp-line); }
    .lp-stat { padding: 1.1rem 0; }
}

@media (prefers-reduced-motion: reduce) {
    .lp-btn, .lp-tile, .lp-audio-btn, .lp-pause { transition: none; }
    .lp-btn:hover, .lp-tile:hover, .lp-audio-btn:hover { transform: none; }
    .lp-hero-box, .lp-stage-reveal, .lp-flash-inner { transition: none; }
}
    </style>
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
                            <div class="lp-hear-word" lang="ja"><asp:Literal ID="litHearWord" runat="server" /></div>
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
                    <asp:Literal ID="litPath" runat="server" />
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
                <asp:Literal ID="litTiles" runat="server" />
            </div>
        </div>
    </section>

    <%-- ============ 6. STATS ============ --%>
    <section id="secStats" runat="server" class="lp-section lp-stats" aria-label="NihonCloud in numbers">
        <div class="container">
            <asp:Literal ID="litStats" runat="server" />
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






