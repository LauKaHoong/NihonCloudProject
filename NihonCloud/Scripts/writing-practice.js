// @ts-nocheck
// Writing practice page (M4). Needs hanzi-writer, nihon-stroke.js, and "var writing = {...}" written by the server.
var watch, boxes = [];
var prompts = ['Trace over the outline', 'Write it without the outline', 'Write it from memory'];

function showStep(current, total) {
    document.getElementById('watchStatus').textContent = 'Stroke ' + current + ' of ' + total;
}

function setStatus(i, text) { document.getElementById('status' + (i + 1)).textContent = text; }

function markBoxes(activeIndex) {
    for (var i = 0; i < 3; i++) {
        var box = document.getElementById('box' + (i + 1));
        box.classList.toggle('active', i === activeIndex);
        box.classList.toggle('waiting', i > activeIndex);
    }
}

function startPractice() {
    document.getElementById('result').className = 'alert mt-4 d-none';
    document.getElementById('btnAgain').classList.add('d-none');
    boxes = [
        NihonStroke.create('box1', writing.symbol, { size: 200, showOutline: true, hintAfterMisses: 2 }),
        NihonStroke.create('box2', writing.symbol, { size: 200, showOutline: false, hintAfterMisses: 1 }),
        NihonStroke.create('box3', writing.symbol, { size: 200, showOutline: false, hintAfterMisses: false })
    ];
    setStatus(1, 'Unlocks after box 1');
    setStatus(2, 'Unlocks after box 2');
    begin(0);
}

// Box i becomes the one to write in; when it's finished, the next one starts
function begin(i) {
    markBoxes(i);
    setStatus(i, prompts[i]);
    boxes[i].practice(function(mistakes) {
        setStatus(i, mistakes === 0 ? 'Done, no mistakes' : 'Done, ' + mistakes + ' mistake' + (mistakes === 1 ? '' : 's'));
        if (i < 2) begin(i + 1); else finish(mistakes);
    });
}

function finish(mistakes) {
    markBoxes(3);
    var result = document.getElementById('result');
    if (mistakes <= 1) {
        result.className = 'alert alert-success mt-4';
        result.textContent = 'Written from memory! ' + (mistakes === 0 ? 'No mistakes.' : 'Only 1 mistake.');
    } else {
        result.className = 'alert alert-warning mt-4';
        result.textContent = mistakes + ' mistakes in the memory box. Try again to get it down to 0 or 1.';
    }
    document.getElementById('btnAgain').classList.remove('d-none');
    // W7c: send the memory box's mistake count to the server here
}

// Only the practice view has "writing"; the picker view skips all of this
if (window.writing) {
    watch = NihonStroke.create('watchBox', writing.symbol, { size: 260 });
    startPractice();
}