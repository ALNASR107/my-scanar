#!/bin/sh
# Restore binary files (stored as base64 because the upload channel is text-only)
set -e
cd "$(dirname "$0")/.."
for f in binaries.b64/*.b64; do
  rel=$(basename "$f" .b64 | sed 's/__/\//g')
  mkdir -p "$(dirname "$rel")"
  base64 -d "$f" > "$rel"
  echo "restored $rel"
done
