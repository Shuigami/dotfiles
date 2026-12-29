import QtQuick

// Tells real pointer movement from items moving under a still pointer
// (hover animations, scrolling), which Qt reports as movement too.
QtObject {
    property var last: null

    // Call when the panel opens: the first position is only remembered
    function reset() { last = null; }

    function moved(area, mouse) {
        var p = area.mapToItem(null, mouse.x, mouse.y);
        var real = last !== null && Math.abs(p.x - last.x) + Math.abs(p.y - last.y) > 2;
        if (last === null || real) last = p;
        return real;
    }
}
