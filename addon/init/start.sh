#!/bin/sh
# start.sh       puts the rows in stock Contacts. Run by the addon installer at install and at every boot once root is up; does nothing
#                when they are there already.
# start.sh off   puts Contacts' own file back.
DIR=$(cd "$(dirname "$0")" && pwd)
LOG=/var/log/installer.log
OWN=/var/contact-rows                # Contacts' own DetailItem.qml, and the apps' lists of numbers
APPS=/pps/services/contactrows       # an object per app, with its rows
STOCK=$OWN/DetailItem.qml.stock

say() { echo "[CONTACTROWS] $(date) $*" >> $LOG; echo "$*"; }
ours() { grep "contact-rows:" "$1" >/dev/null 2>&1; }
stock() { ! ours "$1" && grep "item.icon" "$1" >/dev/null 2>&1 && grep "item.value" "$1" >/dev/null 2>&1; }
# Contacts reads the file when it starts. Its process has another name than the app's: by pid.
# slay returns how many it ended, not 0: true.
restart() {
    pidin ar | grep "libsys.pim.contacts.so" | grep -v grep | while read pid rest; do slay -f -s KILL $pid; done
    true
}

set -- "$1" $(ls -lnd /apps/sys.pim.contacts.*)
MODE=$1 GID=$5
for APP in /apps/sys.pim.contacts.*; do :; done
QML=$APP/native/assets/DetailItem.qml
[ -f "$QML" ] || { say "no Contacts at $QML"; exit 1; }

if [ "$MODE" = off ]; then
    ours "$QML" || { say "nothing to put back"; exit 0; }
    stock "$STOCK" || { say "no copy of Contacts' own file in $STOCK"; exit 1; }
    cat "$STOCK" > "$QML" && restart && say "Contacts' own page is back"
    exit
fi

mkdir -p $OWN/numbers $APPS
chmod 777 $APPS
# An app's file here gets Contacts' group, so 0640 is enough; and only its owner can replace it.
chown 0:$GID $OWN/numbers && chmod 3777 $OWN/numbers

# The page as it should be is made from Contacts' own, so none of it ships with the addon.
if stock "$QML"; then
    cat "$QML" > $STOCK.new && mv $STOCK.new $STOCK || { say "could not keep a copy of $QML"; exit 1; }
fi
stock $STOCK || { say "$QML isn't Contacts' own and there is no copy: nothing done"; exit 1; }
{
    grep "^import " $STOCK
    echo "import bb.system 1.0"
    cat "$DIR/head.qml"
    grep -v "^import " $STOCK
    cat "$DIR/tail.qml"
} > $OWN/DetailItem.qml.new
for i in contactrows_tap contactrows_tap_pressed; do
    cp "$DIR/$i.png" $APP/native/assets/images/ && chown 89:$GID $APP/native/assets/images/$i.png && chmod 640 $APP/native/assets/images/$i.png
done
if [ "$(cksum < $OWN/DetailItem.qml.new)" = "$(cksum < $QML)" ]; then
    say "already there"
else
    cat $OWN/DetailItem.qml.new > "$QML" && restart && say "rows on in Contacts"
fi
rm $OWN/DetailItem.qml.new
