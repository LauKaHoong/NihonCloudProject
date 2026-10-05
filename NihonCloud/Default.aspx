<%@ Page Title="Home Page" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="NihonCloud._Default" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <main>
        <section class="py-5 text-center" aria-labelledby="homeTitle">
            <h1 id="homeTitle" class="display-5 fw-bold">NihonCloud</h1>
            <p class="lead mx-auto" style="max-width: 40rem;">
                Learn hiragana, katakana and 1,006 kanji. Watch the stroke order, hear the sounds,
                practise writing and test yourself, one level at a time.
            </p>
            <asp:Panel ID="pnlGuestButtons" runat="server">
                <a runat="server" href="~/Register" class="btn btn-primary btn-lg me-2">Register free</a>
                <a runat="server" href="~/Login" class="btn btn-outline-secondary btn-lg me-2">Log in</a>
                <a runat="server" href="~/Preview" class="btn btn-link btn-lg">Preview the library</a>
            </asp:Panel>
            <asp:Panel ID="pnlMemberButton" runat="server" Visible="false">
                <a runat="server" href="~/Member/Dashboard" class="btn btn-primary btn-lg">Go to your dashboard</a>
            </asp:Panel>
        </section>

        <section class="row g-3 mb-5" aria-label="Features">
            <div class="col-md-4">
                <div class="card h-100"><div class="card-body">
                    <h2 class="h5">See and hear</h2>
                    <p class="mb-0">Animated stroke order and pronunciation for every character, with example words.</p>
                </div></div>
            </div>
            <div class="col-md-4">
                <div class="card h-100"><div class="card-body">
                    <h2 class="h5">Practise writing</h2>
                    <p class="mb-0">Trace, then write with fewer hints, then write from memory, with a finger or a mouse.</p>
                </div></div>
            </div>
            <div class="col-md-4">
                <div class="card h-100"><div class="card-body">
                    <h2 class="h5">8 levels, 1,098 characters</h2>
                    <p class="mb-0">Hiragana, katakana, then kanji grades 1 to 6. Quizzes and flashcards track your progress.</p>
                </div></div>
            </div>
        </section>
    </main>
</asp:Content>