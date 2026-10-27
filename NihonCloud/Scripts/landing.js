// @ts-nocheck
/*
  NihonCloud landing page script. Self-contained: it carries its own copy of the stroke helper (LandingStroke),
  so it does not depend on which version of nihon-stroke.js is in the project. Needs only hanzi-writer.min.js.
  Stroke files are read from /Content/strokes/ (next to this script's own folder), with the jsDelivr CDN as a fallback.
*/
/*
  NihonCloud stroke helper: stroke-order animation, tracing and pronunciation.
  Needs hanzi-writer.min.js loaded first.

  Stroke data: one JSON file per library character in /Content/strokes/<unicode code point in hex>.json
  (from the hanzi-writer-data-jp package), so the site works with no internet. If a local file is missing,
  the jsDelivr CDN is tried as a fallback.

  Watch:     var w = NihonStroke.create('boxId', '木');          w.play();  w.nextStroke(onStatus);
  Practice:  var p = NihonStroke.create('boxId', '木', { showOutline: false, hintAfterMisses: 1 });
             p.practice(function (mistakes) { ... });
  Sound:     NihonStroke.speak('き');

  Added for the landing page (nothing above changed):
  Numbered:  w.playNumbered({ onStroke: function (n, total) {}, onDone: function (total) {} });
             draws stroke by stroke with a small number at the start of each stroke
  Pause:     w.pause();  w.resume();  w.stop();
  Options:   strokeColor, outlineColor, drawingColor, strokeAnimationSpeed, delayBetweenStrokes
*/
var LandingStroke = (function () {
    // Where the local stroke files live, worked out from where this script was loaded (so it also works
    // when the site runs in a virtual directory). The page may set window.NIHON_STROKE_BASE to override it.
    var localBase = (function () {
        if (window.NIHON_STROKE_BASE) return window.NIHON_STROKE_BASE;
        var script = document.currentScript;
        if (!script || !script.src) return '';
        return script.src.replace(/Scripts\/landing\.js.*$/i, 'Content/strokes/');
    })();

    function localUrl(character) {
        return localBase + character.codePointAt(0).toString(16) + '.json';
    }

    function cdnUrl(character) {
        return 'https://cdn.jsdelivr.net/npm/@k1low/hanzi-writer-data-jp@0.8.0/' + encodeURIComponent(character) + '.json';
    }

    function fetchJson(url) {
        return fetch(url).then(function (res) {
            if (!res.ok) throw new Error('No stroke data at ' + url);
            return res.json();
        });
    }

    // The data splits the looped stroke of these hiragana into pieces (あ has 4 pieces but 3 real strokes).
    // Each list is the piece numbers (from 1) that together make one real stroke.
    var JOINED = {
        'あ': [3, 4], 'お': [2, 3], 'す': [2, 3], 'な': [4, 5], 'ぬ': [2, 3, 4],
        'ね': [2, 3], 'の': [1, 2], 'は': [3, 4], 'ほ': [4, 5], 'ま': [3, 4],
        'み': [1, 2], 'む': [2, 3], 'め': [2, 3], 'よ': [2, 3], 'る': [1, 2]
    };

    // Glue the pieces back into one stroke: shapes are combined, centre lines joined end to end
    function joinSplitStrokes(character, data) {
        var pieces = JOINED[character];
        if (!pieces) return data;

        var first = pieces[0] - 1, last = pieces[pieces.length - 1] - 1;
        var shape = data.strokes[first];
        var line = data.medians[first].slice();

        for (var i = first + 1; i <= last; i++) {
            // A piece's centre line starts with a lead-in point; continue from the point nearest where the line so far ends
            var next = data.medians[i], end = line[line.length - 1], nearest = 0, best = Infinity;
            for (var k = 0; k < next.length; k++) {
                var distance = Math.hypot(next[k][0] - end[0], next[k][1] - end[1]);
                if (distance < best) { best = distance; nearest = k; }
            }
            shape += ' ' + data.strokes[i];
            line = line.concat(next.slice(nearest + 1));
        }

        return {
            strokes: data.strokes.slice(0, first).concat([shape], data.strokes.slice(last + 1)),
            medians: data.medians.slice(0, first).concat([line], data.medians.slice(last + 1))
        };
    }

    function loadStrokes(character, onLoad, onError) {
        var request = localBase
            ? fetchJson(localUrl(character)).catch(function () { return fetchJson(cdnUrl(character)); })
            : fetchJson(cdnUrl(character));
        request
            .then(function (data) { onLoad(joinSplitStrokes(character, data)); })
            .catch(onError);
    }

    // Colours come from Bootstrap's CSS variables so the drawing matches the site
    function css(name, fallback) {
        var value = getComputedStyle(document.documentElement).getPropertyValue(name).trim();
        return value || fallback;
    }

    var SVG_NS = 'http://www.w3.org/2000/svg';

    function create(boxOrId, character, options) {
        options = options || {};
        var box = typeof boxOrId === 'string' ? document.getElementById(boxOrId) : boxOrId;
        var size = options.size || box.clientWidth || 260;
        box.innerHTML = '';

        var primary = css('--bs-primary', '#0d6efd');
        var writer = HanziWriter.create(box, character, {
            width: size,
            height: size,
            padding: Math.round(size * 0.06),
            showOutline: options.showOutline !== false,
            showCharacter: false,
            strokeColor: options.strokeColor || css('--bs-body-color', '#212529'),
            outlineColor: options.outlineColor || css('--bs-border-color', '#dee2e6'),
            drawingColor: options.drawingColor || primary,
            highlightColor: options.drawingColor || primary,
            drawingWidth: Math.max(14, size / 22),
            delayBetweenStrokes: options.delayBetweenStrokes === undefined ? 250 : options.delayBetweenStrokes,
            strokeAnimationSpeed: options.strokeAnimationSpeed || 1,
            showHintAfterMisses: options.hintAfterMisses === undefined ? 2 : options.hintAfterMisses,
            charDataLoader: loadStrokes,
            onLoadCharDataError: function () {
                box.innerHTML = '<p class="text-muted small p-2">Stroke order for ' + character + ' is not available.</p>';
                if (options.onLoadError) options.onLoadError();
            }
        });

        var step = 0;
        var playToken = 0;      // changes whenever a numbered playback is stopped or restarted
        var numberColor = options.drawingColor || primary;

        // Small numbered badges at the start of each stroke. They are added inside the same
        // transformed group Hanzi Writer draws in, so they line up with the strokes at any size.
        function strokeLayer() {
            var svg = box.querySelector('svg');
            if (!svg) return null;
            var group = svg.querySelector('g[transform]');
            if (!group) return null;
            var layer = group.querySelector('.nc-stroke-numbers');
            if (!layer) {
                layer = document.createElementNS(SVG_NS, 'g');
                layer.setAttribute('class', 'nc-stroke-numbers');
                layer.setAttribute('aria-hidden', 'true');
                group.appendChild(layer);
            }
            return layer;
        }

        function clearNumbers() {
            var layer = box.querySelector('.nc-stroke-numbers');
            if (layer) layer.innerHTML = '';
        }

        // points: the centre line of one stroke, [{x, y}, ...] in Hanzi Writer's own drawing space
        function addNumber(number, points) {
            var layer = strokeLayer();
            if (!layer || !points || !points.length) return;

            // Put the badge just behind the start of the stroke, so it does not sit on top of the line
            var a = points[0], b = points[Math.min(3, points.length - 1)];
            var dx = b.x - a.x, dy = b.y - a.y, length = Math.hypot(dx, dy) || 1;
            var x = a.x - (dx / length) * 62, y = a.y - (dy / length) * 62;
            x = Math.max(45, Math.min(979, x));
            y = Math.max(-70, Math.min(850, y));

            var g = document.createElementNS(SVG_NS, 'g');
            // The drawing space is upside down (y points up), so the text is flipped back
            g.setAttribute('transform', 'translate(' + x + ' ' + y + ') scale(1 -1)');
            g.setAttribute('class', 'nc-stroke-number');

            var circle = document.createElementNS(SVG_NS, 'circle');
            circle.setAttribute('r', '36');
            circle.setAttribute('fill', numberColor);
            var text = document.createElementNS(SVG_NS, 'text');
            text.setAttribute('text-anchor', 'middle');
            text.setAttribute('dominant-baseline', 'central');
            text.setAttribute('y', '3');
            text.setAttribute('font-size', '46');
            text.setAttribute('font-weight', '700');
            text.setAttribute('font-family', 'system-ui, sans-serif');
            text.setAttribute('fill', '#fff');
            text.textContent = String(number);
            g.appendChild(circle);
            g.appendChild(text);
            layer.appendChild(g);
        }

        return {
            // Draw every stroke in order
            play: function (onDone) {
                playToken++;
                clearNumbers();
                writer.cancelQuiz();
                step = 0;
                writer.hideCharacter();
                writer.animateCharacter({ onComplete: onDone });
            },
            // Draw one stroke per call; onStatus(current, total)
            nextStroke: function (onStatus) {
                writer.getCharacterData().then(function (data) {
                    var total = data.strokes.length;
                    if (step === 0 || step >= total) {
                        writer.hideCharacter();
                        step = 0;
                    }
                    writer.animateStroke(step);
                    step++;
                    if (onStatus) onStatus(step, total);
                });
            },
            // Draw stroke by stroke, with a number at the start of each one.
            // opts: onStroke(n, total) as each stroke starts; onDone(total) after the last; numbers: false to hide numbers
            playNumbered: function (opts) {
                opts = opts || {};
                var token = ++playToken;
                writer.cancelQuiz();
                step = 0;
                writer.hideCharacter();
                clearNumbers();

                writer.getCharacterData().then(function (data) {
                    var total = data.strokes.length;
                    var next = 0;

                    function drawNext() {
                        if (token !== playToken) return;            // stopped or restarted meanwhile
                        if (next >= total) { if (opts.onDone) opts.onDone(total); return; }
                        var index = next++;
                        if (opts.numbers !== false) addNumber(index + 1, data.strokes[index].points);
                        if (opts.onStroke) opts.onStroke(index + 1, total);

                        var finished = false;
                        function done() {
                            if (finished) return;
                            finished = true;
                            drawNext();
                        }
                        var result = writer.animateStroke(index, { onComplete: done });
                        if (result && typeof result.then === 'function') result.then(done);
                    }
                    drawNext();
                });
            },
            // Freeze or continue a running animation (the landing page pauses on hover)
            pause: function () { writer.pauseAnimation(); },
            resume: function () { writer.resumeAnimation(); },
            // Stop a numbered playback; whatever is drawn stays
            stop: function () { playToken++; },
            // The learner traces; wrong strokes are rejected. onComplete(totalMistakes)
            practice: function (onComplete, onMistake) {
                writer.quiz({
                    onMistake: function () { if (onMistake) onMistake(); },
                    onComplete: function (summary) { if (onComplete) onComplete(summary.totalMistakes); }
                });
            },
            // Show the finished character (all strokes drawn, nothing animating)
            showFull: function () {
                playToken++;
                writer.showCharacter();
            },
            reset: function () {
                playToken++;
                writer.cancelQuiz();
                writer.hideCharacter();
                clearNumbers();
                step = 0;
            }
        };
    }

    // Pronounce Japanese text with the browser's built-in voice
    function speak(text) {
        if (!('speechSynthesis' in window)) return false;
        var utterance = new SpeechSynthesisUtterance(text);
        utterance.lang = 'ja-JP';
        utterance.rate = 0.8;
        window.speechSynthesis.cancel();
        window.speechSynthesis.speak(utterance);
        return true;
    }

    return { create: create, speak: speak };
})();

/*
  Landing page behaviour: the hero drawing loop, the try-it canvas, the audio button, the flashcard,
  scroll-in fades and the number count-up. Everything with a character or a number in it comes from the
  server as JSON in <script id="lp-data"> (read from the database in LandingData), nothing is hardcoded here.
  Needs hanzi-writer.min.js and nihon-stroke.js. If they are missing, the page still shows static characters.
*/
(function () {
    'use strict';

    function $(id) { return document.getElementById(id); }

    var data = {};
    try { data = JSON.parse($('lp-data').textContent) || {}; } catch (e) { data = {}; }

    var reducedMotion = !!(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);
    var canDraw = typeof HanziWriter !== 'undefined' && typeof LandingStroke !== 'undefined';

    function typeLabel(type) { return type === 'Kanji' ? 'Kanji' : type; }

    // A timer that can be frozen and continued, so pausing the hero also pauses the "hold" before the next character
    function makeTimer() {
        var id = null, fn = null, remaining = 0, startedAt = 0, frozen = false;
        function fire() { id = null; var f = fn; fn = null; if (f) f(); }
        return {
            later: function (callback, ms) {
                if (id) clearTimeout(id);
                fn = callback; remaining = ms; startedAt = Date.now();
                id = frozen ? null : setTimeout(fire, ms);
            },
            pause: function () {
                frozen = true;
                if (id) { clearTimeout(id); id = null; remaining -= Date.now() - startedAt; }
            },
            resume: function () {
                frozen = false;
                if (fn && !id) { startedAt = Date.now(); id = setTimeout(fire, Math.max(0, remaining)); }
            },
            cancel: function () { if (id) clearTimeout(id); id = null; fn = null; }
        };
    }

    // ---------------------------------------------------------------- scroll-in fades

    function initFades() {
        var items = document.querySelectorAll('.lp-fade');
        if (!items.length) return;
        if (!('IntersectionObserver' in window) || reducedMotion) {
            for (var i = 0; i < items.length; i++) items[i].classList.add('is-in');
            return;
        }
        var observer = new IntersectionObserver(function (entries) {
            entries.forEach(function (entry) {
                if (entry.isIntersecting) { entry.target.classList.add('is-in'); observer.unobserve(entry.target); }
            });
        }, { threshold: 0.12, rootMargin: '0px 0px -40px 0px' });
        for (var j = 0; j < items.length; j++) observer.observe(items[j]);
    }

    // ---------------------------------------------------------------- stats count-up

    function initCountUp() {
        var numbers = document.querySelectorAll('.lp-stat-num[data-count]');
        if (!numbers.length || reducedMotion || !('IntersectionObserver' in window)) return;

        function run(element) {
            var target = parseInt(element.getAttribute('data-count'), 10);
            if (!isFinite(target)) return;
            var start = null, duration = 1100;
            function frame(now) {
                if (start === null) start = now;
                var t = Math.min(1, (now - start) / duration);
                var eased = 1 - Math.pow(1 - t, 3);
                element.textContent = Math.round(target * eased).toLocaleString();
                if (t < 1) requestAnimationFrame(frame);
                else element.textContent = target.toLocaleString();
            }
            requestAnimationFrame(frame);
        }

        var observer = new IntersectionObserver(function (entries) {
            entries.forEach(function (entry) {
                if (entry.isIntersecting) { run(entry.target); observer.unobserve(entry.target); }
            });
        }, { threshold: 0.6 });
        for (var i = 0; i < numbers.length; i++) observer.observe(numbers[i]);
    }

    // ---------------------------------------------------------------- hero: characters draw themselves in a loop

    function initHero() {
        var hero = data.hero || [];
        var stage = $('lpStage'), box = $('lpHeroBox');
        if (!stage || !box || !hero.length) return;

        var typeEl = $('lpStageType'), countEl = $('lpStageCount'), reveal = $('lpReveal');
        var readingEl = $('lpReading'), meaningEl = $('lpMeaning'), pauseBtn = $('lpPause'), live = $('lpLive');
        var HOLD_MS = 2200, FADE_MS = 500;

        var index = 0, runId = 0, writer = null, timer = makeTimer(), size = 0;
        var hoverPaused = false, userPaused = false;
        var hoverSuppressed = false;   // set when the button is pressed, so "Play" really plays while the mouse is still on the stage

        // One announcement for screen readers; the loop itself stays silent
        live.textContent = 'Characters draw themselves here, one stroke at a time: ' +
            hero.map(function (c) { return typeLabel(c.type); }).join(', ') + '.';

        function isPaused() { return hoverPaused || userPaused; }

        function applyPause() {
            if (isPaused()) { timer.pause(); if (writer) writer.pause(); }
            else { timer.resume(); if (writer) writer.resume(); }
            stage.classList.toggle('is-paused', isPaused());
        }

        function showReveal() {
            reveal.classList.add('is-on');
        }

        function scheduleNext() {
            timer.later(function () {
                box.classList.add('is-out');
                timer.later(function () { index = (index + 1) % hero.length; runCycle(); }, FADE_MS);
            }, HOLD_MS);
        }

        // No drawing possible (script missing, or this character's strokes did not load): show it as plain text
        function showStatic(c, myRun) {
            if (myRun !== runId) return;
            box.innerHTML = '<span class="lp-fallback" lang="ja">' + escapeHtml(c.symbol) + '</span>';
            countEl.textContent = '';
            showReveal();
            if (!reducedMotion) scheduleNext();
        }

        function runCycle() {
            var c = hero[index];
            var myRun = ++runId;
            size = Math.round(box.clientWidth) || 360;

            typeEl.textContent = typeLabel(c.type);
            countEl.textContent = '';
            readingEl.textContent = c.reading || '';
            meaningEl.textContent = c.meaning || '';
            reveal.classList.remove('is-on');
            box.classList.remove('is-out');

            if (!canDraw) { showStatic(c, myRun); return; }

            writer = LandingStroke.create(box, c.symbol, {
                size: size,
                showOutline: true,
                hintAfterMisses: false,
                strokeColor: '#2C2C2A',
                outlineColor: '#E4E0D6',
                drawingColor: '#534AB7',
                strokeAnimationSpeed: 1.1,
                delayBetweenStrokes: 180,
                onLoadError: function () { showStatic(c, myRun); }
            });

            if (reducedMotion) {
                // Still: the finished character with its reading, no animation, advanced by the button
                writer.showFull();
                showReveal();
                return;
            }

            writer.playNumbered({
                onStroke: function (n, total) { if (myRun === runId) countEl.textContent = 'Stroke ' + n + ' of ' + total; },
                onDone: function () {
                    if (myRun !== runId) return;
                    countEl.textContent = '';
                    showReveal();        // reading and meaning fade in while the finished character is held
                    scheduleNext();
                }
            });
            if (isPaused()) writer.pause();
        }

        // Pause while the mouse is over the stage. Touch has no hover, so it uses the button.
        stage.addEventListener('pointerenter', function (e) {
            if (e.pointerType === 'mouse' && !hoverSuppressed) { hoverPaused = true; applyPause(); }
        });
        stage.addEventListener('pointerleave', function (e) {
            if (e.pointerType === 'mouse') { hoverSuppressed = false; hoverPaused = false; applyPause(); }
        });

        if (pauseBtn) {
            if (reducedMotion) {
                pauseBtn.textContent = 'Next character';
                pauseBtn.removeAttribute('aria-pressed');
                pauseBtn.addEventListener('click', function () { index = (index + 1) % hero.length; runCycle(); });
            } else {
                pauseBtn.addEventListener('click', function () {
                    hoverSuppressed = true; hoverPaused = false;   // the button decides now, not the hover
                    userPaused = !userPaused;
                    pauseBtn.textContent = userPaused ? 'Play' : 'Pause';
                    pauseBtn.setAttribute('aria-pressed', userPaused ? 'true' : 'false');
                    applyPause();
                });
            }
        }

        // If the stage changes size a lot (rotating a phone), start the current character again at the new size
        var resizeTimer = null;
        window.addEventListener('resize', function () {
            clearTimeout(resizeTimer);
            resizeTimer = setTimeout(function () {
                if (Math.abs((box.clientWidth || 0) - size) > 24) { timer.cancel(); runCycle(); }
            }, 300);
        });

        runCycle();
    }

    function escapeHtml(text) {
        return String(text).replace(/[&<>"']/g, function (ch) {
            return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[ch];
        });
    }

    // ---------------------------------------------------------------- try it now: a tracing canvas, no sign-up

    function initTry() {
        var box = $('lpTryBox'), status = $('lpTryStatus'), cta = $('lpTryCta');
        var again = $('lpTryAgain'), next = $('lpTryNext');
        if (!box || !status) return;

        var chars = data.tryChars || [];
        if (!canDraw || !chars.length) {
            status.textContent = 'The tracing canvas needs scripts to be switched on. Register to practice writing.';
            if (again) again.hidden = true;
            if (next) next.hidden = true;
            return;
        }

        var index = 0, mistakes = 0, run = 0;

        function start() {
            var c = chars[index];
            var myRun = ++run;
            mistakes = 0;
            cta.hidden = true;
            status.textContent = 'Trace ' + c.symbol + (c.reading ? ' (' + c.reading + ')' : '') + '. Start with the first stroke.';

            var writer = LandingStroke.create(box, c.symbol, {
                size: Math.min(340, Math.round(box.clientWidth) || 300),
                showOutline: true,
                hintAfterMisses: 2,
                strokeColor: '#2C2C2A',
                outlineColor: '#C9C4D8',
                drawingColor: '#534AB7',
                onLoadError: function () { if (myRun === run) status.textContent = 'This character could not be loaded. Try another.'; }
            });
            writer.practice(function (total) {
                if (myRun !== run) return;
                status.textContent = (total === 0 ? 'Perfect, no mistakes.' : 'Done, with ' + total + ' mistake' + (total === 1 ? '' : 's') + '.') +
                    ' That is all it takes. Register to keep going.';
                cta.hidden = false;
            }, function () {
                if (myRun !== run) return;
                mistakes++;
                status.textContent = 'Not quite. Follow the outline and try that stroke again.';
            });
        }

        if (again) again.addEventListener('click', start);
        if (next) next.addEventListener('click', function () { index = (index + 1) % chars.length; start(); });

        start();
    }

    // ---------------------------------------------------------------- see and hear: audio button

    function initHear() {
        var button = $('lpHear'), note = $('lpHearNote'), demo = data.demo;
        if (!button) return;

        function voice() {
            var text = (demo && (demo.word || demo.speak)) || '';
            if (text && typeof LandingStroke !== 'undefined' && LandingStroke.speak(text)) {
                note.textContent = 'Played with your browser’s voice.';
            } else {
                note.textContent = 'Your browser can’t play sound.';
            }
        }

        button.addEventListener('click', function () {
            note.textContent = '';
            if (demo && demo.audioUrl) {
                var audio = new Audio(demo.audioUrl);
                audio.addEventListener('error', voice);
                var started = audio.play();
                if (started && typeof started.then === 'function') {
                    started.then(function () { note.textContent = 'Native speaker recording.'; }).catch(voice);
                }
            } else {
                voice();
            }
        });
    }

    // ---------------------------------------------------------------- flashcard

    function initFlashcard() {
        var card = $('lpFlash');
        if (!card) return;
        card.addEventListener('click', function () {
            var flipped = card.classList.toggle('is-flipped');
            card.setAttribute('aria-pressed', flipped ? 'true' : 'false');
            card.setAttribute('aria-label', flipped ? 'Flashcard, showing the answer. Press to turn it back.' : 'Flashcard. Press to turn it over.');
        });
    }

    initFades();
    initCountUp();
    initHero();
    initTry();
    initHear();
    initFlashcard();
})();

