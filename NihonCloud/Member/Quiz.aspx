<%@ Page Title="Quiz" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Quiz.aspx.cs" Inherits="NihonCloud.Member.Quiz" %>

<asp:Content ID="QuizHead" ContentPlaceHolderID="HeadContent" runat="server">
    <asp:PlaceHolder runat="server">
        <link href="<%: NihonCloud.StyleSheet.Url("~/Content/quiz.css") %>" rel="stylesheet" />
    </asp:PlaceHolder>
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Label ID="lblMessage" runat="server" CssClass="alert alert-warning d-block" Visible="false" />

    <asp:MultiView ID="mvQuiz" runat="server" ActiveViewIndex="0">

        <%-- View 0: carry on with an unfinished quiz, or start a new one --%>
        <asp:View ID="vStart" runat="server">
            <div class="nc-page-head">
                <h1>Quiz</h1>
                <p>Test yourself on a level. Right answers make a character stronger, and the ones you miss come back sooner in Daily practice.</p>
            </div>

            <div class="row g-4">
                <%-- right column: unfinished quizzes (if any), then the latest results, so it is never empty --%>
                <div class="col-lg-5 order-lg-2 d-flex flex-column gap-4">
                <asp:Panel ID="pnlUnfinished" runat="server" Visible="false">
                    <section class="nc-panel nc-panel-tint">
                        <h2 class="h5 mb-1">Continue where you left off</h2>
                        <p class="small text-muted mb-3">Your answers are saved as you go.</p>
                        <asp:Repeater ID="rptUnfinished" runat="server" OnItemCommand="rptUnfinished_ItemCommand">
                            <ItemTemplate>
                                <div class="qz-unfinished">
                                    <div>
                                        <div class="qz-unfinished-name"><%#: Eval("Title") %></div>
                                        <div class="small text-muted">
                                            <span class="qz-mini-bar" aria-hidden="true"><span style='width:<%# Percent(Eval("Answered"), Eval("TotalQuestions")) %>%'></span></span>
                                            <%# Eval("Answered") %> of <%# Eval("TotalQuestions") %> answered &middot; started <%# Eval("StartedAt", "{0:d MMM, HH:mm}") %>
                                        </div>
                                    </div>
                                    <div class="d-flex gap-2">
                                        <a class="btn btn-primary btn-sm" href='<%# ResolveUrl("~/Member/Quiz?attempt=" + Eval("AttemptID")) %>'>Continue</a>
                                        <asp:LinkButton runat="server" CommandName="Discard" CommandArgument='<%# Eval("AttemptID") %>'
                                            CssClass="btn btn-outline-secondary btn-sm" CausesValidation="false"
                                            OnClientClick="return confirm('Discard this quiz? Your answers so far will be deleted.');">Discard</asp:LinkButton>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </section>
                </asp:Panel>

                <section class="nc-panel">
                    <h2 class="h5 mb-3">Recent results</h2>
                    <asp:Repeater ID="rptRecent" runat="server">
                        <ItemTemplate>
                            <a class="qz-recent" href='<%# ResolveUrl("~/Member/QuizResult?id=" + Eval("AttemptID")) %>'>
                                <span>
                                    <span class="qz-unfinished-name d-block"><%#: Eval("Title") %></span>
                                    <span class="small text-muted"><%# Eval("CompletedAt", "{0:d MMM, HH:mm}") %></span>
                                </span>
                                <span class='badge <%# (bool)Eval("Passed") ? "nc-badge-good" : "nc-badge-warn" %>'><%# Eval("Score") %> / <%# Eval("TotalQuestions") %></span>
                            </a>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:Label ID="lblNoRecent" runat="server" CssClass="small text-muted d-block" Visible="false"
                        Text="Your results will show here after your first quiz." />
                </section>
                </div>

                <div class="col-lg-7 order-lg-1">
                    <asp:Panel runat="server" CssClass="nc-panel" DefaultButton="btnStart">
                        <h2 class="h5 mb-3">Start a new quiz</h2>
                        <div class="mb-3">
                            <asp:Label runat="server" AssociatedControlID="ddlLevel" CssClass="form-label fw-semibold" Text="Level" />
                            <asp:DropDownList ID="ddlLevel" runat="server" CssClass="form-select"
                                DataTextField="LevelName" DataValueField="LevelID" />
                        </div>
                        <fieldset class="mb-4">
                            <legend class="form-label fw-semibold fs-6">Quiz type</legend>
                            <asp:RadioButtonList ID="rblMode" runat="server" RepeatLayout="Flow" RepeatDirection="Horizontal" CssClass="qz-tiles qz-modes">
                                <asp:ListItem Value="Level" Selected="True"
                                    Text="<span class='qz-mode-title'>Level quiz</span><span class='qz-mode-text'>Questions on characters from across the whole level.</span>" />
                                <asp:ListItem Value="Mistakes"
                                    Text="<span class='qz-mode-title'>Mistakes review</span><span class='qz-mode-text'>Only the characters you've got wrong before.</span>" />
                            </asp:RadioButtonList>
                        </fieldset>
                        <asp:Button ID="btnStart" runat="server" Text="Start quiz" CssClass="btn btn-primary"
                            CausesValidation="false" OnClick="btnStart_Click" />
                    </asp:Panel>
                </div>
            </div>
        </asp:View>

        <%-- View 1: answer the questions. Each answer is saved as soon as it is picked (QuizProgress.ashx). --%>
        <asp:View ID="vQuestions" runat="server">
            <a runat="server" href="~/Member/Quiz" class="nc-back-link"><span class="nc-back-arrow" aria-hidden="true">&larr;</span> Save and finish later</a>
            <div class="nc-page-head">
                <h1><asp:Literal ID="litTitle" runat="server" /></h1>
                <p>Pick an answer for each question. Your answers are saved as you go, so you can leave and finish later.</p>
            </div>

            <div class="qz-progress" id="qzProgress"
                 data-api='<%= ResolveUrl("~/Member/QuizProgress.ashx") %>' data-attempt='<%= AttemptId %>'>
                <div class="qz-progress-top">
                    <span class="qz-progress-count"><span id="qzAnswered">0</span> of <asp:Literal ID="litTotal" runat="server" /> answered</span>
                    <span class="qz-save" id="qzSave" aria-live="polite">Answers save automatically</span>
                </div>
                <div class="qz-bar" aria-hidden="true"><span id="qzBar"></span></div>
            </div>

            <asp:Repeater ID="rptQuestions" runat="server" OnItemDataBound="rptQuestions_ItemDataBound">
                <ItemTemplate>
                    <section class="nc-panel mb-3 qz-question" data-no='<%# Eval("QuestionNo") %>'>
                        <asp:HiddenField ID="hfNo" runat="server" Value='<%# Eval("QuestionNo") %>' />
                        <div class="qz-question-head">
                            <span class="qz-no" aria-hidden="true"><%# Eval("QuestionNo") %></span>
                            <p class="qz-prompt" id='qzPrompt<%# Eval("QuestionNo") %>'><span class="visually-hidden">Question <%# Eval("QuestionNo") %>: </span><span lang="ja"><%#: Eval("Prompt") %></span></p>
                        </div>
                        <asp:RadioButtonList ID="rblAnswer" runat="server" RepeatLayout="Flow" RepeatDirection="Horizontal" CssClass="qz-tiles qz-options" lang="ja" />
                        <%-- not d-block: its !important would keep the hidden message showing --%>
                        <div class="mt-2"><asp:RequiredFieldValidator ID="rfvAnswer" runat="server" ControlToValidate="rblAnswer"
                            ErrorMessage="Pick an answer for this question." Display="Dynamic" CssClass="text-danger small" SetFocusOnError="true" /></div>
                    </section>
                </ItemTemplate>
            </asp:Repeater>

            <div class="qz-finish">
                <asp:Button ID="btnSubmit" runat="server" Text="Submit answers" CssClass="btn btn-primary" OnClick="btnSubmit_Click" />
                <%-- the same size as Submit beside it, so the pair is the same height --%>
                <a runat="server" href="~/Member/Quiz" class="btn btn-outline-secondary">Save and finish later</a>
                <span class="qz-left" id="qzLeft" aria-live="polite"></span>
            </div>

            <script>
                (function () {
                    var box = document.getElementById('qzProgress');
                    if (!box) return;
                    var api = box.getAttribute('data-api'), attempt = box.getAttribute('data-attempt');
                    var save = document.getElementById('qzSave');
                    var questions = Array.prototype.slice.call(document.querySelectorAll('.qz-question'));

                    // The count, the bar and the "left to answer" line
                    function refresh() {
                        var done = 0;
                        questions.forEach(function (q) {
                            var answered = !!q.querySelector('input[type=radio]:checked');
                            q.classList.toggle('is-answered', answered);
                            if (answered) done++;
                        });
                        document.getElementById('qzAnswered').textContent = done;
                        document.getElementById('qzBar').style.width = (questions.length ? done * 100 / questions.length : 0) + '%';
                        var left = questions.length - done;
                        document.getElementById('qzLeft').textContent =
                            left === 0 ? 'All done. Ready to submit!' : left === 1 ? '1 question left' : left + ' questions left';
                    }

                    function status(text, isError) {
                        save.textContent = text;
                        save.classList.toggle('is-error', !!isError);
                    }

                    // Save one answer. If it fails, the choice is still on the page and goes in with Submit.
                    // "All answers saved" only shows once nothing is still on its way and nothing failed.
                    var pending = 0, failed = {}, lastError = '';
                    function settle() {
                        if (pending > 0) return;
                        if (Object.keys(failed).length === 0) status('All answers saved');
                        else status(lastError, true);
                    }

                    // One save per question at a time. A choice made while one is on its way waits, and only the
                    // newest waiting choice is sent, so an older answer can never arrive last and overwrite it.
                    var inFlight = {}, waiting = {};
                    function saveAnswer(no, option) {
                        if (inFlight[no]) { waiting[no] = option; return; }
                        inFlight[no] = true;
                        send(no, option, function () {
                            inFlight[no] = false;
                            if (waiting[no]) { var next = waiting[no]; delete waiting[no]; saveAnswer(no, next); }
                        });
                    }

                    function send(no, option, onDone) {
                        pending++;
                        status('Saving…');
                        var body = new URLSearchParams();
                        body.append('attempt', attempt);
                        body.append('no', no);
                        body.append('option', option);
                        fetch(api, {
                            method: 'POST', credentials: 'same-origin', cache: 'no-store',
                            headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'X-Requested-With': 'fetch' },
                            body: body.toString()
                        }).then(function (r) {
                            // Only a reply that says so counts as saved (a login page or error page doesn't)
                            return r.json().catch(function () { return {}; }).then(function (d) {
                                if (r.ok && d.saved === true) { delete failed[no]; return; }
                                failed[no] = true;
                                lastError = d.error || 'Couldn’t save an answer. It will still be sent when you submit.';
                            });
                        }).catch(function () {
                            failed[no] = true;
                            lastError = 'You seem to be offline. Your answers will be sent when you submit.';
                        }).then(function () {
                            pending--;
                            onDone();
                            settle();
                        });
                    }

                    questions.forEach(function (q) {
                        q.addEventListener('change', function (e) {
                            if (e.target.type !== 'radio') return;
                            refresh();
                            saveAnswer(q.getAttribute('data-no'), e.target.value);
                        });
                    });

                    refresh();
                })();
            </script>
        </asp:View>
    </asp:MultiView>
</asp:Content>
