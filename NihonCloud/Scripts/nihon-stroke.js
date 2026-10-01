// @ts-nocheck
/*
  NihonCloud stroke helper: stroke-order animation, tracing and pronunciation.
  Needs hanzi-writer.min.js loaded first. Stroke data comes from the hanzi-writer-data-jp CDN.

  Watch:     var w = NihonStroke.create('boxId', '木');          w.play();  w.nextStroke(onStatus);
  Practice:  var p = NihonStroke.create('boxId', '木', { showOutline: false, hintAfterMisses: 1 });
             p.practice(function (mistakes) { ... });
  Sound:     NihonStroke.speak('き');
*/
var NihonStroke = (function() {
    function strokeUrl(character) {
        return 'https://cdn.jsdelivr.net/npm/@k1low/hanzi-writer-data-jp@0.8.0/' + encodeURIComponent(character) + '.json';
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
        fetch(strokeUrl(character))
            .then(function(res) {
                if (!res.ok) throw new Error('No stroke data for ' + character);
                return res.json();
            })
            .then(function(data) { onLoad(joinSplitStrokes(character, data)); })
            .catch(onError);
    }

    // Colours come from Bootstrap's CSS variables so the drawing matches the site
    function css(name, fallback) {
        var value = getComputedStyle(document.documentElement).getPropertyValue(name).trim();
        return value || fallback;
    }

    function create(boxOrId, character, options) {
        options = options || {};
        var box = typeof boxOrId === 'string' ? document.getElementById(boxOrId) : boxOrId;
        var size = options.size || box.clientWidth || 260;
        box.innerHTML = '';

        var writer = HanziWriter.create(box, character, {
            width: size,
            height: size,
            padding: Math.round(size * 0.06),
            showOutline: options.showOutline !== false,
            showCharacter: false,
            strokeColor: css('--bs-body-color', '#212529'),
            outlineColor: css('--bs-border-color', '#dee2e6'),
            drawingColor: css('--bs-primary', '#0d6efd'),
            highlightColor: css('--bs-primary', '#0d6efd'),
            drawingWidth: Math.max(14, size / 22),
            delayBetweenStrokes: 250,
            showHintAfterMisses: options.hintAfterMisses === undefined ? 2 : options.hintAfterMisses,
            charDataLoader: loadStrokes,
            onLoadCharDataError: function() {
                box.innerHTML = '<p class="text-muted small p-2">Stroke order for ' + character + ' is not available.</p>';
            }
        });

        var step = 0;
        return {
            // Draw every stroke in order
            play: function(onDone) {
                writer.cancelQuiz();
                step = 0;
                writer.hideCharacter();
                writer.animateCharacter({ onComplete: onDone });
            },
            // Draw one stroke per call; onStatus(current, total)
            nextStroke: function(onStatus) {
                writer.getCharacterData().then(function(data) {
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
            // The learner traces; wrong strokes are rejected. onComplete(totalMistakes)
            practice: function(onComplete, onMistake) {
                writer.quiz({
                    onMistake: function() { if (onMistake) onMistake(); },
                    onComplete: function(summary) { if (onComplete) onComplete(summary.totalMistakes); }
                });
            },
            reset: function() {
                writer.cancelQuiz();
                writer.hideCharacter();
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