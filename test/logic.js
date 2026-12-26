// The page's own functions and bindings, cut out of the QML and run on a made-up list.
const qml = require("fs").readFileSync(process.argv[2], "utf8"), assert = require("assert");
const bind = n => qml.match(new RegExp("property \\w+ " + n + ": (.*)"))[1];
const block = (from, open) => { let i = qml.indexOf(from), s = qml.indexOf("{", i), d = 0, e = s; do { d += qml[e] == "{" ? 1 : qml[e] == "}" ? -1 : 0; e++; } while (d); return open ? qml.slice(s, e) : qml.slice(i, e); };
function page(value, icon, files) {
    const made = [], log = [];
    const item = {value, icon}, rows = {}, others = {add: r => made.push(r)};
    const rowDefinition = {createObject: () => ({known: false, hidden: ""})};
    const f = new Function("item", "rows", "others", "rowDefinition", "files", "console", `
        rows.number = ${bind("number")}; var number = rows.number; rows.key = ${bind("key")}; rows.call = ${bind("call")}; rows.message = ${bind("message")};
        function readFile(path, then) { then(files[path] || ""); }
        ${block("function addRow(")}
        ${block("onCreationCompleted:", true)}`);
    f(item, rows, others, rowDefinition, files, {log: s => log.push(s)});
    const shown = made.filter(r => r.known && (r.spec.under == "message" ? rows.message : rows.call) && r.hidden.indexOf(rows.key) < 0);
    return {shown: shown.map(r => r.spec.title), made: made.length, log};
}
const spec = (title, under, more) => Object.assign({title, under, target: "com.example.app", data: "TEL:%n"}, more);
const files = {
    "/pps/services/contactrows/.all": "@com.a\nrows:json:" + JSON.stringify([spec("A call", "call", {hide: "a"}), spec("A chat", "message", {hide: "a"})]) +
        "\n@com.broken\nrows:json:[{\n[n]@com.b\nother::1\nrows:json:" + JSON.stringify([spec("B call", "call"), {title: "no target", under: "call", data: ""}]) + "\n",
    "/var/contact-rows/numbers/a": " +393332222222 3332222222 4512345678 ",
};
const img = n => "asset:///images/" + n + ".png";
assert.deepEqual(page("+39 333 111 1111", img("ic_device"), files).shown, ["A call", "B call"]);
assert.deepEqual(page("333 1111111", img("ca_sms"), files).shown, ["A chat"]);
for (const n of ["+39 333 222 2222", "0039 333-2222222", "333 222 2222"]) assert.deepEqual(page(n, img("ca_phone"), files).shown, ["B call"], n);
assert.deepEqual(page("+45 12345678", img("ic_home"), files).shown, ["A call", "B call"]);
assert.deepEqual(page("333 1111111", img("ic_fax"), files).shown, []);
assert.equal(page("Via Roma 1", img("ic_device"), files).made, 0);
assert.equal(page("333 1111111", img("ic_device"), {}).made, 0);
assert(page("333 1111111", img("ic_device"), files).log.some(l => l.includes("com.broken")));
console.log("logic ok");
