<%@ Page Title="Flashcards" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Flashcards.aspx.cs" Inherits="NihonCloud.Member.Flashcards" %>

<asp:Content ID="FlashHead" ContentPlaceHolderID="HeadContent" runat="server">
    <asp:PlaceHolder runat="server">
        <link href="<%: NihonCloud.StyleSheet.Url("~/Content/flashcards.css") %>" rel="stylesheet" />
    </asp:PlaceHolder>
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
