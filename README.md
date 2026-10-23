# GEDCOM Integrity Linter

> Genealogists inherit GEDCOM 5.5.1 files from desktop apps and discover broken family links, impossible parent ages, or malformed dates only after import. This Free Pascal CLI tokenizes GEDCOM lines, validates cross-references and reciprocal family links, checks lifecycle chronology with date ranges, and writes a CSV issue register plus a BOM-free, whitespace-trimmed clean copy.

**Stack:** Pascal

**Status:** v0.20.0 development checkpoint (2026-10-23)

## Recent checkpoints
- v0.15.0 (2024-12-28): write quoted CSV issue register with record-type counts and reporter header
- v0.16.0 (2025-01-03): expand add cleaned GEDCOM output with BOM stripping and trailing whitespace trim implementation notes in...
- v0.17.0 (2025-01-14): tighten add cleaned GEDCOM output with BOM stripping and trailing whitespace trim implementation notes in...
- v0.18.0 (2026-09-15): add cleaned GEDCOM output with BOM stripping and trailing whitespace trim
- v0.19.0 (2026-10-18): sort issues by line and code, deduplicate reports, and enforce exit codes
- v0.20.0 (2026-10-23): capture add edge-case genealogy fixture and Free Pascal regression script implementation notes in DEVLOG

## Next milestone
- v0.21.0: add edge-case genealogy fixture and Free Pascal regression script
