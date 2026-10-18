<%@ Page Title="Flashcards" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Flashcards.aspx.cs" Inherits="NihonCloud.Member.Flashcards" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        .flashcard-container { perspective: 1000px; margin-bottom: 20px; }
        .flashcard { width: 100%; height: 180px; position: relative; transform-style: preserve-3d; transition: transform 0.5s ease; cursor: pointer; }
        .flashcard.flipped { transform: rotateY(180deg); }
        .card-face { position: absolute; width: 100%; height: 100%; backface-visibility: hidden; -webkit-backface-visibility: hidden; border-radius: 10px; display: flex; flex-direction: column; justify-content: center; align-items: center; box-shadow: 0 3px 5px rgba(0,0,0,0.1); padding: 10px; }
        .card-front { background: #ffffff; color: #333; border: 1px solid #dee2e6; }
        .card-back { background: #5a4fcf; color: #ffffff; transform: rotateY(180deg); }
    </style>

    <script type="text/javascript">
        function flipCard(element) {
            element.classList.toggle('flipped');
        }
    </script>

    <div class="container mt-4">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <div>
                <h2>Your Flashcards</h2>
                <p class="text-muted mb-0">Review characters from levels you have unlocked or study your custom decks.</p>
            </div>
            <asp:HyperLink runat="server" NavigateUrl="~/Member/Decks" CssClass="btn btn-outline-primary">Manage My Decks</asp:HyperLink>
        </div>

        <!-- Filters Row -->
        <div class="row mb-4 g-3">
            <div class="col-md-4">
                <label class="form-label fw-bold">Filter by Level</label>
                <asp:DropDownList ID="ddlLevelFilter" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlFilter_SelectedIndexChanged">
                </asp:DropDownList>
            </div>
            <div class="col-md-4">
                <label class="form-label fw-bold">Or View Custom Deck</label>
                <asp:DropDownList ID="ddlDeckFilter" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlFilter_SelectedIndexChanged">
                </asp:DropDownList>
            </div>
        </div>

        <asp:Label ID="lblMsg" runat="server" CssClass="alert alert-success d-block mb-3" Visible="false"></asp:Label>

        <!-- Flashcards Grid -->
        <div class="row">
            <asp:Repeater ID="rptFlashcards" runat="server">
                <ItemTemplate>
                    <div class="col-lg-3 col-md-4 col-sm-6 mb-3">
                        <div class="flashcard-container">
                            <!-- Cleaned up click handler using JavaScript function -->
                            <div class="flashcard" onclick="flipCard(this)">
                                <!-- Front of Card -->
                                <div class="card-face card-front text-center">
                                    <h1 class="fw-bold mb-1" style="font-size: 55px;"><%# Eval("Symbol") %></h1>
                                    <p class="text-muted small mb-0" style="font-size: 11px;">Tap to flip</p>
                                </div>
                                <!-- Back of Card -->
                                <div class="card-face card-back text-center">
                                    <h4 class="fw-bold mb-1"><%# !string.IsNullOrEmpty(Eval("Meaning") as string) && Eval("Meaning").ToString() != Eval("Romaji").ToString() ? Eval("Meaning") : Eval("Romaji") %></h4>
                                    <p class="mb-1 text-white-50 small">Reading: <%# Eval("Romaji") %></p>
                                    <span class="badge bg-light text-dark mt-2"><%# Eval("LevelName") %></span>
                                </div>
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </div>
</asp:Content>