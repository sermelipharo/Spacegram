#!/bin/bash
set -e
APP="$1"; ROOT="$2"
for svc in "$APP"/Contents/XPCServices/*.xpc; do
  name=$(basename "$svc" .xpc)
  ent="$ROOT/Telegram-Mac/$name/$name.entitlements"
  if [ -f "$ent" ]; then
    codesign --force --sign - --options runtime --timestamp=none --entitlements "$ent" "$svc"
    echo "signed $name"
  else
    echo "no entitlements file for $name, left as is"
  fi
done
codesign --force --sign - --options runtime --timestamp=none --entitlements "$ROOT/ci/Telegram-adhoc.entitlements" "$APP"
codesign --verify --deep --strict "$APP" && echo "verify ok"
