#!/bin/sh
# Prints every build() longer than 60 lines. Prints NOTHING when all are short.
cd "$(dirname "$0")/.." || exit 1
for f in $(find lib -name '*.dart'); do
  awk -v f="$f" '
    /Widget build\(BuildContext context\)/ { start = NR; depth = 0; inb = 1 }
    inb {
      n = gsub(/\{/, "{"); m = gsub(/\}/, "}");
      depth += n - m;
      if (depth <= 0 && NR > start && (n + m) > 0) {
        if (NR - start + 1 > 60) print f ": build() at line " start " is " NR - start + 1 " lines";
        inb = 0;
      }
    }' "$f"
done
