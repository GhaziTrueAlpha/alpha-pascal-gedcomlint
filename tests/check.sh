#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
BUILD=$(mktemp -d)
trap 'rm -rf "$BUILD"' EXIT
cd "$ROOT"
fpc -Mobjfpc -O2 -FU"$BUILD" -FE"$BUILD" -o"$BUILD/gedcomlint" src/gedcomlint.pas > "$BUILD/fpc.log"
"$BUILD/gedcomlint" samples/valid.ged --csv "$BUILD/valid.csv" --clean "$BUILD/valid-clean.ged" > "$BUILD/valid.txt"
grep -q '^summary: errors=0 warnings=0 issues=0$' "$BUILD/valid.txt"
[ "$(wc -l < "$BUILD/valid.csv")" -eq 1 ]
grep -q '^0 TRLR$' "$BUILD/valid-clean.ged"
if "$BUILD/gedcomlint" samples/valid.ged --bogus > "$BUILD/bad.txt" 2>&1; then exit 1; fi
if "$BUILD/gedcomlint" samples/family.ged --csv "$BUILD/family.csv" --clean "$BUILD/family-clean.ged" > "$BUILD/family.txt"; then exit 1; fi
grep -q '^summary: errors=7 warnings=0 issues=7$' "$BUILD/family.txt"
[ "$(wc -l < "$BUILD/family.csv")" -eq 8 ]
for code in ORPHAN_LINK ASYMMETRIC_LINK DEATH_BEFORE_BIRTH CHILD_AFTER_DEATH; do
  grep -q " $code " "$BUILD/family.txt"
done
[ "$(grep -c '^ERROR ORPHAN_LINK ' "$BUILD/family.txt")" -eq 2 ]
[ "$(grep -c '^ERROR ASYMMETRIC_LINK ' "$BUILD/family.txt")" -eq 3 ]
[ "$(grep -c '^ERROR ' "$BUILD/family.txt")" -eq 7 ]
[ "$(wc -l < samples/family.ged)" -eq "$(wc -l < "$BUILD/family-clean.ged")" ]
if grep -n '[[:blank:]]$' "$BUILD/family-clean.ged"; then exit 1; fi
printf '\357\273\277' > "$BUILD/bom.ged"
cat samples/valid.ged >> "$BUILD/bom.ged"
"$BUILD/gedcomlint" "$BUILD/bom.ged" --clean "$BUILD/bom-clean.ged" > "$BUILD/bom.txt"
grep -q '^summary: errors=0 warnings=0 issues=0$' "$BUILD/bom.txt"
if head -c 3 "$BUILD/bom-clean.ged" | od -An -tx1 | grep -qi 'ef bb bf'; then exit 1; fi
if "$BUILD/gedcomlint" samples/edge.ged > "$BUILD/edge.txt"; then exit 1; fi
grep -q '^summary: errors=5 warnings=3 issues=8$' "$BUILD/edge.txt"
for code in DUP_XREF DUP_LINK BAD_DATE ORPHAN_LINK ASYMMETRIC_LINK FAM_NO_SPOUSE LEVEL_JUMP PARENT_TOO_YOUNG; do
  grep -q " $code " "$BUILD/edge.txt"
done
[ "$(grep -c '^WARNING DUP_LINK ' "$BUILD/edge.txt")" -eq 1 ]
echo "gedcomlint 1.0 checks passed"
