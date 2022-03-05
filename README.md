# GEDCOM Integrity Linter

> Genealogists inherit GEDCOM 5.5.1 files from desktop apps and discover broken family links, impossible parent ages, or malformed dates only after import. This Free Pascal CLI tokenizes GEDCOM lines, validates cross-references and reciprocal family links, checks lifecycle chronology with date ranges, and writes a CSV issue register plus a BOM-free, whitespace-trimmed clean copy.

**Stack:** Pascal

**Status:** v0.6.0 development checkpoint (2022-03-05)

## Recent checkpoints
- v0.1.0 (2019-12-27): bootstrap gedcomlint input and output path argument parser
- v0.2.0 (2021-07-11): tokenize GEDCOM lines and report syntax, level, tag, and id errors
- v0.3.0 (2021-07-16): review add valid and error-rich GEDCOM fixtures for genealogy checks implementation notes in DEVLOG
- v0.4.0 (2021-07-24): clarify add valid and error-rich GEDCOM fixtures for genealogy checks implementation notes in DEVLOG
- v0.5.0 (2022-02-21): add valid and error-rich GEDCOM fixtures for genealogy checks
- v0.6.0 (2022-03-05): document register top-level GEDCOM records and flag duplicate or missing ids implementation notes in DEVLOG

## Next milestone
- v0.7.0: register top-level GEDCOM records and flag duplicate or missing ids
