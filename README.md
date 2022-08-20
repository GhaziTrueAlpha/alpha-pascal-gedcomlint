# GEDCOM Integrity Linter

> Genealogists inherit GEDCOM 5.5.1 files from desktop apps and discover broken family links, impossible parent ages, or malformed dates only after import. This Free Pascal CLI tokenizes GEDCOM lines, validates cross-references and reciprocal family links, checks lifecycle chronology with date ranges, and writes a CSV issue register plus a BOM-free, whitespace-trimmed clean copy.

**Stack:** Pascal

**Status:** v0.11.0 development checkpoint (2022-08-20)

## Recent checkpoints
- v0.6.0 (2022-03-05): document register top-level GEDCOM records and flag duplicate or missing ids implementation notes in DEVLOG
- v0.7.0 (2022-03-24): register top-level GEDCOM records and flag duplicate or missing ids
- v0.8.0 (2022-03-27): clarify validate family links, reciprocal back-references, and spouse cardinality implementation notes in...
- v0.9.0 (2022-04-05): refine validate family links, reciprocal back-references, and spouse cardinality implementation notes in...
- v0.10.0 (2022-08-09): validate family links, reciprocal back-references, and spouse cardinality
- v0.11.0 (2022-08-20): record parse GEDCOM date ranges and extract birth, death, and marriage events implementation notes in DEVLOG

## Next milestone
- v0.12.0: parse GEDCOM date ranges and extract birth, death, and marriage events
