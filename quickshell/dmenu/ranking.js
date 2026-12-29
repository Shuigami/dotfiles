// Launcher ordering. Plain functions, tested by ranking.test.js.
// usage: { appId: { score, last } }, where score halves every HALF_LIFE_DAYS
// so that recent habits win over old ones.

var HALF_LIFE_DAYS = 14;
var DAY = 24 * 3600 * 1000;

function frecency(entry, now) {
    if (!entry) return 0;
    return entry.score * Math.pow(0.5, Math.max(0, now - entry.last) / DAY / HALF_LIFE_DAYS);
}

// Returns a new usage object with one more launch of `id`
function recordLaunch(usage, id, now) {
    var next = Object.assign({}, usage);
    next[id] = { score: frecency(usage[id], now) + 1, last: now };
    return next;
}

function normalize(text) {
    return (text || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").trim();
}

function isSubsequence(needle, text) {
    var i = 0;
    for (var j = 0; j < text.length && i < needle.length; j++) {
        if (text[j] === needle[i]) i++;
    }
    return i === needle.length;
}

// 0 means no match. Query and texts are already normalized.
function matchScore(query, app) {
    var name = normalize(app.name);
    if (name === query) return 120;
    if (name.startsWith(query)) return 100;

    var words = name.split(/[^a-z0-9]+/).filter(Boolean);
    if (words.some(w => w.startsWith(query))) return 80;
    if (query.length > 1 && words.map(w => w[0]).join("").startsWith(query)) return 70;
    if (name.includes(query)) return 60;

    var extra = [app.genericName].concat(app.keywords || []).map(normalize).join(" ");
    var terms = query.split(/\s+/);
    if (terms.length > 1 && terms.every(t => name.includes(t) || extra.includes(t))) return 50;
    if (extra.split(/[^a-z0-9]+/).some(w => w.startsWith(query))) return 40;
    if (query.length > 2 && isSubsequence(query, name)) return 20;
    return 0;
}

// Without a query: most used first, then alphabetical.
// With one: best match first; habits only settle matches of similar quality.
function rank(apps, usage, text, now) {
    var query = normalize(text);
    var scored = [];
    for (var app of apps) {
        var habit = frecency(usage[app.id], now);
        var match = query ? matchScore(query, app) : 0;
        if (query && !match) continue;
        scored.push({ app: app, score: query ? match + 25 * (1 - Math.pow(0.5, habit)) : habit });
    }
    scored.sort((a, b) => b.score - a.score || a.app.name.localeCompare(b.app.name));
    return scored.map(s => s.app);
}

if (typeof module !== "undefined") module.exports = { frecency, recordLaunch, rank };
