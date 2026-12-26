# contact-rows

Rows of any app on a contact's page in BlackBerry 10's own Contacts, on a rooted phone: "HyperBerry voice call" under a number's call row,
"HyperBerry chat" under its SMS row. A root addon puts them in once; each app then says which rows it wants. HyperBerry is the first to use it.

## For an app

1. **Take the invocation.** An invoke target in `bar-descriptor.xml` that accepts:

   ```xml
   <filter>
       <action>bb.action.SHARE</action>
       <mime-type>text/vcard</mime-type>
       <property var="uris" value="data://local"/>
   </filter>
   ```

   The action is always `bb.action.SHARE`: from Contacts' page an action of an app's own finds no target.

2. **Say which rows.** When the app starts, and only if `/pps/services/contactrows` exists (else the addon isn't installed), write one PPS object there named
   after the app, `/pps/services/contactrows/com.example.app`, with one attribute on one line:

   ```
   rows:json:[{"title":"Example call","under":"call","target":"com.example.app","data":"TEL:%n","icon":"/apps/<app's folder>/public/native/icon-90.png","hide":"com.example.app"}]
   ```

   | field | |
   |---|---|
   | `title` | the row's second line; the first is the number |
   | `under` | `call`: with the number's call row. `message`: with its SMS row |
   | `target` | the invoke target's id. The row shows only while the phone has it, so an app that is removed leaves none |
   | `data` | what the target gets; `%n` becomes the number as it is saved, with or without its country code |
   | `icon` | optional. A file Contacts may read: an asset with `public="true"`, or the app's icon, in `/apps/<folder>/public` |
   | `hide` | optional. The name of a list of numbers without the row, below |

   At most 12 rows in all. To take the rows away, delete the object.

3. **Optional: leave out people who aren't on the service.** Write `/var/contact-rows/numbers/<the hide name>`, mode 0640: the numbers that get no row, with a space
   before and after each. ` +393331234567 ` stands for one saved with `+` or `00`, ` 3331234567 ` for the same one saved without: put both. No list, or a number that
   isn't in it: the row is there. The folder gives the file Contacts' group, so no other app can read it.

HyperBerry's side is `engine/bookcheck.go`.

## Install

`./build.sh`, then on the phone, as root:

```sh
/var/rootdata/installer /path/to/contact-rows.zip
```

It restarts Contacts, and runs again at every boot, where it does nothing if the rows are in. Log: lines with `[CONTACTROWS]` in `/var/log/installer.log`.

**Undo:** `sh /var/addons/contact-rows/init/start.sh off`. **Remove:** that, then delete `/var/addons/contact-rows` and `/var/contact-rows`.

## How it works

- `start.sh` makes Contacts' `DetailItem.qml` from the phone's own: `head.qml`, the stock row, `tail.qml`. The stock file is kept in `/var/contact-rows`. None of
  BlackBerry's code ships with the addon.
- The list on the page is built in `libContactsUIExtension.so`, so the rows can't be items of their own: they are the lower part of the stock row's.
- A number's call row is known by its icon: `ic_device`, `ic_home`, `ic_work`, and `ca_phone` for one saved as "Other". A fax's or a pager's gets nothing.
- `/pps/services/contactrows/.all` is every app's object in one read. Any app can add one: a row does nothing until it is tapped, and then only sends the number to its target.
- No QML file of its own: Contacts finds only the types in its `.assets.index`, and a missing one leaves the call and SMS rows empty.
- Contacts reads the file when it starts. Its process isn't called Contacts: `pidin ar | grep pim.contacts`.
- What the page does: `slog2info | grep contact-rows`.

`test/check.sh <stock DetailItem.qml>` makes the page as the phone would, parses it with the SDK's Qt 4.8 and runs its logic.

## Licence

MIT, see [LICENSE](LICENSE). An app may carry `contact-rows.zip` as it is.
