// Six Monday-first weeks covering `month` (0-11): [{ day, inMonth, isToday }]
function monthGrid(year, month, today) {
    var offset = (new Date(year, month, 1).getDay() + 6) % 7;
    var cells = [];
    for (var i = 0; i < 42; i++) {
        var date = new Date(year, month, 1 - offset + i);
        cells.push({
            day: date.getDate(),
            inMonth: date.getMonth() === month,
            isToday: date.toDateString() === today.toDateString(),
        });
    }
    return cells;
}

if (typeof module !== "undefined") module.exports = { monthGrid };
