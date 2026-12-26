#!/bin/sh
# check.sh <Contacts' own DetailItem.qml>: makes the page as start.sh does on the phone, parses it with the SDK's Qt 4.8 (a page that
# doesn't parse leaves Contacts' phone rows empty), and runs its logic in node. Needs Docker and node.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=$(mktemp -d)
{ grep "^import " "$1"; echo "import bb.system 1.0"; cat "$ROOT/addon/init/head.qml"; grep -v "^import " "$1"; cat "$ROOT/addon/init/tail.qml"; } > "$OUT/DetailItem.qml"
docker run --rm -v "$OUT:/q" "${BB10_NDK_IMAGE:-yamsergey/bb10-ndk:0.6}" bash -c '
	source /root/bbndk/bbndk-env_10_3_1_995.sh >/dev/null
	! lupdate /q/DetailItem.qml -ts /tmp/x.ts 2>&1 | grep -A2 "error:"' 2>/dev/null || { echo "Qt 4.8 can't parse it"; exit 1; }
node "$ROOT/test/logic.js" "$OUT/DetailItem.qml"
echo "$OUT/DetailItem.qml"
