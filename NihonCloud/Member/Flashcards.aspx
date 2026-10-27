<%@ Page Title="Flashcards" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Flashcards.aspx.cs" Inherits="NihonCloud.Member.Flashcards" %>

<asp:Content ID="FlashHead" ContentPlaceHolderID="HeadContent" runat="server">
    <%-- Page-only styles: the 3D flip. Colours come from the theme tokens in nihoncloud.css. --%>
    <style>
        .flashcard-container { perspective: 1000px; }
        .flashcard { width: 100%; height: 180px; position: relative; transform-style: preserve-3d; transition: transform .5s ease; cursor: pointer; border: 0; padding: 0; background: none; }
        .flashcard.flipped { transform: rotateY(180deg); }
        .card-face { position: absolute; inset: 0; backface-visibility: hidden; -webkit-backface-visibility: hidden; border-radius: var(--nc-radius);
                     display: flex; flex-direction: column; justify-content: center; align-items: center; padding: .75rem; text-align: center; }
        .card-front { background: var(--nc-sheet); color: var(--nc-text); border: 2px solid var(--nc-border); box-shadow: 0 3px 0 var(--nc-border); }
        .card-front .flashcard-symbol { font-size: 3.4rem; line-height: 1.1; color: var(--nc-primary-dark); }
        .card-back { background: var(--nc-primary); color: #fff; transform: rotateY(180deg); box-shadow: 0 3px 0 var(--nc-primary-dark); }
        .flashcard:hover .card-front { border-color: var(--nc-primary); }
        @media (prefers-reduced-motion: reduce) { .flashcard { transition: none; } }
    </style>
</asp:Content>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-page-head d-flex flex-wrap justify-content-between align-items-end gap-3">
        <div>
            <h1>Flashcards</h1>
            <p>Review characters from levels you have unlocked, or study one of your own decks. Tap a card to flip it.</p>
        </div>
        <asp:HyperLink runat="server" NavigateUrl="~/Member/Decks" CssClass="btn btn-outline-primary">Manage my decks</asp:HyperLink>
    </div>

    <%-- filters --%>
    <section class="nc-panel mb-4">
        <div class="row g-3">
            <div class="col-md-5">
                <asp:Label runat="server" AssociatedControlID="ddlLevelFilter" CssClass="form-label" Text="Filter by level" />
                <asp:DropDownList ID="ddlLevelFilter" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlFilter_SelectedIndexChanged">
                </asp:DropDownList>
            </div>
            <div class="col-md-5">
                <asp:Label runat="server" AssociatedControlID="ddlDeckFilter" CssClass="form-label" Text="Or study a deck" />
                <asp:DropDownList ID="ddlDeckFilter" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlFilter_SelectedIndexChanged">
                </asp:DropDownList>
            </div>
        </div>
    </section>

    <asp:Label ID="lblEmpty" runat="server" CssClass="text-muted d-block mb-3" Visible="false" EnableViewState="false"></asp:Label>

    <%-- the cards --%>
    <div class="row g-3">
        <asp:Repeater ID="rptFlashcards" runat="server">
            <ItemTemplate>
                <div class="col-6 col-md-4 col-lg-3">
                    <div class="flashcard-container">
                        <button type="button" class="flashcard" onclick="this.classList.toggle('flipped')" aria-label="Flip card">
                            <span class="card-face card-front">
                                <span class="flashcard-symbol" lang="ja"><%#: Eval("Symbol") %></span>
                                <span class="small text-muted mt-1">Tap to flip</span>
                            </span>
                            <span class="card-face card-back">
                                <span class="h5 fw-bold mb-1"><%#: !string.IsNullOrEmpty(Eval("Meaning") as string) && Eval("Meaning").ToString() != Eval("Romaji").ToString() ? Eval("Meaning") : Eval("Romaji") %></span>
                                <span class="small mb-2">Reading: <%#: Eval("Romaji") %></span>
                                <span class="badge bg-light text-dark"><%#: Eval("LevelName") %></span>
                            </span>
                        </button>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>
</asp:Content>
