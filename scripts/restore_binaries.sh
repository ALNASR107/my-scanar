#!/bin/sh
# Restore binary files (stored as base64 because the upload channel is text-only)
# Portable decode: GNU base64 (Linux) uses -d, BSD base64 (macOS) uses -D,
# and both read from stdin — a positional input file is invalid on macOS.
set -e
cd "$(dirname "$0")/.."
for f in binaries.b64/*.b64; do
  rel=$(basename "$f" .b64 | sed 's/__/\//g')
  mkdir -p "$(dirname "$rel")"
  if ! base64 -d < "$f" > "$rel" 2>/dev/null; then
    base64 -D < "$f" > "$rel"
  fi
  echo "restored $rel"
done
