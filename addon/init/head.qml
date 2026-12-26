
// contact-rows: Contacts' own phone, address and note row (unchanged, the first Container inside), and the rows of other apps under it.
Container {
    id: rows
    property bool number: /^[+\d][\d\s().\/-]{5,}$/.test("" + item.value)
    // " +digits " when saved with + or 00, else " digits ": how an app's list of numbers has them.
    property string key: " " + (/^(\+|00)/.test("" + item.value) ? "+" : "") + ("" + item.value).replace(/\D/g, "").replace(/^00/, "") + " "
    // By the stock row's icon: mobile, home, work, other (ca_phone). A fax's or a pager's gets nothing.
    property bool call: number && /\/(ic_device|ic_home|ic_work|ic_phone|ca_phone)(_focused)?\.png/.test("" + item.icon)
    property bool message: number && /sms|textmessage/.test("" + item.icon)
    property variant next

    function readFile(path, then) {
        var file = new XMLHttpRequest();
        file.onreadystatechange = function() {
            if (file.readyState == 4)
                then("" + file.responseText);
        }
        file.open("GET", "file://" + path);
        file.send();
    }
    function addRow(spec) {
        if (!spec.target || !/^[\w.\-]+$/.test(spec.target) || typeof spec.title != "string" || typeof spec.data != "string" || !/^(call|message)$/.test(spec.under))
            throw "needs title, target, data, and under: call or message";
        rows.next = spec;
        var row = rowDefinition.createObject();
        row.spec = spec; // its own from here on, not the next one's
        others.add(row);
        if (spec.hide && /^[\w\-][\w.\-]*$/.test(spec.hide))
            readFile("/var/contact-rows/numbers/" + spec.hide, function(text) {
                row.hidden = text;
                row.known = true;
            });
        else
            row.known = true;
    }
    onCreationCompleted: {
        // Every app's object in one read (PPS): "@app" and its attributes, a line each.
        readFile("/pps/services/contactrows/.all", function(text) {
            if (!rows.number)
                return;
            var app = "", lines = text.split("\n"), made = 0;
            for (var i = 0; i < lines.length; i++) {
                if (/^(\[[^\]]*\])?@/.test(lines[i]))
                    app = lines[i];
                if (lines[i].indexOf("rows:json:") != 0)
                    continue;
                try {
                    var specs = JSON.parse(lines[i].substring(10));
                    for (var j = 0; j < specs.length && made < 12; j++, made++)
                        addRow(specs[j]);
                } catch (e) {
                    console.log("contact-rows: " + app + ": " + e);
                }
            }
            console.log("contact-rows: icon " + item.icon + " call " + rows.call + " message " + rows.message + " rows " + made);
        });
    }
    horizontalAlignment: HorizontalAlignment.Fill

