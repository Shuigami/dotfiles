// Tiny arithmetic evaluator for the launcher: + - * / % ^ and parentheses.
// Returns a number, or null when the text is not a complete calculation.
function calculate(text) {
    var src = (text || "").replace(/\s+/g, "").replace(/,/g, ".").replace(/[x×]/g, "*").replace(/÷/g, "/");
    if (!/^[\d.+\-*\/%^()]+$/.test(src) || !/\d[+\-*\/%^)]|\(/.test(src)) return null;
    var pos = 0;

    function atom() {
        if (src[pos] === "(") {
            pos++;
            var inner = sum();
            if (src[pos++] !== ")") throw "unbalanced";
            return inner;
        }
        var number = /^(\d+\.?\d*|\.\d+)/.exec(src.slice(pos));
        if (!number) throw "number expected";
        pos += number[0].length;
        return parseFloat(number[0]);
    }
    function power() {
        var base = atom();
        if (src[pos] !== "^") return base;
        pos++;
        return Math.pow(base, unary());
    }
    function unary() {
        if (src[pos] === "-") { pos++; return -unary(); }
        return power();
    }
    function product() {
        var left = unary();
        while ("*/%".includes(src[pos] || " ")) {
            var op = src[pos++], right = unary();
            left = op === "*" ? left * right : op === "/" ? left / right : left % right;
        }
        return left;
    }
    function sum() {
        var left = product();
        while ("+-".includes(src[pos] || " ")) left = src[pos++] === "+" ? left + product() : left - product();
        return left;
    }

    try {
        var result = sum();
        if (pos !== src.length || !isFinite(result)) return null;
        return parseFloat(result.toPrecision(12)); // hides 0.1 + 0.2 noise
    } catch (e) {
        return null;
    }
}

if (typeof module !== "undefined") module.exports = { calculate };
