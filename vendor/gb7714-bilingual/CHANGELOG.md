# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## Unreleased

### Added

- GB/T 7714—2025 dedicated renderers for archives, maps, datasets, and preprints
- GB/T 7714—2025 language-group sorting for author-date bibliographies (Chinese, Japanese, Western, Russian, other)
- `MM` carrier support through the existing `medium` field and `database`/`website` type mappings

### Changed

- 2025 punctuation and author delimiters now follow the bibliography entry language instead of forcing Chinese punctuation on English entries
- 2025 standards now render as `standard number + standard title + [S]`, without 2015 publication fields
- 2025 reports, conference proceedings, websites/webpages, datasets, and preprints follow their dedicated date and access-path formats
- 2025 citation locators render outside numeric brackets and author-date parentheses, as required by 9.2.1.3 and 9.3.1.4
- URLs that already contain the DOI no longer repeat the DOI

### Fixed

- `mark = {A}` now resolves to archive rather than preprint; 2025 preprints use `PP`
- Numeric 2025 entries without a responsible person start from the title instead of inserting `佚名`
- Page ranges written as `--` now render as `-` even though citegeist has already turned them into an en dash (`–`) while parsing; previously the en dash fell back to the CJK font under `latin-in-cjk` coverage and rendered at full width
- Online-carrier entries (explicit `medium = {OL}`, plus 2025 preprints and datasets, which default to `/OL`) now always print the access path; `show-url: false` only hides URLs of print-carrier entries. Previously `[PP/OL]` and `[J/OL]` entries rendered without the URL that GB/T 7714 requires for online resources
- Raw display fields (`title`, `journal`, `booktitle`, …) are now read per entry by brace matching, so entries written on a single line also keep the BibTeX case; previously only fields starting a line were read, and single-line entries fell back to citegeist's lower-cased titles (e.g. `GPS`, `SVM`, `GPT-4V` rendered as `gps`, `svm`, `Gpt-4v`)
- Website/webpage entries now end with a full stop after the URL (and after the DOI when shown), matching the access-path format of the other online types

## [0.2.3] - 2026-03-27

### Added

- `cn-first` parameter for author-date style: controls whether Chinese entries appear before (`true`, default) or after (`false`) non-Chinese entries in the bibliography
- `pinyin-override` parameter: passes through to `auto-pinyin`'s `to-pinyin(..., override: ...)` for polyphone disambiguation (e.g., `(重: "chong2")`)
- Dependency on `auto-pinyin` 0.1.0
- Preprint/arXiv auto-detection: `@misc` with `archivePrefix = {arXiv}` or journal containing "arxiv" is now identified as preprint (`[PP/OL]` in 2025, `[A/OL]` in 2015). Also supports `entrysubtype`/`note` = `"preprint"` and `@unpublished` with arXiv fields.

### Changed

- Author-date bibliography sorting now groups entries by language (Chinese vs. non-Chinese) and sorts Chinese authors by pinyin (via `auto-pinyin`, style `tone-num-end`)

### Fixed

- `order` field reassignment after author-date sorting was a no-op due to Typst value-type semantics in `for` loops; fixed in both `get-cited-entries` and `get-all-entries`
- Hidden bibliography no longer affects layout positioning and page breaks (wrap `bibliography()` in `place()` before `hide()` so it occupies zero flow space)

## [0.2.2] - 2026-02-22

### Added

- `full` parameter to `gb7714-bibliography()` for displaying all entries (even uncited)
- `get-all-entries()` function for retrieving all bibliography entries
- `multicite` now accepts content body with `@key` references: `#multicite[@smith2020 @jones2021]`. Supports supplements via `@key[p. 42]` syntax. Existing string/dict API remains fully supported.

### Changed

- `title: auto` now uses `text.lang` (document body language) instead of checking bibliography sources' language field, matching Typst's native behavior
- Sort key now considers year for entries with the same author name

### Fixed

- URL and DOI now render as clickable hyperlinks in PDF (using `link()` function)
- Fixed sorting for `@collection` type: now uses editor as fallback when author is missing
- Fixed sorting for anonymous entries: now considers language ("Anonymous" vs "佚 名")

## [0.2.1] - 2026-01-24

### Added

- `usera` field support as biblatex-recommended alias for `mark`
- `entrysubtype` and `note` field detection for type disambiguation (biblatex-gb7714 compatibility)
  - `@book` + `entrysubtype/note = "standard"` → `[S]`
  - `@article` + `entrysubtype/note = "news"/"newspaper"` → `[N]`
- `medium` field support for custom carrier types (e.g., `medium = {MT}` → `[DB/MT]`)
- `bookauthor` field support for analytic entries (source document authors)
- `editor` field fallback for source authors when `bookauthor` is missing

### Fixed

- `@inbook` type identifier position: now correctly placed after analytic title
  - Before: `章节标题//主书名[M]`
  - After: `章节标题[M]//主书名`
- Name suffix formatting: removed comma before suffix (per GB/T 7714-2025 examples)
  - Before: `King M L, Jr.`
  - After: `King M L Jr.`
- Year suffix disambiguation now uses citation order instead of title alphabetical order (per GB/T 7714-2025 9.3.1.3)（[#6](https://github.com/pku-typst/gb7714-bilingual/pull/6)）
  - Before: suffixes assigned by title sort (could produce a, c, b)
  - After: suffixes assigned by citation order (always a, b, c in order of appearance)
- Invisible hidden bibliography title no longer triggers unexpected page break with `pagebreak(weak: true)` ([#4](https://github.com/pku-typst/gb7714-bilingual/pull/4) by [@Coekjan](https://github.com/Coekjan))
- Numeric style no longer incorrectly displays year suffixes (a, b, c) in bibliography （[#7](https://github.com/pku-typst/gb7714-bilingual/pull/7)）

## [0.2.0] - 2026-01-21

### Added

- `mark` field support for manual type declaration (S, N, G, etc.)
- Analytic entries (`@inbook`, `@incollection`) now include `//` separator
- `@collection` type support for compilations (`[G]`)
- `@periodical` type support for serials
- Automatic `@standard` detection via `number` field prefix (GB, ISO, IEEE, etc.)

### Changed

- **Breaking**: `init-gb7714` now accepts file content (bytes) instead of file path
  - Old: `init-gb7714.with("ref.bib", ...)`
  - New: `init-gb7714.with(read("ref.bib"), ...)`
  - Reason: Published packages cannot access user project files
- Hidden `bibliography()` is now automatically included; no manual `#hide(bibliography(...))` needed

## [0.1.0] - 2026-01-12

### Added

- Initial release
- Support for GB/T 7714—2015 and GB/T 7714—2025
- Numeric (顺序编码制) and author-date (著者-出版年制) citation styles
- Automatic Chinese/English language detection
- Author formatting with proper handling of prefixes, suffixes, and hyphenated names
- Same-author-same-year disambiguation (a, b, c suffixes)
- Multi-citation merging with `multicite` function
  - Dictionary arguments with `supplement` for page numbers
- Citation form control (`form` parameter): `prose`, `author`, `year`
- Citation supplement (`supplement` parameter) for page numbers
- Click-to-jump from citations to bibliography
- Complete entry type support (article, book, thesis, conference, report, patent, standard, webpage, etc.)
- Multiple BibTeX file support
