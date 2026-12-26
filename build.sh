#!/bin/sh
# Builds build/contact-rows.zip, an addon for the BB10 root installer (/var/rootdata/installer): addon/ as it is. Nothing to compile.
set -eu
ROOT=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$ROOT/build"
rm -f "$ROOT/build/contact-rows.zip"
(cd "$ROOT/addon" && zip -q -r "$ROOT/build/contact-rows.zip" MANIFEST init)
unzip -l "$ROOT/build/contact-rows.zip"
