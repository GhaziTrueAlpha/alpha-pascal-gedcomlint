# GEDCOM Integrity Linter

Genealogists inherit GEDCOM 5.5.1 files from desktop apps and discover broken family links, impossible parent ages, or malformed dates only after import. This Free Pascal CLI tokenizes GEDCOM lines, validates cross-references and reciprocal family links, checks lifecycle chronology with date ranges, and writes a CSV issue register plus a BOM-free, whitespace-trimmed clean copy.

**Stack:** Pascal  
**Edition:** Public  
**Maintainer:** Alpha Insiders

## Features
- Tolerant GEDCOM tokenizer checking level continuity, tags, record ids, and duplicate xrefs
- Family link integrity including orphan xrefs, wrong record types, asymmetric back-references, and duplicate links
- Date-range chronology checks for death before birth, marriage before birth, child after parent death, and parent age
- CSV issue export and normalized GEDCOM output with UTF-8 BOM stripping and trailing whitespace cleanup

## Quick start
```bash
Compile with fpc -Mobjfpc -O2 -FU build -FE build -o build/gedcomlint src/gedcomlint.pas, then run ./gedcomlint samples/family.ged --csv issues.csv --clean clean.ged.
```

## Project layout
- `CHANGELOG.md`
- `LICENSE`
- `README.md`
- `VERSION`
- `docs/DEVLOG.md`
- `samples/edge.ged`
- `samples/family.ged`
- `samples/valid.ged`
- `src/gedcomlint.pas`
- `tests/check.sh`

## Versioning
This repository follows a versioned commit timeline: each commit in the history records a concrete milestone, starting from 0.1.0 up to v1.0.0. See `CHANGELOG.md` for the full release timeline.

## License
MIT © 2026 Alpha Insiders
