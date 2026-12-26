# contacts-patch

Rows on a contact's page in BlackBerry 10's Contacts, on a rooted phone: "WhatsApp voice call" and "WhatsApp video call" under a number's
call row, "WhatsApp chat" under its SMS row, all through HyperBerry. A trial by hand on the Classic (2026-12-26), not an addon yet.

- `src/DetailItem.qml` replaces `native/assets/DetailItem.qml` in `/apps/sys.pim.contacts.gYABgGsAOuzqCT1fu5Zx4sqrJdY`: the stock row as it is, and the new
  ones under it. `src/*.png` go to `native/assets/images/`. All `apps:10064`, 0640. `stock/DetailItem.qml` is the original (10.5.330.690).
- The list is built in `libContactsUIExtension.so`, so the rows can't be items of their own: they are the lower part of the stock row's.
- The taps send `bb.action.SHARE` to `com.zsavajji.hyperberry.contact` with `TEL:<number>` as data, and `X-HYPERBERRY-CALL:audio` or `video` on a second line to call
  (HyperBerry 1.2.0.533 or later). An action of our own finds no target from QML.
- No QML file of our own: Contacts finds only the types in its `.assets.index`, and a missing one leaves the call and SMS rows empty (seen 2026-12-26).
- Contacts reads the file when it starts: `slay` it by its pid (`pidin ar | grep pim.contacts`; its process name is another) after a change.

- The call rows go by the stock row's icon: `ic_device`, `ic_home`, `ic_work`, and `ca_phone` for a number saved as "Other".
- `/var/rootdata/contacts-patch/not-on-whatsapp` has the numbers known not to be on WhatsApp, " number number ", and hides their rows. HyperBerry's engine writes it
  (`engine/bookcheck.go`) but never makes it, so make it once. Owner and group are HyperBerry's user and Contacts' group; the numbers below are the Classic's:

  ```sh
  F=/var/rootdata/contacts-patch/not-on-whatsapp
  touch $F; chown 101891000:10064 $F; chmod 640 $F   # HyperBerry's: ls -ln .../com.zsavajji.hyperberry*/data/book.json
  ```

Undo, as root on the phone:

```sh
cat /var/rootdata/contacts-patch/DetailItem.qml.stock > /apps/sys.pim.contacts.gYABgGsAOuzqCT1fu5Zx4sqrJdY/native/assets/DetailItem.qml
rm /apps/sys.pim.contacts.gYABgGsAOuzqCT1fu5Zx4sqrJdY/native/assets/images/hyperberry*.png
slay -f -s KILL PID   # from: pidin ar | grep pim.contacts
```
