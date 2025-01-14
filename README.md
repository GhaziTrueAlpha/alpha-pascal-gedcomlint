# GEDCOM Integrity Linter

> Genealogists inherit GEDCOM 5.5.1 files from desktop apps and discover broken family links, impossible parent ages, or malformed dates only after import. This Free Pascal CLI tokenizes GEDCOM lines, validates cross-references and reciprocal family links, checks lifecycle chronology with date ranges, and writes a CSV issue register plus a BOM-free, whitespace-trimmed clean copy.

**Stack:** Pascal

**Status:** v0.17.0 development checkpoint (2025-01-14)

## Recent checkpoints
- v0.12.0 (2022-09-11): parse GEDCOM date ranges and extract birth, death, and marriage events
- v0.13.0 (2024-08-04): check lifecycle chronology for parent age, death, birth, and marriage order
- v0.14.0 (2024-08-16): tighten write quoted CSV issue register with record-type counts and reporter header implementation notes...
- v0.15.0 (2024-12-28): write quoted CSV issue register with record-type counts and reporter header
- v0.16.0 (2025-01-03): expand add cleaned GEDCOM output with BOM stripping and trailing whitespace trim implementation notes in...
- v0.17.0 (2025-01-14): tighten add cleaned GEDCOM output with BOM stripping and trailing whitespace trim implementation notes in...

## Next milestone
- v0.18.0: add cleaned GEDCOM output with BOM stripping and trailing whitespace trim
