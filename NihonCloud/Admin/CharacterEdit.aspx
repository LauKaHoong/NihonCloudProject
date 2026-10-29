<%@ Page Title="Character" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="CharacterEdit.aspx.cs" Inherits="NihonCloud.Admin.CharacterEdit" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <div class="nc-admin">
        <a runat="server" href="~/Admin/Characters" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Back to characters</a>
        <div class="nc-page-head">
            <h1><asp:Literal ID="litHeading" runat="server" /></h1>
            <p>Fields marked * are required. Stroke order is loaded automatically from the character.</p>
        </div>

        <asp:Panel ID="pnlForm" runat="server" DefaultButton="btnSave" CssClass="row g-4 mb-4">
            <div class="col-lg-8">
                <asp:ValidationSummary runat="server" CssClass="alert alert-danger" HeaderText="Please fix the following:" DisplayMode="BulletList" />

                <section class="nc-panel mb-3">
                    <h2 class="h6 mb-3">Character</h2>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <asp:Label runat="server" AssociatedControlID="ddlLevel" Text="Level *" CssClass="form-label" />
                            <asp:DropDownList ID="ddlLevel" runat="server" CssClass="form-select"
                                DataTextField="LevelName" DataValueField="LevelID" AppendDataBoundItems="true">
                                <asp:ListItem Value="" Text="Choose a level" />
                            </asp:DropDownList>
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="ddlLevel" InitialValue=""
                                ErrorMessage="Choose a level." CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                        <div class="col-md-6 mb-3">
                            <asp:Label runat="server" AssociatedControlID="ddlType" Text="Type *" CssClass="form-label" />
                            <asp:DropDownList ID="ddlType" runat="server" CssClass="form-select">
                                <asp:ListItem Value="" Text="Choose a type" />
                                <asp:ListItem Value="Hiragana" />
                                <asp:ListItem Value="Katakana" />
                                <asp:ListItem Value="Kanji" />
                            </asp:DropDownList>
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="ddlType" InitialValue=""
                                ErrorMessage="Choose a type." CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                        <div class="col-md-4 mb-3">
                            <asp:Label runat="server" AssociatedControlID="txtSymbol" Text="Character *" CssClass="form-label" />
                            <asp:TextBox ID="txtSymbol" runat="server" CssClass="form-control" MaxLength="1" lang="ja" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtSymbol"
                                ErrorMessage="Character is required." CssClass="invalid-feedback" Display="Dynamic" />
                            <asp:CustomValidator ID="cvSymbolTaken" runat="server" ControlToValidate="txtSymbol"
                                ErrorMessage="That character is already in the library." CssClass="invalid-feedback" Display="Dynamic" />
                            <asp:CustomValidator ID="cvSymbolType" runat="server" ControlToValidate="txtSymbol"
                                ErrorMessage="That character does not match the type." CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                        <div class="col-md-4 mb-3">
                            <asp:Label runat="server" AssociatedControlID="txtRomaji" Text="Romaji *" CssClass="form-label" />
                            <asp:TextBox ID="txtRomaji" runat="server" CssClass="form-control" MaxLength="50" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtRomaji"
                                ErrorMessage="Romaji is required." CssClass="invalid-feedback" Display="Dynamic" />
                            <asp:RegularExpressionValidator runat="server" ControlToValidate="txtRomaji"
                                ValidationExpression="^[a-z]+$"
                                ErrorMessage="Romaji must be lowercase letters only, for example ka."
                                CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                        <div class="col-md-4 mb-3">
                            <asp:Label runat="server" AssociatedControlID="txtStrokes" Text="Stroke count *" CssClass="form-label" />
                            <asp:TextBox ID="txtStrokes" runat="server" CssClass="form-control" TextMode="Number" />
                            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtStrokes"
                                ErrorMessage="Stroke count is required." CssClass="invalid-feedback" Display="Dynamic" />
                            <asp:RangeValidator runat="server" ControlToValidate="txtStrokes" Type="Integer"
                                MinimumValue="1" MaximumValue="30"
                                ErrorMessage="Stroke count must be a whole number from 1 to 30."
                                CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                        <div class="col-12">
                            <asp:Label runat="server" AssociatedControlID="txtMeaning" Text="Meaning (required for kanji)" CssClass="form-label" />
                            <asp:TextBox ID="txtMeaning" runat="server" CssClass="form-control" MaxLength="200" />
                            <asp:CustomValidator ID="cvMeaning" runat="server" ControlToValidate="txtMeaning"
                                ErrorMessage="Meaning is required for a kanji." CssClass="invalid-feedback" Display="Dynamic" />
                        </div>
                    </div>
                </section>

                <section class="nc-panel mb-3">
                    <h2 class="h6 mb-3">Readings <span class="small text-muted fw-normal">(kanji only)</span></h2>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <asp:Label runat="server" AssociatedControlID="txtKunyomi" Text="Kun'yomi" CssClass="form-label" />
                            <asp:TextBox ID="txtKunyomi" runat="server" CssClass="form-control" MaxLength="100" lang="ja" />
                        </div>
                        <div class="col-md-6 mb-3">
                            <asp:Label runat="server" AssociatedControlID="txtKunyomiRomaji" Text="Kun'yomi in romaji" CssClass="form-label" />
                            <asp:TextBox ID="txtKunyomiRomaji" runat="server" CssClass="form-control" MaxLength="100" />
                        </div>
                        <div class="col-md-6">
                            <asp:Label runat="server" AssociatedControlID="txtOnyomi" Text="On'yomi" CssClass="form-label" />
                            <asp:TextBox ID="txtOnyomi" runat="server" CssClass="form-control" MaxLength="100" lang="ja" />
                        </div>
                        <div class="col-md-6">
                            <asp:Label runat="server" AssociatedControlID="txtOnyomiRomaji" Text="On'yomi in romaji" CssClass="form-label" />
                            <asp:TextBox ID="txtOnyomiRomaji" runat="server" CssClass="form-control" MaxLength="100" />
                        </div>
                    </div>
                </section>

                <section class="nc-panel mb-3">
                    <h2 class="h6 mb-3">Audio and visibility</h2>
                    <div class="mb-3">
                        <asp:Label runat="server" AssociatedControlID="fuAudio" Text="Pronunciation audio (.mp3, up to 2 MB)" CssClass="form-label" />
                        <asp:FileUpload ID="fuAudio" runat="server" CssClass="form-control" accept=".mp3,audio/mpeg" />
                        <asp:CustomValidator ID="cvAudio" runat="server" ControlToValidate="fuAudio" CssClass="invalid-feedback" Display="Dynamic" />
                    </div>
                    <asp:CheckBox ID="chkPreview" runat="server" />
                    <asp:Label runat="server" AssociatedControlID="chkPreview" Text="Show to guests as a preview on the home page" CssClass="ms-1" />
                </section>

                <asp:Button ID="btnSave" runat="server" Text="Save" CssClass="btn btn-primary" OnClick="btnSave_Click" />
                <a runat="server" href="~/Admin/Characters" class="btn btn-outline-secondary">Cancel</a>
            </div>

            <%-- preview: updates as the character is typed --%>
            <div class="col-lg-4">
                <section class="nc-panel nc-panel-tint text-center">
                    <h2 class="h6 text-muted mb-3">Preview</h2>
                    <div class="nc-sheet mx-auto d-flex align-items-center justify-content-center" style="width: 160px; height: 160px;">
                        <span id="previewGlyph" lang="ja" style="font-size: 6rem; line-height: 1; color: var(--nc-primary-dark);"></span>
                    </div>
                    <asp:PlaceHolder ID="phCurrentAudio" runat="server" Visible="false">
                        <p class="small text-muted mt-3 mb-2">Current recording</p>
                        <audio controls preload="none" src='<%: CurrentAudioUrl %>' style="width: 100%;"></audio>
                        <p class="small text-muted mt-2 mb-0">Choose a new file to replace it.</p>
                    </asp:PlaceHolder>
                </section>
            </div>
        </asp:Panel>
    </div>

    <script>
        (function () {
            var box = document.getElementById('<%= txtSymbol.ClientID %>');
            var glyph = document.getElementById('previewGlyph');
            function show() { glyph.textContent = box.value.trim(); }
            box.addEventListener('input', show);
            show();
        })();
    </script>

    <script src='<%= ResolveUrl("~/Scripts/nihon-forms.js") %>'></script>
</asp:Content>
