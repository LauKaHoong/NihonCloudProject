// @ts-nocheck
// Home page demo for guests: click a preview character to watch its strokes and hear it.
// Needs hanzi-writer and nihon-stroke.js loaded first. Only the preview characters are on the page.
(function() {
    var cards = document.querySelectorAll('.preview-card');
    var section = document.getElementById('demoSection');
    var box = document.getElementById('demoBox');

    // If the libraries didn't load (offline, blocked), leave the demo hidden: the page still works
    if (!cards.length || !section || !box || typeof HanziWriter === 'undefined' || typeof NihonStroke === 'undefined') return;
    section.hidden = false;

    var symbolEl = document.getElementById('demoSymbol');
    var hintEl = document.getElementById('demoHint');
    var statusEl = document.getElementById('demoStatus');
    var writer = null, current = null;

    function select(card) {
        for (var i = 0; i < cards.length; i++) {
            cards[i].classList.remove('border-primary');
            cards[i].setAttribute('aria-pressed', 'false');
        }
        card.classList.add('border-primary');
        card.setAttribute('aria-pressed', 'true');

        current = {
            symbol: card.getAttribute('data-symbol'),
            reading: card.getAttribute('data-reading') || card.getAttribute('data-symbol'),
            hint: card.getAttribute('data-hint') || ''
        };
        symbolEl.textContent = current.symbol;
        hintEl.textContent = current.hint;
        statusEl.textContent = '';

        writer = NihonStroke.create(box, current.symbol, { size: 260 });
        writer.play();
    }

    for (var i = 0; i < cards.length; i++) {
        cards[i].addEventListener('click', function() { select(this); });
    }

    document.getElementById('btnDemoPlay').addEventListener('click', function() {
        statusEl.textContent = '';
        if (writer) writer.play();
    });
    document.getElementById('btnDemoNext').addEventListener('click', function() {
        if (writer) writer.nextStroke(function(now, total) { statusEl.textContent = 'Stroke ' + now + ' of ' + total; });
    });
    document.getElementById('btnDemoHear').addEventListener('click', function() {
        if (current && !NihonStroke.speak(current.reading)) statusEl.textContent = "Your browser can't play sound.";
    });

    select(cards[0]);   // start with the first preview character
})();