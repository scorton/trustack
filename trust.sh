#!/bin/sh
set -eu
cd "$(dirname "$0")"
for file in trust.md truststack.md agents.md; do
  [ -s "$file" ] || { echo "Missing or empty file: $file" >&2; exit 1; }
done
echo "All three Markdown files are present and nonempty."
