// Forms: red border on a field with an error, show / hide password, live password rules, and the brand character.
// Needs WebForms validation (Site.Master). The brand character (Log in, Register) also needs hanzi-writer and nihon-stroke.js.
(function () {
    // Give a box a red border while any of its validators shows a message.
    // A validator's message is showing when it isn't hidden (that covers both the browser check and the server check).
    function markFields() {
        if (!window.Page_Validators) return;
        var bad = {};
        for (var i = 0; i < Page_Validators.length; i++) {
            var val = Page_Validators[i];
            if (!val.controltovalidate) continue;
            var showing = val.style.display !== 'none' && val.style.visibility !== 'hidden';
            if (showing) bad[val.controltovalidate] = true;
            else if (!(val.controltovalidate in bad)) bad[val.controltovalidate] = false;
        }
        Object.keys(bad).forEach(function (id) {
            var box = document.getElementById(id);
            if (!box) return;
            box.classList.toggle('is-invalid', bad[id]);
            box.setAttribute('aria-invalid', bad[id] ? 'true' : 'false');
        });
    }

    // Run after ASP.NET sets up its validators (that shows the server's messages) and after it updates any message
    function hookValidation() {
        if (typeof window.ValidatorOnLoad === 'function') {
            var onLoad = window.ValidatorOnLoad;
            window.ValidatorOnLoad = function () {
                onLoad.apply(this, arguments);
                markFields();
            };
        }
        if (typeof window.ValidatorUpdateDisplay === 'function') {
            var updateDisplay = window.ValidatorUpdateDisplay;
            window.ValidatorUpdateDisplay = function (val) {
                updateDisplay(val);
                markFields();
            };
        }
    }

    // Eye button: <div class="input-group nc-password"><input type="password"><button data-toggle-password></div>
    function hookPasswordButtons() {
        document.querySelectorAll('[data-toggle-password]').forEach(function (button) {
            var box = button.parentNode.querySelector('input');
            button.addEventListener('click', function () {
                var show = box.type === 'password';
                box.type = show ? 'text' : 'password';
                button.setAttribute('aria-pressed', show ? 'true' : 'false');
                button.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
                button.querySelector('.nc-eye-off').classList.toggle('d-none', !show);
                button.querySelector('.nc-eye-on').classList.toggle('d-none', show);
            });
        });
    }

    // Live checklist: <ul data-rules-for="passwordBoxId"><li data-rule="length">..</li></ul>
    // Rules: length (8+ characters), letter, digit, match (same as data-match-with box)
    var rules = {
        length: function (v) { return v.length >= 8; },
        letter: function (v) { return /[A-Za-z]/.test(v); },
        digit: function (v) { return /\d/.test(v); }
    };

    function hookChecklists() {
        document.querySelectorAll('[data-rules-for]').forEach(function (list) {
            var box = document.getElementById(list.getAttribute('data-rules-for'));
            var other = list.hasAttribute('data-match-with') ? document.getElementById(list.getAttribute('data-match-with')) : null;
            if (!box) return;
            function update() {
                list.querySelectorAll('[data-rule]').forEach(function (item) {
                    var name = item.getAttribute('data-rule');
                    var met = name === 'match'
                        ? box.value.length > 0 && other && box.value === other.value
                        : rules[name](box.value);
                    item.classList.toggle('is-met', met);
                });
            }
            box.addEventListener('input', update);
            if (other) other.addEventListener('input', update);
            update();
        });
    }

    // The brand character draws itself, waits, and draws again. Stays still for people who ask for less motion.
    function startBrandCharacter() {
        var box = document.getElementById('authSheet');
        if (!box || !window.NihonStroke || !window.HanziWriter) return;
        var size = box.clientWidth || 180;
        var still = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
        var writer = NihonStroke.create(box, box.getAttribute('data-char'), {
            size: size, showOutline: true, delayBetweenStrokes: 150, strokeColor: getComputedStyle(document.documentElement).getPropertyValue('--nc-primary').trim()
        });
        if (still) { writer.showFull(); return; }
        (function loop() {
            writer.play(function () { setTimeout(loop, 2500); });
        })();
    }

    // Hooked straight away: WebForms sets up its validators on its own schedule, which can be before or after the page loads
    hookValidation();

    document.addEventListener('DOMContentLoaded', function () {
        markFields();
        hookPasswordButtons();
        hookChecklists();
        startBrandCharacter();
    });
})();
