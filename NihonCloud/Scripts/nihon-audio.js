/*
  Plays a recording, or says the text with the browser's voice when there is no recording.
  Only one sound plays at a time: starting a new one stops the one before it.

  In a page:  <button type="button" data-audio="/media/audio/1_06_a.mp3" data-say="いち">Hear it</button>
              data-audio is optional. Without it (or if the file will not play) the data-say text is spoken.
  In script:  NihonAudio.play(url, sayText);   NihonAudio.stop();
  Load after nihon-stroke.js (that file provides the spoken fallback).
*/
var NihonAudio = (function () {
    var current = null;

    function stop() {
        if (current) {
            try { current.pause(); } catch (e) { }
            current = null;
        }
        if (window.speechSynthesis) window.speechSynthesis.cancel();
    }

    function say(text) {
        if (text && window.NihonStroke && NihonStroke.speak) NihonStroke.speak(text);
    }

    function play(url, text) {
        stop();
        if (!url) { say(text); return; }

        var clip = new Audio(url);
        current = clip;
        function fallBack() {
            if (current === clip) { current = null; say(text); }
        }
        clip.addEventListener('error', fallBack);
        var started = clip.play();
        if (started && started.catch) started.catch(fallBack);
    }

    document.addEventListener('click', function (e) {
        var button = e.target.closest ? e.target.closest('[data-audio],[data-say]') : null;
        if (!button) return;
        e.preventDefault();
        play(button.getAttribute('data-audio'), button.getAttribute('data-say'));
    });

    return { play: play, stop: stop };
})();