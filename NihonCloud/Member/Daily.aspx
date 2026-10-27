<%@ Page Title="Daily practice" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Daily.aspx.cs" Inherits="NihonCloud.Member.Daily" %>

<asp:Content ID="DailyHead" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .dp { max-width: 720px; margin: 0 auto; padding-bottom: 1.5rem; }
        .dp [hidden] { display: none !important; }

        /* top bar: back, progress, count */
        .dp-top { display: flex; align-items: center; gap: .85rem; margin-bottom: 1.25rem; }
        .dp-back { display: inline-flex; align-items: center; justify-content: center; width: 40px; height: 40px; flex: none;
                   border-radius: 12px; border: 2px solid var(--nc-guide); background: #fff; color: var(--nc-primary-dark) !important;
                   text-decoration: none; font-size: 1.25rem; line-height: 1; }
        .dp-back:hover { border-color: var(--nc-primary); }
        .dp-bar { flex: 1; height: 10px; border-radius: 999px; background: #ECE8F6; overflow: hidden; }
        .dp-bar-fill { height: 100%; width: 0; border-radius: 999px; background: var(--nc-primary); transition: width .3s ease; }
        .dp-count { flex: none; font-weight: 700; color: var(--nc-muted); font-variant-numeric: tabular-nums; }

        /* the part that changes: what to answer, or what to learn */
        .dp-stage { min-height: 300px; display: flex; flex-direction: column; align-items: center; justify-content: center; text-align: center; gap: 1rem; padding: .5rem 0 1.25rem; }
        .dp-label { color: var(--nc-muted); font-size: .95rem; margin: 0; }
        .dp-symbol { font-size: clamp(4.5rem, 20vw, 7rem); line-height: 1.05; color: var(--nc-text); }
        .dp-word { font-size: clamp(2.4rem, 11vw, 3.6rem); line-height: 1.15; }
        .dp-sub { color: var(--nc-muted); font-size: 1.1rem; margin-top: -.5rem; }
        .dp-text { font-size: clamp(1.6rem, 6vw, 2.2rem); font-weight: 700; line-height: 1.2; max-width: 30rem; }

        .dp-chips { display: flex; flex-wrap: wrap; justify-content: center; gap: .5rem; }
        .dp-chip { display: inline-flex; flex-direction: column; align-items: center; min-width: 64px; padding: .3rem .7rem; border-radius: 10px; line-height: 1.2; }
        .dp-chip-on { background: #E4E0F5; color: var(--nc-primary-dark); }
        .dp-chip-kun { background: var(--nc-tint); color: var(--nc-primary-dark); }
        .dp-chip span:first-child { font-size: 1.15rem; font-weight: 600; }
        .dp-chip span:last-child { font-size: 1.1rem; }

        /* answers: two columns, three rows, like the reference */
        .dp-options { display: grid; grid-template-columns: 1fr 1fr; gap: .75rem; }
        .dp-opt { min-height: 64px; padding: .6rem .8rem; border-radius: 12px; border: 2px solid var(--nc-border); background: var(--nc-sheet);
                  color: var(--nc-text); font-size: 1.1rem; font-weight: 600; line-height: 1.25; box-shadow: 0 3px 0 var(--nc-border);
                  transition: transform .1s ease, border-color .1s ease; }
        .dp-opt:hover:not(:disabled) { border-color: var(--nc-primary); transform: translateY(-1px); }
        .dp-opt-big { font-size: 2rem; font-weight: 500; }
        .dp-opt-word { font-size: 1.5rem; font-weight: 500; }
        .dp-opt:disabled { cursor: default; }
        .dp-opt.is-correct { background: #E3F2E9; border-color: #8CC7A2; box-shadow: 0 3px 0 #BFE0CC; color: #1F5A38; }
        .dp-opt.is-wrong { background: #F8E1DE; border-color: #E3A39B; box-shadow: 0 3px 0 #EBBBB5; color: #86281F; }
        .dp-opt.is-dim { opacity: .55; }

        .dp-foot { min-height: 56px; margin-top: 1rem; display: flex; flex-direction: column; align-items: stretch; gap: .6rem; }

        /* learn screen */
        .dp-learn { display: flex; flex-direction: column; align-items: center; gap: 1rem; text-align: center; padding-bottom: .5rem; }
        .dp-new { display: inline-block; padding: .15rem .65rem; border-radius: 999px; background: var(--nc-tint); color: var(--nc-primary-dark); font-weight: 700; font-size: .8rem; letter-spacing: .04em; text-transform: uppercase; }
        .dp-learn .nc-sheet { width: min(220px, 60vw); aspect-ratio: 1 / 1; display: grid; place-items: center; font-size: clamp(5rem, 22vw, 7.5rem); line-height: 1; }
        .dp-meaning { font-size: 1.6rem; font-weight: 700; }
        .dp-examples { width: 100%; text-align: left; display: flex; flex-direction: column; gap: .5rem; margin-top: .25rem; }
        .dp-ex { display: flex; align-items: center; gap: .75rem; padding: .6rem .8rem; background: #fff; border: 1px solid var(--nc-border); border-radius: 12px; }
        .dp-ex-word { font-size: 1.5rem; min-width: 4.5rem; }
        .dp-ex-info { flex: 1; min-width: 0; line-height: 1.3; }
        .dp-ex-info small { display: block; color: var(--nc-muted); }
        .dp-play { flex: none; display: inline-flex; align-items: center; justify-content: center; width: 40px; height: 40px; border-radius: 50%;
                   border: 2px solid var(--nc-guide); background: #fff; color: var(--nc-primary-dark); }
        .dp-play:hover { border-color: var(--nc-primary); }
        .dp-actions { display: flex; flex-direction: column; gap: .6rem; width: 100%; margin-top: .5rem; }
        .dp-actions .btn { width: 100%; padding-top: .7rem; padding-bottom: .7rem; font-size: 1.05rem; }

        .dp-message { text-align: center; padding: 3rem 0; }
        .dp-message h1 { font-size: 1.8rem; }

        @media (max-width: 420px) { .dp-opt { min-height: 58px; font-size: 1rem; } .dp-opt-big { font-size: 1.8rem; } }
        @media (prefers-reduced-motion: reduce) { .dp-bar-fill, .dp-opt { transition: none; } .dp-opt:hover:not(:disabled) { transform: none; } }
    </style>
</asp:Content>

<asp:Content ID="DailyBody" ContentPlaceHolderID="MainContent" runat="server">
    <div id="dp" class="dp"
         data-api="<%= ResolveUrl("~/Member/DailySession.ashx") %>"
         data-home="<%= ResolveUrl("~/Member/Practice") %>"
         data-login="<%= ResolveUrl("~/Login") %>">
        <p class="dp-message text-muted">Getting today's characters ready&hellip;</p>
    </div>
    <p id="dpLive" class="visually-hidden" aria-live="polite"></p>

    <script>
    (function () {
        'use strict';

        var root = document.getElementById('dp');
        var live = document.getElementById('dpLive');
        var API = root.getAttribute('data-api');
        var HOME = root.getAttribute('data-home');
        var LOGIN = root.getAttribute('data-login');

        var GOOD = 4;          // a character is finished for today once its strength reaches this
        var MAX_ASKS = 4;      // most times one character is asked in a session
        var GAP = 3;           // screens between asking the same character again
        var advanceTimer = null;
        var audio = null;
        var S = null;

        // ---------- small helpers ----------

        function el(tag, cls, text) {
            var e = document.createElement(tag);
            if (cls) e.className = cls;
            if (text !== undefined && text !== null) e.textContent = text;
            return e;
        }
        function shuffle(a) {
            for (var i = a.length - 1; i > 0; i--) {
                var j = Math.floor(Math.random() * (i + 1));
                var t = a[i]; a[i] = a[j]; a[j] = t;
            }
            return a;
        }
        function norm(s) { return (s === null || s === undefined ? '' : String(s)).trim().toLowerCase(); }
        function tokens(m) {
            return norm(m).split(/[;,]/).map(function (x) { return x.trim(); }).filter(Boolean);
        }
        // two meanings "overlap" when they share a word, e.g. "day, sun" and "sun": too close to use as a wrong answer
        function overlap(a, b) {
            var tb = tokens(b);
            return tokens(a).some(function (x) { return tb.indexOf(x) >= 0; });
        }
        function unique(list, keyFn) {
            var seen = {};
            return list.filter(function (x) {
                var k = keyFn(x);
                if (seen[k]) return false;
                seen[k] = true;
                return true;
            });
        }
        function say(text) { live.textContent = ''; setTimeout(function () { live.textContent = text; }, 30); }
        function clearRoot() { root.textContent = ''; }

        function playAudio(url) {
            if (!url) return;
            try {
                if (audio) audio.pause();
                audio = new Audio(url);
                var p = audio.play();
                if (p && p.catch) p.catch(function () { });
            } catch (e) { }
        }

        // ---------- talking to the server ----------

        function post(action, data) {
            var body = new URLSearchParams();
            body.append('action', action);
            Object.keys(data || {}).forEach(function (k) { body.append(k, data[k]); });
            return fetch(API, {
                method: 'POST', credentials: 'same-origin', cache: 'no-store',
                // the extra header proves the request came from this page: another site's form can't add one
                headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'X-Requested-With': 'fetch' },
                body: body.toString()
            }).then(function (r) {
                if (!r.ok) throw new Error('save failed');
                return r.json();
            });
        }
        // saves go out one after another; a failed save is noted but never stops the session
        function save(action, data) {
            S.saveChain = S.saveChain.then(function () { return post(action, data); })
                .then(function (r) { if (r && r.levelUp && !S.newLevel) S.newLevel = r.levelUp; })
                .catch(function () { S.saveFailed = true; });
        }

        // ---------- starting ----------

        function load() {
            fetch(API + '?action=start', { credentials: 'same-origin', cache: 'no-store' })
                .then(function (r) {
                    if (r.status === 401) { window.location.href = LOGIN; return null; }
                    if (!r.ok) {
                        // keep what the server said, so the error screen can show it
                        return r.text().then(function (body) {
                            var msg = '';
                            try { msg = JSON.parse(body).error || ''; } catch (e) { msg = ''; }
                            var err = new Error('load failed');
                            err.detail = 'HTTP ' + r.status + (msg ? ' \u2013 ' + msg : ' (the server sent a page, not data)');
                            throw err;
                        });
                    }
                    return r.json();
                })
                .then(function (data) { if (data) init(data); })
                .catch(showLoadError);
        }

        function showLoadError(err) {
            clearRoot();
            var box = el('div', 'dp-message');
            box.appendChild(el('h1', null, 'We could not load today\u2019s practice'));
            box.appendChild(el('p', 'text-muted', 'Check your connection and try again.'));
            var detail = err && err.detail ? err.detail : (err && err.message ? err.message : '');
            if (detail) box.appendChild(el('p', 'small text-muted', 'Technical detail: ' + detail));
            var again = el('button', 'btn btn-primary', 'Try again');
            again.type = 'button';
            again.addEventListener('click', function () { clearRoot(); root.appendChild(el('p', 'dp-message text-muted', 'Loading\u2026')); load(); });
            box.appendChild(again);
            root.appendChild(box);
        }

        function init(data) {
            var items = data.items || [];
            S = {
                items: items, byId: {}, total: items.length, doneCount: 0,
                newLevel: null, strength: {}, asked: {}, lastType: {}, finished: {},
                pending: [], screen: 0, lastId: null, current: null, locked: false,
                saveChain: Promise.resolve(), saveFailed: false,
                chars: [], words: []
            };

            // every character and word we know about can be a wrong answer
            var seenChar = {}, seenWord = {};
            (data.poolChars || []).concat(items).forEach(function (c) {
                if (seenChar[c.id]) return;
                seenChar[c.id] = true;
                S.chars.push(c);
            });
            (data.poolWords || []).forEach(function (w) {
                if (seenWord[w.w]) return;
                seenWord[w.w] = true;
                S.words.push({ w: w.w, m: w.m });
            });
            items.forEach(function (it) {
                S.byId[it.id] = it;
                S.strength[it.id] = it.isNew ? 2 : Math.max(2, Math.min(4, it.strength || 3));   // stored strength, kept to 2-4
                S.asked[it.id] = 0;
                (it.examples || []).forEach(function (e) {
                    if (!seenWord[e.w]) { seenWord[e.w] = true; S.words.push({ w: e.w, m: e.m }); }
                });
            });

            items.forEach(function (it) {
                if (it.isNew) S.pending.push({ id: it.id, kind: 'learn', notBefore: 0 });
                else if (pickQuestion(it)) S.pending.push({ id: it.id, kind: 'ask', notBefore: 0 });
                else markDone(it.id);   // nothing to ask about this one
            });
            shuffle(S.pending);

            if (window.__dpExpose) window.__dpState = S;   // only set by the test page

            if (S.total === 0) { showEmpty(); return; }
            next();
        }

        // ---------- questions ----------

        function readings(it, limit) {
            function pairs(kana, romaji, kind) {
                var k = kana ? kana.split(/[、,]\s*/).map(function (x) { return x.trim(); }).filter(Boolean) : [];
                var r = romaji ? romaji.split(/[、,]\s*/).map(function (x) { return x.trim(); }).filter(Boolean) : [];
                if (k.length === 0) return r.map(function (x) { return { kana: '', romaji: x, kind: kind }; });
                return k.map(function (x, i) { return { kana: x, romaji: r.length === k.length ? r[i] : '', kind: kind }; });
            }
            return pairs(it.on, it.onR, 'on').concat(pairs(it.kun, it.kunR, 'kun')).slice(0, limit);
        }

        function wrongFrom(list, n) { return shuffle(list).slice(0, n); }

        // Builds one question of the given type, or null when there are not enough wrong answers for it
        function buildQuestion(it, type) {
            var others, wrong, ex, exs;

            if (type === 'sound') {
                if (!it.romaji) return null;
                others = S.chars.filter(function (c) { return c.type === it.type && c.id !== it.id && c.romaji && norm(c.romaji) !== norm(it.romaji); });
                wrong = wrongFrom(unique(others, function (c) { return norm(c.romaji); }), 5);
                return finish({ type: type, prompt: { kind: 'symbol', symbol: it.symbol, label: 'What sound is this?' },
                    correct: { text: it.romaji }, wrong: wrong.map(function (c) { return { text: c.romaji }; }) });
            }
            if (type === 'kana') {
                if (!it.romaji) return null;
                others = S.chars.filter(function (c) { return c.type === it.type && c.id !== it.id && c.symbol && norm(c.romaji) !== norm(it.romaji); });
                wrong = wrongFrom(unique(others, function (c) { return c.symbol; }), 5);
                return finish({ type: type, prompt: { kind: 'text', text: it.romaji, label: 'Which character makes this sound?' },
                    correct: { text: it.symbol, big: true }, wrong: wrong.map(function (c) { return { text: c.symbol, big: true }; }) });
            }
            if (type === 'meaning' || type === 'kanji') {
                if (!it.meaning) return null;
                others = S.chars.filter(function (c) { return c.type === 'Kanji' && c.id !== it.id && c.meaning && c.symbol && !overlap(c.meaning, it.meaning); });
                if (type === 'meaning') {
                    wrong = wrongFrom(unique(others, function (c) { return norm(c.meaning); }), 5);
                    return finish({ type: type, prompt: { kind: 'symbol', symbol: it.symbol, label: 'What does this mean?', chips: readings(it, 4) },
                        correct: { text: it.meaning }, wrong: wrong.map(function (c) { return { text: c.meaning }; }) });
                }
                wrong = wrongFrom(unique(others, function (c) { return c.symbol; }), 5);
                return finish({ type: type, prompt: { kind: 'text', text: it.meaning, label: 'Which kanji means this?' },
                    correct: { text: it.symbol, big: true }, wrong: wrong.map(function (c) { return { text: c.symbol, big: true }; }) });
            }
            if (type === 'wordMeaning' || type === 'meaningWord') {
                exs = (it.examples || []).filter(function (e) { return e.w && e.m; });
                if (!exs.length) return null;
                ex = exs[Math.floor(Math.random() * exs.length)];
                others = S.words.filter(function (w) { return w.w !== ex.w && w.m && !overlap(w.m, ex.m); });
                if (type === 'wordMeaning') {
                    wrong = wrongFrom(unique(others, function (w) { return norm(w.m); }), 5);
                    return finish({ type: type, word: ex.w, prompt: { kind: 'word', symbol: ex.w, sub: ex.r, label: 'What does this word mean?' },
                        correct: { text: ex.m }, wrong: wrong.map(function (w) { return { text: w.m }; }) });
                }
                wrong = wrongFrom(unique(others, function (w) { return w.w; }), 5);
                return finish({ type: type, word: ex.w, prompt: { kind: 'text', text: ex.m, label: 'Which word means this?' },
                    correct: { text: ex.w, word: true }, wrong: wrong.map(function (w) { return { text: w.w, word: true }; }) });
            }
            return null;

            // one right answer plus the wrong ones, shuffled; at least three choices or no question
            function finish(q) {
                if (q.wrong.length < 2) return null;
                var opts = [Object.assign({ correct: true }, q.correct)].concat(q.wrong.map(function (w) { return Object.assign({ correct: false }, w); }));
                q.options = shuffle(opts);
                return q;
            }
        }

        function pickQuestion(it) {
            var types = it.type === 'Kanji' ? ['meaning', 'kanji', 'wordMeaning', 'meaningWord'] : ['sound', 'kana'];
            shuffle(types);
            var last = S.lastType[it.id];
            // a different kind of question from last time, when there is one
            types.sort(function (a, b) { return (a === last ? 1 : 0) - (b === last ? 1 : 0); });
            for (var i = 0; i < types.length; i++) {
                var q = buildQuestion(it, types[i]);
                if (q) return q;
            }
            return null;
        }

        // ---------- the loop ----------

        function markDone(id) {
            if (S.finished[id]) return;
            S.finished[id] = true;
            S.doneCount++;
        }

        function next() {
            clearTimeout(advanceTimer);
            S.locked = false;
            if (S.doneCount >= S.total || S.pending.length === 0) { finishSession(); return; }

            // characters asked again wait a few screens; if only waiting ones are left, take the nearest
            var avail = S.pending.filter(function (t) { return t.notBefore <= S.screen; });
            if (!avail.length) {
                var min = Math.min.apply(null, S.pending.map(function (t) { return t.notBefore; }));
                avail = S.pending.filter(function (t) { return t.notBefore === min; });
            }
            var other = avail.filter(function (t) { return t.id !== S.lastId; });
            if (other.length) avail = other;

            var task = avail[Math.floor(Math.random() * avail.length)];
            S.pending.splice(S.pending.indexOf(task), 1);
            S.lastId = task.id;
            var it = S.byId[task.id];

            if (task.kind === 'learn') { showLearn(it); return; }
            var q = pickQuestion(it);
            if (!q) { markDone(it.id); next(); return; }
            showQuestion(it, q);
        }

        function topBar() {
            var bar = el('div', 'dp-top');
            var back = el('a', 'dp-back', '←');
            back.href = HOME;
            back.setAttribute('aria-label', 'Back to Practice');
            bar.appendChild(back);

            var track = el('div', 'dp-bar');
            track.setAttribute('role', 'progressbar');
            track.setAttribute('aria-valuemin', '0');
            track.setAttribute('aria-valuemax', String(S.total));
            track.setAttribute('aria-valuenow', String(S.doneCount));
            track.setAttribute('aria-label', 'Characters finished today');
            var fill = el('div', 'dp-bar-fill');
            fill.style.width = (S.total ? Math.round(S.doneCount * 100 / S.total) : 0) + '%';
            track.appendChild(fill);
            bar.appendChild(track);

            bar.appendChild(el('span', 'dp-count', S.doneCount + ' / ' + S.total));
            return bar;
        }

        function chipsEl(list) {
            var wrap = el('div', 'dp-chips');
            list.forEach(function (r) {
                var chip = el('div', 'dp-chip dp-chip-' + r.kind);
                if (r.romaji) chip.appendChild(el('span', null, r.romaji));
                if (r.kana) { var k = el('span', null, r.kana); k.lang = 'ja'; chip.appendChild(k); }
                wrap.appendChild(chip);
            });
            return wrap;
        }

        // ---------- learn screen ----------

        function showLearn(it) {
            S.screen++;
            S.current = { kind: 'learn', id: it.id };
            clearRoot();
            root.appendChild(topBar());

            var box = el('div', 'dp-learn');
            box.appendChild(el('span', 'dp-new', 'New'));

            var sheet = el('div', 'nc-sheet', it.symbol);
            sheet.lang = 'ja';
            box.appendChild(sheet);

            if (it.type === 'Kanji') {
                box.appendChild(el('div', 'dp-meaning', it.meaning || it.romaji));
                var rs = readings(it, 6);
                if (rs.length) box.appendChild(chipsEl(rs));
            } else {
                box.appendChild(el('p', 'dp-label', 'This is read as'));
                box.appendChild(el('div', 'dp-meaning', it.romaji));
            }

            if (it.audio) {
                var say1 = el('button', 'btn btn-outline-primary btn-sm', '▶  Listen');
                say1.type = 'button';
                say1.addEventListener('click', function () { playAudio(it.audio); });
                box.appendChild(say1);
            }

            var exs = it.examples || [];
            if (exs.length) {
                var list = el('div', 'dp-examples');
                exs.forEach(function (e) {
                    var row = el('div', 'dp-ex');
                    var w = el('div', 'dp-ex-word', e.w); w.lang = 'ja';
                    row.appendChild(w);
                    var info = el('div', 'dp-ex-info');
                    if (e.r) { var rd = el('small', null, e.r); rd.lang = 'ja'; info.appendChild(rd); }
                    info.appendChild(el('span', null, e.m));
                    row.appendChild(info);
                    if (e.a) {
                        var pl = el('button', 'dp-play', '▶');
                        pl.type = 'button';
                        pl.setAttribute('aria-label', 'Play ' + e.w);
                        pl.addEventListener('click', function () { playAudio(e.a); });
                        row.appendChild(pl);
                    }
                    list.appendChild(row);
                });
                box.appendChild(list);
            }

            var actions = el('div', 'dp-actions');
            var got = el('button', 'btn btn-primary', 'Got it');
            got.type = 'button';
            got.addEventListener('click', function () { learned(it, false); });
            var know = el('button', 'btn btn-outline-primary', 'I already know this');
            know.type = 'button';
            know.addEventListener('click', function () { learned(it, true); });
            actions.appendChild(got);
            actions.appendChild(know);
            box.appendChild(actions);

            root.appendChild(box);
            window.scrollTo(0, 0);
        }

        function learned(it, alreadyKnew) {
            if (S.locked) return;
            S.locked = true;
            if (audio) audio.pause();
            save('learned', { id: it.id });
            if (alreadyKnew) S.strength[it.id] = GOOD;          // one question to check it
            if (pickQuestion(it)) S.pending.push({ id: it.id, kind: 'ask', notBefore: S.screen + GAP });
            else markDone(it.id);
            next();
        }

        // ---------- question screen ----------

        function showQuestion(it, q) {
            S.screen++;
            S.current = { kind: 'ask', id: it.id, q: q };
            clearRoot();
            root.appendChild(topBar());

            var stage = el('div', 'dp-stage');
            stage.appendChild(el('p', 'dp-label', q.prompt.label));
            var p = q.prompt;
            if (p.kind === 'symbol') {
                var s1 = el('div', 'dp-symbol', p.symbol); s1.lang = 'ja'; stage.appendChild(s1);
            } else if (p.kind === 'word') {
                var s2 = el('div', 'dp-word', p.symbol); s2.lang = 'ja'; stage.appendChild(s2);
                if (p.sub) { var sub = el('div', 'dp-sub', p.sub); sub.lang = 'ja'; stage.appendChild(sub); }
            } else {
                stage.appendChild(el('div', 'dp-text', p.text));
            }
            if (p.chips && p.chips.length) stage.appendChild(chipsEl(p.chips));
            root.appendChild(stage);

            var opts = el('div', 'dp-options');
            opts.setAttribute('role', 'group');
            opts.setAttribute('aria-label', 'Answers');
            q.options.forEach(function (o, i) {
                var b = el('button', 'dp-opt' + (o.big ? ' dp-opt-big' : '') + (o.word ? ' dp-opt-word' : ''), o.text);
                b.type = 'button';
                if (o.big || o.word) b.lang = 'ja';
                b.setAttribute('data-i', String(i));
                b.addEventListener('click', function () { choose(i); });
                opts.appendChild(b);
            });
            root.appendChild(opts);

            var foot = el('div', 'dp-foot');
            foot.id = 'dpFoot';
            root.appendChild(foot);
            window.scrollTo(0, 0);
        }

        function choose(index) {
            if (S.locked || !S.current || S.current.kind !== 'ask') return;
            S.locked = true;

            var id = S.current.id, q = S.current.q;
            var ok = !!q.options[index].correct;
            var buttons = root.querySelectorAll('.dp-opt');
            for (var i = 0; i < buttons.length; i++) {
                buttons[i].disabled = true;
                if (q.options[i].correct) buttons[i].classList.add('is-correct');
                else if (i === index) buttons[i].classList.add('is-wrong');
                else buttons[i].classList.add('is-dim');
            }

            // strength: right +1, wrong -1, between 1 and 5
            var s = S.strength[id];
            s = ok ? Math.min(5, s + 1) : Math.max(1, s - 1);
            S.strength[id] = s;
            S.asked[id]++;
            S.lastType[id] = q.type;
            var giveUp = s < GOOD && S.asked[id] >= MAX_ASKS;

            // what was chosen, not whether it was right: the server checks it
            save('answer', { id: id, type: q.type, answer: q.options[index].text, word: q.word || '', giveUp: giveUp ? 1 : 0 });

            if (s >= GOOD || giveUp) markDone(id);
            else S.pending.push({ id: id, kind: 'ask', notBefore: S.screen + GAP });

            // keep the bar and count current
            var fill = root.querySelector('.dp-bar-fill');
            if (fill) fill.style.width = Math.round(S.doneCount * 100 / S.total) + '%';
            var count = root.querySelector('.dp-count');
            if (count) count.textContent = S.doneCount + ' / ' + S.total;

            if (ok) {
                say('Correct');
                advanceTimer = setTimeout(next, 800);
            } else {
                say('Not quite. The correct answer is ' + q.options.filter(function (o) { return o.correct; })[0].text);
                var foot = document.getElementById('dpFoot');
                var cont = el('button', 'btn btn-primary', 'Continue');
                cont.type = 'button';
                cont.addEventListener('click', next);
                foot.appendChild(cont);
                cont.focus();
            }
        }

        // number keys pick an answer
        document.addEventListener('keydown', function (e) {
            if (!S || !S.current || S.current.kind !== 'ask' || S.locked) return;
            if (e.ctrlKey || e.metaKey || e.altKey) return;
            var n = parseInt(e.key, 10);
            if (n >= 1 && n <= S.current.q.options.length) { e.preventDefault(); choose(n - 1); }
        });

        // ---------- the ends ----------

        function showEmpty() {
            clearRoot();
            var box = el('div', 'dp-message');
            box.appendChild(el('h1', null, 'Nothing to practice yet'));
            box.appendChild(el('p', 'text-muted', 'There are no characters available for you today.'));
            var a = el('a', 'btn btn-primary', 'Back to Practice');
            a.href = HOME;
            box.appendChild(a);
            root.appendChild(box);
        }

        function finishSession() {
            S.current = { kind: 'end' };
            clearRoot();
            root.appendChild(topBar());
            root.appendChild(el('p', 'dp-message text-muted', 'Saving today’s practice…'));

            S.saveChain
                .then(function () { return post('finish', {}); })
                .then(function (r) { showDone(r && typeof r.streak === 'number' ? r.streak : null, true); })
                .catch(function () { showDone(null, false); });
        }

        function showDone(streak, saved) {
            clearRoot();
            root.appendChild(topBar());
            var box = el('div', 'dp-message');
            box.appendChild(el('h1', null, 'That’s today’s practice done'));
            if (S.newLevel) box.appendChild(el('p', 'lead fw-semibold', 'New level unlocked: ' + S.newLevel));
            if (streak !== null) box.appendChild(el('p', 'lead', streak + (streak === 1 ? ' day' : ' days') + ' in a row'));
            if (!saved || S.saveFailed) {
                box.appendChild(el('p', 'text-muted', 'We could not save everything. Check your connection; your next practice will still work.'));
            }
            var row = el('div', 'd-flex flex-column gap-2 align-items-center');
            var home = el('a', 'btn btn-primary', 'Back to Practice');
            home.href = HOME;
            var again = el('button', 'btn btn-outline-primary', 'Practice these again');
            again.type = 'button';
            again.addEventListener('click', function () { clearRoot(); root.appendChild(el('p', 'dp-message text-muted', 'Loading…')); load(); });
            row.appendChild(home);
            row.appendChild(again);
            box.appendChild(row);
            root.appendChild(box);
            say('Practice finished');
            window.scrollTo(0, 0);
        }

        load();
    })();
    </script>
</asp:Content>


