<%@ Page Title="Character library preview" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Preview.aspx.cs" Inherits="NihonCloud.Preview" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        .preview-card { font: inherit; color: inherit; cursor: pointer; padding: 0; }
        .preview-card:focus-visible { outline: 2px solid var(--bs-primary); outline-offset: 2px; }
    </style>

    <main>
        <section aria-labelledby="previewTitle" class="mb-5">
            <h1 id="previewTitle" class="h2 mt-4">Character library preview</h1>
            <p class="text-muted">A taste of the library. Pick any character to see how it is written. Register free to unlock everything.</p>

            <%-- The live demo: shown by home-demo.js only when the libraries have loaded --%>
            <div id="demoSection" hidden class="card mb-4">
                <div class="card-body">
                    <div class="row align-items-center g-4">
                        <div class="col-md-5 text-center">
                            <div id="demoBox" class="mx-auto"
                                 style="width: 260px; height: 260px; border: 1px solid var(--bs-border-color); border-radius: .5rem;"></div>
                        </div>
                        <div class="col-md-7">
                            <div class="display-1" lang="ja" id="demoSymbol"></div>
                            <p class="lead mb-2" id="demoHint"></p>
                            <div class="d-flex flex-wrap gap-2 mb-2">
                                <button type="button" id="btnDemoPlay" class="btn btn-primary">Play strokes</button>
                                <button type="button" id="btnDemoNext" class="btn btn-outline-primary">Next stroke</button>
                                <button type="button" id="btnDemoHear" class="btn btn-outline-primary">Hear it</button>
                            </div>
                            <p class="text-muted small mb-0" id="demoStatus" aria-live="polite"></p>
                        </div>
                    </div>
                </div>
            </div>

            <h2 class="h6 text-muted mt-4">Hiragana</h2>
            <div class="row g-3">
                <asp:Repeater ID="rptKana" runat="server">
                    <ItemTemplate>
                        <div class="col-4 col-sm-3 col-md-2 col-lg-1">
                            <button type="button" class="card preview-card text-center h-100 w-100" aria-pressed="false"
                                    data-symbol="<%#: Eval("Symbol") %>" data-reading="<%#: Eval("Reading") %>" data-hint="<%#: Eval("Hint") %>">
                                <span class="card-body px-1">
                                    <span class="d-block fs-2" lang="ja"><%#: Eval("Symbol") %></span>
                                    <span class="d-block small text-muted"><%#: Eval("Hint") %></span>
                                </span>
                            </button>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

            <h2 class="h6 text-muted mt-4">Kanji, grade 1</h2>
            <div class="row g-3">
                <asp:Repeater ID="rptKanji" runat="server">
                    <ItemTemplate>
                        <div class="col-4 col-sm-3 col-md-2 col-lg-1">
                            <button type="button" class="card preview-card text-center h-100 w-100" aria-pressed="false"
                                    data-symbol="<%#: Eval("Symbol") %>" data-reading="<%#: Eval("Reading") %>" data-hint="<%#: Eval("Hint") %>">
                                <span class="card-body px-1">
                                    <span class="d-block fs-2" lang="ja"><%#: Eval("Symbol") %></span>
                                    <span class="d-block small text-muted"><%#: Eval("Hint") %></span>
                                </span>
                            </button>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <%-- The last tile: the rest of the library, one click from registering --%>
                <div class="col-8 col-sm-6 col-md-4 col-lg-3">
                    <a runat="server" href="~/Register" class="card text-center h-100 text-decoration-none text-muted"
                       style="border: 2px dashed #adb5bd; background: #f8f9fa;">
                        <div class="card-body px-2 d-flex flex-column justify-content-center">
                            <div class="fs-4 fw-bold"><asp:Literal ID="litMore" runat="server" /></div>
                            <div class="small">more characters</div>
                            <div class="small text-primary mt-1">Register free to unlock</div>
                        </div>
                    </a>
                </div>
            </div>
        </section>
    </main>

    <asp:Literal ID="litScripts" runat="server" />
</asp:Content>
