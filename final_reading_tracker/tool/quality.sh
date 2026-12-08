#!/bin/sh
# The quality checklist from the lecture. Appends the output to README.md.
cd "$(dirname "$0")/.." || exit 1
{
  echo ''
  echo '## Quality checklist'
  echo ''
  echo '```'
  echo '$ flutter analyze'
  flutter analyze 2>&1 | tail -n 2
  echo ''
  echo '$ dart format .'
  dart format . 2>&1 | tail -n 1
  echo ''
  echo '$ flutter test'
  flutter test --reporter expanded 2>&1 | tail -n 1
  echo ''
  echo '$ sh tool/check_layers.sh'
  OUT=$(sh tool/check_layers.sh)
  if [ -z "$OUT" ]; then echo '(no output)'; else echo "$OUT"; fi
  echo '```'
} >> README.md
echo 'Appended to README.md:'
tail -n 20 README.md
