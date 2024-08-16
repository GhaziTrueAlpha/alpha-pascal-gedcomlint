# GEDCOM Integrity Linter

> Genealogists inherit GEDCOM 5.5.1 files from desktop apps and discover broken family links, impossible parent ages, or malformed dates only after import. This Free Pascal CLI tokenizes GEDCOM lines, validates cross-references and reciprocal family links, checks lifecycle chronology with date ranges, and writes a CSV issue register plus a BOM-free, whitespace-trimmed clean copy.

**Stack:** Pascal

**Status:** v0.14.0 development checkpoint (2024-08-16)

## Recent checkpoints
- v0.9.0 (2022-04-05): refine validate family links, reciprocal back-references, and spouse cardinality implementation notes in...
- v0.10.0 (2022-08-09): validate family links, reciprocal back-references, and spouse cardinality
- v0.11.0 (2022-08-20): record parse GEDCOM date ranges and extract birth, death, and marriage events implementation notes in DEVLOG
- v0.12.0 (2022-09-11): parse GEDCOM date ranges and extract birth, death, and marriage events
- v0.13.0 (2024-08-04): check lifecycle chronology for parent age, death, birth, and marriage order
- v0.14.0 (2024-08-16): tighten write quoted CSV issue register with record-type counts and reporter header implementation notes...

## Next milestone
- v0.15.0: write quoted CSV issue register with record-type counts and reporter header
