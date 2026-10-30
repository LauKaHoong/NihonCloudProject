<%@ Page Title="Flashcards" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Flashcards.aspx.cs" Inherits="NihonCloud.Member.Flashcards" %>

<asp:Content ID="FlashHead" ContentPlaceHolderID="HeadContent" runat="server">
    <%-- Page-only styles: filters, study bar and the 3D flip. Colours come from the theme tokens in nihoncloud.css. --%>
    <style>
        /* ---------- filters ---------- */
        .fc-filters { padding: 1.1rem 1.25rem; }
        .fc-filters .form-label { font-size: .85rem; font-weight: 600; color: var(--nc-muted); margin-bottom: .3rem; }
        .fc-search { position: relative; }
        .fc-search svg { position: absolute; left: .85rem; top: 50%; transform: translateY(-50%); color: var(--nc-muted); pointer-events: none; z-index: 5; }
        .fc-search .form-control { padding-left: 2.4rem; }
        /* The icon comes first in the group, so Bootstrap squares the box's left corners and joins the button
           to its right edge. Keep both rounded with a small gap; the button's 3px lower edge then lines up
           with the bottom of the box. */
        .fc-search { gap: .5rem; flex-wrap: nowrap; }
        .fc-search > .form-control { border-radius: 10px !important; margin-left: 0 !important; }
        .fc-search > .btn { border-radius: 12px !important; margin-left: 0 !important; margin-bottom: 3px; }

        /* "My progress" chips: a RadioButtonList (input, label, input, label...), each input hidden behind its label */
        .fc-progress-row { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: .75rem; margin-top: 1rem; padding-top: 1rem; border-top: 1px solid var(--nc-border); }
        .fc-chips { position: relative; display: flex; flex-wrap: wrap; gap: .4rem; }
        .fc-chips input { position: absolute; opacity: 0; width: 1px; height: 1px; }
        .fc-chips label { display: inline-flex; align-items: center; gap: .4rem; padding: .35rem .85rem; border: 2px solid var(--nc-guide); border-radius: 999px;
                          background: var(--nc-surface); color: var(--nc-primary-dark); font-size: .9rem; font-weight: 600; cursor: pointer; transition: border-color .15s ease, background-color .15s ease; }
        .fc-chips label:hover { border-color: var(--nc-primary); }
        .fc-chips input:checked + label { background: var(--nc-primary); border-color: var(--nc-primary); color: #fff; }
        .fc-chips input:focus-visible + label { outline: 3px solid var(--nc-primary); outline-offset: 2px; }
        .fc-chips label::before { content: ""; width: .6rem; height: .6rem; border-radius: 50%; background: currentColor; opacity: .35; }
        .fc-chips label:nth-of-type(1)::before { display: none; }
        .fc-chips label:nth-of-type(2)::before { background: var(--nc-guide); opacity: 1; }
        .fc-chips label:nth-of-type(3)::before { background: var(--nc-bad); opacity: 1; }
        .fc-chips label:nth-of-type(4)::before { background: var(--nc-warn); opacity: 1; }
        .fc-chips label:nth-of-type(5)::before { background: var(--nc-good); opacity: 1; }
        .fc-chips input:checked + label::before { background: #fff; }

        /* ---------- study bar ---------- */
        .fc-bar { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: .75rem; margin-bottom: 1.1rem; }
        .fc-count { font-size: 1.1rem; font-weight: 700; color: var(--nc-text); }
        .fc-hint { margin-left: .5rem; font-size: .9rem; color: var(--nc-muted); }
        .fc-tools { display: flex; flex-wrap: wrap; gap: .5rem; }
        .fc-tools .btn[aria-pressed="true"] { background: var(--nc-primary); border-color: var(--nc-primary); color: #fff; --nc-btn-edge: var(--nc-primary-dark); }

        /* ---------- cards ---------- */
        .fc-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(150px, 1fr)); gap: 1rem; }
        .flashcard-container { perspective: 1000px; }
        .flashcard { display: block; width: 100%; aspect-ratio: 4 / 5; position: relative; transform-style: preserve-3d; transition: transform .5s ease;
                     cursor: pointer; border: 0; padding: 0; background: none; border-radius: var(--nc-radius); }
        .flashcard.flipped { transform: rotateY(180deg); }
        .flashcard:focus-visible { outline: 3px solid var(--nc-primary); outline-offset: 4px; }
        /* "Meaning first": every card starts on its back, and flipping shows the character */
        .meaning-first .flashcard { transform: rotateY(180deg); }
        .meaning-first .flashcard.flipped { transform: none; }

        .card-face { position: absolute; inset: 0; backface-visibility: hidden; -webkit-backface-visibility: hidden; border-radius: var(--nc-radius);
                     display: flex; flex-direction: column; justify-content: center; align-items: center; padding: .9rem .75rem; text-align: center; }
        /* front: a square of practice paper, like the writing page */
        .card-front { background-color: var(--nc-sheet); color: var(--nc-text); border: 2px solid var(--nc-guide); box-shadow: 0 4px 0 var(--nc-guide);
                      background-image: linear-gradient(to right, transparent calc(50% - .5px), var(--nc-guide) calc(50% - .5px), var(--nc-guide) calc(50% + .5px), transparent calc(50% + .5px)),
                                        linear-gradient(to bottom, transparent calc(50% - .5px), var(--nc-guide) calc(50% - .5px), var(--nc-guide) calc(50% + .5px), transparent calc(50% + .5px)); }
        .flashcard:hover .card-front { border-color: var(--nc-primary); box-shadow: 0 4px 0 var(--nc-primary); }
        .fc-symbol { font-size: clamp(3.2rem, 9vw, 4.2rem); line-height: 1; color: var(--nc-text); }
        .fc-level { position: absolute; left: 0; right: 0; bottom: .6rem; font-size: .75rem; color: var(--nc-muted); }

        /* progress dot, top right of the front */
        .fc-dot { position: absolute; top: .65rem; right: .65rem; width: .7rem; height: .7rem; border-radius: 50%; }
        .fc-dot.is-new { background: var(--nc-guide); }
        .fc-dot.is-weak { background: var(--nc-bad); }
        .fc-dot.is-learning { background: var(--nc-warn); }
        .fc-dot.is-mastered { background: var(--nc-good); }

        /* back: the answer */
        .card-back { background: var(--nc-primary); color: #fff; transform: rotateY(180deg); box-shadow: 0 4px 0 var(--nc-primary-dark); gap: .35rem; }
        .fc-answer { font-size: 1.35rem; font-weight: 700; line-height: 1.2; overflow-wrap: anywhere; }
        .fc-answer.is-sound { font-size: 2.6rem; line-height: 1; }   /* kana: the romaji is short, so show it big */
        .fc-reading { font-size: .95rem; color: rgba(255, 255, 255, .85); }
        .card-back .fc-level { color: rgba(255, 255, 255, .7); }

        /* nothing to show */
        .fc-empty { text-align: center; padding: 2.5rem 1rem; }
        .fc-empty-glyph { font-size: 3rem; line-height: 1; color: var(--nc-guide); margin-bottom: .75rem; }

        .fc-no-anim .flashcard { transition: none; }
        @media (prefers-reduced-motion: reduce) { .flashcard, .fc-chips label { transition: none; } }
        @media (max-width: 575.98px) {
            .fc-grid { grid-template-columns: repeat(2, 1fr); gap: .75rem; }
            .fc-hint { display: block; margin: .15rem 0 0; }
        }
    </style>
</asp:Content>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-page-head d-flex flex-wrap justify-content-between align-items-end gap-3">
        <div>
            <h1>Flashcards</h1>
            <p>Review characters from any level, or study one of your own decks.</p>
        </div>
        <asp:HyperLink runat="server" NavigateUrl="~/Member/Decks" CssClass="btn btn-outline-primary">Manage my decks</asp:HyperLink>
    </div>

    <%-- filters --%>
    <asp:Panel ID="pnlFilters" runat="server" DefaultButton="btnSearch" CssClass="nc-panel fc-filters mb-4">
        <div class="row g-3 align-items-end">
            <div class="col-12 col-lg-5">
                <asp:Label runat="server" AssociatedControlID="txtSearch" CssClass="form-label" Text="Search" />
                <div class="input-group fc-search">
                    <svg viewBox="0 0 24 24" width="18" height="18" aria-hidden="true" focusable="false"><circle cx="11" cy="11" r="7" fill="none" stroke="currentColor" stroke-width="2"/><path d="M20 20l-4-4" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
                    <asp:TextBox ID="txtSearch" runat="server" ValidateRequestMode="Disabled" CssClass="form-control" MaxLength="30"
                        placeholder="e.g. か, ka or water" />
                    <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-primary"
                        CausesValidation="false" OnClick="btnSearch_Click" />
                </div>
            </div>
            <div class="col-sm-6 col-lg-4">
                <asp:Label runat="server" AssociatedControlID="ddlLevelFilter" CssClass="form-label" Text="Level" />
                <asp:DropDownList ID="ddlLevelFilter" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlFilter_SelectedIndexChanged" />
            </div>
            <div class="col-sm-6 col-lg-3">
                <asp:Label runat="server" AssociatedControlID="ddlDeckFilter" CssClass="form-label" Text="My deck" />
                <asp:DropDownList ID="ddlDeckFilter" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlDeckFilter_SelectedIndexChanged" />
            </div>
        </div>

        <div class="fc-progress-row">
            <div role="group" aria-label="My progress">
                <asp:RadioButtonList ID="rblProgress" runat="server" RepeatLayout="Flow" RepeatDirection="Horizontal" CssClass="fc-chips"
                    AutoPostBack="true" OnSelectedIndexChanged="ddlFilter_SelectedIndexChanged">
                    <asp:ListItem Value="" Text="All cards" Selected="True" />
                    <asp:ListItem Value="new" Text="New to me" />
                    <asp:ListItem Value="weak" Text="Got wrong" />
                    <asp:ListItem Value="learning" Text="Still learning" />
                    <asp:ListItem Value="mastered" Text="Mastered" />
                </asp:RadioButtonList>
            </div>
            <asp:LinkButton ID="btnReset" runat="server" CssClass="btn btn-link btn-sm px-0" CausesValidation="false"
                OnClick="btnReset_Click">Clear all filters</asp:LinkButton>
        </div>
    </asp:Panel>

    <%-- study bar: the count, and tools that work on the cards already shown (no reload) --%>
    <asp:Panel ID="pnlBar" runat="server" CssClass="fc-bar">
        <div>
            <span class="fc-count" aria-live="polite"><asp:Literal ID="litCount" runat="server" /></span>
            <span class="fc-hint">Tap a card to flip it.</span>
        </div>
        <div class="fc-tools">
            <button type="button" class="btn btn-outline-primary btn-sm" id="fcShuffle">Shuffle</button>
            <button type="button" class="btn btn-outline-primary btn-sm" id="fcMeaningFirst" aria-pressed="false">Meaning first</button>
            <button type="button" class="btn btn-outline-secondary btn-sm" id="fcReset">Flip all back</button>
        </div>
    </asp:Panel>

    <asp:Panel ID="pnlEmpty" runat="server" CssClass="nc-panel nc-panel-tint fc-empty" Visible="false">
        <div class="fc-empty-glyph" lang="ja" aria-hidden="true">空</div>
        <p class="mb-0"><asp:Literal ID="litEmpty" runat="server" /></p>
    </asp:Panel>

    <%-- the cards --%>
    <div class="fc-grid" id="fcCards">
        <asp:Repeater ID="rptFlashcards" runat="server">
            <ItemTemplate>
                <div class="flashcard-container">
                    <%-- The face that is turned away is hidden from screen readers (aria-hidden, kept in step by the script below) --%>
                    <button type="button" class="flashcard" aria-pressed="false">
                        <span class="card-face card-front">
                            <span class='fc-dot is-<%# Eval("Progress") %>' title='<%# ProgressLabel(Eval("Progress")) %>' aria-hidden="true"></span>
                            <span class="visually-hidden"><%# ProgressLabel(Eval("Progress")) %>:</span>
                            <span class="fc-symbol" lang="ja"><%#: Eval("Symbol") %></span>
                            <%# ShowLevel ? "<span class=\"fc-level\">" + Server.HtmlEncode(Convert.ToString(Eval("LevelName"))) + "</span>" : "" %>
                        </span>
                        <span class="card-face card-back" aria-hidden="true">
                            <span class='<%# HasMeaning(Eval("Meaning"), Eval("Romaji")) ? "fc-answer" : "fc-answer is-sound" %>'><%#: Answer(Eval("Meaning"), Eval("Romaji")) %></span>
                            <%# HasMeaning(Eval("Meaning"), Eval("Romaji")) ? "<span class=\"fc-reading\">" + Server.HtmlEncode(Convert.ToString(Eval("Romaji"))) + "</span>" : "" %>
                            <span class="fc-level"><%#: Eval("LevelName") %></span>
                        </span>
                    </button>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <script>
        (function () {
            var cards = document.getElementById('fcCards');
            if (!cards || !cards.children.length) return;

            // Hide the face that is turned away, so a screen reader reads only what is showing
            function sync(card) {
                var showingBack = card.classList.contains('flipped') !== cards.classList.contains('meaning-first');
                card.querySelector('.card-front').setAttribute('aria-hidden', showingBack ? 'true' : 'false');
                card.querySelector('.card-back').setAttribute('aria-hidden', showingBack ? 'false' : 'true');
                card.setAttribute('aria-pressed', card.classList.contains('flipped') ? 'true' : 'false');
            }

            cards.addEventListener('click', function (e) {
                var card = e.target.closest('.flashcard');
                if (!card) return;
                card.classList.toggle('flipped');
                sync(card);
            });

            function flipAllBack() {
                cards.querySelectorAll('.flashcard').forEach(function (c) { c.classList.remove('flipped'); sync(c); });
            }

            // Shuffle: reorder the cards already on the page, face down again
            document.getElementById('fcShuffle').addEventListener('click', function () {
                var items = Array.prototype.slice.call(cards.children);
                for (var i = items.length - 1; i > 0; i--) {
                    var j = Math.floor(Math.random() * (i + 1));
                    var t = items[i]; items[i] = items[j]; items[j] = t;
                }
                items.forEach(function (item) { cards.appendChild(item); });
                flipAllBack();
            });

            // Meaning first: show the meaning side and guess the character
            // Remembered for this browser tab, so changing a filter (which reloads the page) keeps it on
            var meaningFirst = document.getElementById('fcMeaningFirst');
            function setMeaningFirst(on) {
                meaningFirst.setAttribute('aria-pressed', on ? 'true' : 'false');
                cards.classList.toggle('meaning-first', on);
                try { sessionStorage.setItem('fcMeaningFirst', on ? '1' : ''); } catch (e) { }
                flipAllBack();
            }
            meaningFirst.addEventListener('click', function () {
                setMeaningFirst(meaningFirst.getAttribute('aria-pressed') !== 'true');
            });
            var remembered = false;
            try { remembered = sessionStorage.getItem('fcMeaningFirst') === '1'; } catch (e) { }
            if (remembered) {
                cards.classList.add('fc-no-anim');   // turn the cards over at once on load, not with a spin
                setMeaningFirst(true);
                requestAnimationFrame(function () { requestAnimationFrame(function () { cards.classList.remove('fc-no-anim'); }); });
            }

            document.getElementById('fcReset').addEventListener('click', flipAllBack);
        })();
    </script>
</asp:Content>
