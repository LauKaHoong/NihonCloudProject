// Filter tabs (Library levels, admin Activity types): on a phone they sit in one row that scrolls sideways.
// While there are tabs hidden off to the right, the row gets .has-more, which fades that edge (nihoncloud.css).
(function () {
    function update(row) {
        var hidden = row.scrollWidth - row.clientWidth - row.scrollLeft;
        row.classList.toggle('has-more', hidden > 1);
    }

    var rows = document.querySelectorAll('.nc-filter-pills');
    Array.prototype.forEach.call(rows, function (row) {
        update(row);
        row.addEventListener('scroll', function () { update(row); }, { passive: true });
        window.addEventListener('resize', function () { update(row); });
    });
})();
