<%@ Page Title="Quiz" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Quiz.aspx.cs" Inherits="NihonCloud.Member.Quiz" %>

<asp:Content ID="QuizHead" ContentPlaceHolderID="HeadContent" runat="server">
    <%-- Page-only styles. Colours come from the theme tokens in nihoncloud.css. --%>
    <style>
        /* ---------- tiles: a RadioButtonList (input, label, input, label...) with each input hidden behind its label ---------- */
        .qz-tiles { display: grid; gap: .6rem; }
        .qz-tiles input { position: absolute; opacity: 0; width: 1px; height: 1px; scroll-margin-top: 9rem; }   /* room for the pinned progress bar when jumped to */
        .qz-tiles label { display: flex; align-items: center; gap: .75rem; height: 100%; margin: 0; padding: .8rem 1rem;
                          border: 2px solid var(--nc-guide); border-radius: 12px; background: var(--nc-surface); color: var(--nc-text);
                          cursor: pointer; box-shadow: 0 3px 0 var(--nc-guide); transition: border-color .15s ease, background-color .15s ease, box-shadow .15s ease; }
        .qz-tiles label:hover { border-color: var(--nc-primary); }
        .qz-tiles input:checked + label { border-color: var(--nc-primary); background: var(--nc-tint); box-shadow: 0 3px 0 var(--nc-primary); }
        .qz-tiles input:focus-visible + label { outline: 3px solid var(--nc-primary); outline-offset: 2px; }

        /* the start page's two modes */
        .qz-modes { grid-template-columns: 1fr 1fr; }
        .qz-modes label { flex-direction: column; align-items: flex-start; gap: .2rem; }
        .qz-mode-title { font-weight: 700; color: var(--nc-primary-dark); }
        .qz-mode-text { font-size: .9rem; color: var(--nc-muted); line-height: 1.4; }

        /* answer options: a lettered tile each, two across on wider screens */
        .qz-options { grid-template-columns: 1fr 1fr; counter-reset: option; }
        .qz-options label { font-size: 1.1rem; }
        .qz-options label::before { counter-increment: option; content: counter(option, upper-alpha);
                                    flex: none; display: grid; place-items: center; width: 2rem; height: 2rem; border-radius: 50%;
                                    background: var(--nc-tint); color: var(--nc-primary-dark); font-size: .9rem; font-weight: 700; }
        .qz-options input:checked + label::before { background: var(--nc-primary); color: #fff; }

        /* ---------- unfinished quizzes ---------- */
        .qz-unfinished { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: .75rem; padding: .85rem 0; border-top: 1px solid var(--nc-border); }
        .qz-unfinished:first-of-type { border-top: 0; padding-top: 0; }
        .qz-unfinished-name { font-weight: 700; }
        .qz-mini-bar { width: 120px; height: 6px; border-radius: 999px; background: var(--nc-surface); overflow: hidden; display: block; margin: .4rem 0 .3rem; }
        .qz-mini-bar span { display: block; height: 100%; background: var(--nc-primary); }

        /* ---------- answering: progress bar that stays in view ---------- */
        .qz-progress { position: sticky; top: 0; z-index: 10; margin: 0 0 1.25rem; padding: .85rem 1.1rem;
                       background: var(--nc-surface); border: 1px solid var(--nc-border); border-radius: var(--nc-radius); box-shadow: 0 10px 24px -20px rgba(60, 52, 137, .7); }
        .qz-progress-top { display: flex; flex-wrap: wrap; justify-content: space-between; align-items: center; gap: .5rem; margin-bottom: .5rem; }
        .qz-progress-count { font-weight: 700; }
        .qz-save { font-size: .9rem; color: var(--nc-muted); }
        .qz-save.is-error { color: var(--nc-bad); }
        .qz-bar { height: 8px; border-radius: 999px; background: var(--nc-tint); overflow: hidden; }
        .qz-bar span { display: block; height: 100%; width: 0; background: var(--nc-primary); transition: width .3s ease; }

        .qz-question { position: relative; }
        .qz-question-head { display: flex; align-items: baseline; gap: .75rem; margin-bottom: .9rem; }
        .qz-no { flex: none; display: grid; place-items: center; width: 2.1rem; height: 2.1rem; border-radius: 50%;
                 background: var(--nc-tint); color: var(--nc-primary-dark); font-weight: 700; font-size: .95rem; }
        .qz-question.is-answered .qz-no { background: var(--nc-primary); color: #fff; }
        .qz-prompt { font-size: 1.2rem; font-weight: 600; line-height: 1.45; margin: 0; }

        .qz-finish { display: flex; flex-wrap: wrap; align-items: center; gap: .75rem 1rem; margin-top: 1.5rem; }
        .qz-left { color: var(--nc-muted); }

        @media (max-width: 575.98px) {
            .qz-modes, .qz-options { grid-template-columns: 1fr; }
        }
        @media (prefers-reduced-motion: reduce) {
            .qz-tiles label, .qz-bar span { transition: none; }
        }
    </style>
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
                <asp:Panel ID="pnlUnfinished" runat="server" CssClass="col-lg-5 order-lg-2" Visible="false">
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
                        <asp:Button ID="btnStart" runat="server" Text="Start quiz" CssClass="btn btn-primary btn-lg"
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
                <asp:Button ID="btnSubmit" runat="server" Text="Submit answers" CssClass="btn btn-primary btn-lg" OnClick="btnSubmit_Click" />
                <%-- btn-lg like Submit beside it, so the pair is the same height --%>
                <a runat="server" href="~/Member/Quiz" class="btn btn-outline-secondary btn-lg">Save and finish later</a>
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
