var NihonStroke = (function () {
    // Where the local stroke files live, worked out from where this script was loaded (so it also works
    // when the site runs in a virtual directory). The page may set window.NIHON_STROKE_BASE to override it.
    var localBase = (function () {
        if (window.NIHON_STROKE_BASE) return window.NIHON_STROKE_BASE;
        var script = document.currentScript;
        if (!script || !script.src) return '';
        return script.src.replace(/Scripts\/nihon-stroke\.js.*$/i, 'Content/strokes/');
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
