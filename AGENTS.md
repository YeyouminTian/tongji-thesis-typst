# AGENTS.md

This file provides guidance to Codex (Codex.ai/code) when working with code in this repository.

## Project Overview

A Typst template for Tongji University graduate theses (同济大学研究生学位论文模板). Supports both master's and doctoral dissertations with full Chinese/English bilingual formatting.

## Build Commands

### Full Thesis Compilation
```bash
# Via script
./scripts/build.sh

# Direct compilation
typst compile thesis.typ thesis.pdf
```

### Single-Chapter Preview (for quick iteration)
```bash
# Compile a single chapter for faster preview
./scripts/compile-chapter.sh chapter1 chapter1.pdf

# The script creates a temporary entry point that includes only the specified chapter
```

## Architecture Overview

### Module Hierarchy

```
lib.typ                 # Public API - all exports centralized here
├── layouts/
│   ├── document.typ    # Root document template (tongji-thesis function)
│   ├── matter.typ      # Frontmatter/mainmatter/backmatter switches
│   └── declarations.typ # Originality statements and copyright
├── pages/
│   ├── cover.typ       # Chinese/English covers and spine
│   ├── abstract.typ    # Chinese/English abstracts
│   ├── outline.typ     # Table of contents
│   └── backmatter.typ  # References, appendix, acknowledgements
└── utils/
    ├── typography.typ  # Font stacks, sizes, baseline rhythm
    ├── heading.typ     # Heading numbering and formatting
    ├── text.typ        # Text utilities (bold with stroke, etc.)
    ├── caption.typ     # Figure/table caption formatting
    └── metadata.typ    # Date/discipline formatting utilities
```

### Entry Points

| File | Purpose |
|------|---------|
| `thesis.typ` | Full thesis compilation - assembles all chapters |
| `preview/chapter1.typ` | Single-chapter preview example |
| `tongji-thesis.typ` | Legacy compatibility facade (imports lib.typ) |

### Content Organization

- `chapters/` - Chapter content files (chapter1.typ, chapter2.typ, etc.)
- `appendices/` - Appendix content
- `metadata.typ` - Thesis metadata (title, author, supervisor, etc.)
- `references.bib` - Bibliography database

### Appendix API

Use `#appendix(label: <app:...>)[裸标题][body]` for appendices.
Do not hardcode `附录A` / `附录B` in the title text; the template now generates the appendix prefix automatically in the正文标题、页眉、目录 and `@app:` references.

## Key Configuration

### Font Configuration
Fonts are defined in `utils/typography.typ`:
- **Chinese**: Songti/SimSun (serif), Heiti/SimHei (sans), Kaiti/KaiTi (italic)
- **Heading numbers**: Forced through the strict Heiti stack (`fonts.hei-strict`) with numeric-run size and baseline compensation so Arabic digits in chapter/section prefixes do not fall back to Arial or look smaller than Chinese heading text; Chinese prefix text such as `第` and `章` remains at the heading's base size
- **Bold**: CJK fonts ship no bold face (SimSun has only weight 400) and Typst never synthesizes bold. `show strong` and `show text.where(weight: "bold")` apply `cjk-fake-bold` (`utils/text.typ`), which strokes Han characters and CJK punctuation with Word's fake-bold width `0.02em + 0.12pt` (size/50 + 0.12pt); Latin text keeps its real bold face. Typst's heading show-set makes heading text bold, so the level 2/3 heading rules set `weight: "regular"` (the guide does not bold them); chapter titles are bold through the global rule and their number run is stroked explicitly (`heading-number-run(bold: true)`)
- **Number-title gap**: a half-width space, `heading-number-gap = h(0.5em)`, in headings, page headers and the TOC, as in the sample
- **English**: Times New Roman (serif), Arial (sans)
- **Math**: New Computer Modern Math

### Citation Style
- Uses the vendored `vendor/gb7714-bilingual` engine in selectable GB/T 7714—2015/2025 numeric mode; `metadata.typ` currently selects 2025
- Entry language is read from `references.bib` `language` / `langid` fields, with Chinese-character detection as fallback
- Use `language = {zh-CN}` for Chinese references and `language = {en-US}` for English references so author truncation renders `等` / `et al.` correctly
- Local vendor rules keep English surnames in title case, preserve raw BibTeX casing for display fields such as `title`, `booktitle`, and `journal` so acronyms like `POI` are not normalized to `poi` / `Poi`, and compress numeric citation ranges only for three or more consecutive references (`[1,2]`, `[1-3]`)

### Numbering
- Uses `i-figured` package for chapter-aware figure/table/equation numbering
- Figures: "图 2.1", Tables: "表 2.1", Equations: "(2.1)" (chapter.item, as in the Tongji sample); inside appendices the appendix letter replaces the chapter number ("表 A.1")
- Inline `@fig:` / `@tbl:` references are handled by the template `show ref` rule so body references match captions and render with body font/size

## Common Tasks

### Adding a New Chapter
1. Create `chapters/chapterN.typ`
2. Import: `#import "../lib.typ": chapter`
3. Start with `#chapter[<标题>]`, then content
4. Add `#include "chapters/chapterN.typ"` to `thesis.typ`

### Modifying Page Layout
- `layouts/document.typ` - Main page setup (margins, headers, footers)
- `layouts/matter.typ` - Matter switching logic
- Margins and page size defined in `tongji-thesis` function

### Adjusting Typography
- `utils/typography.typ` - Font sizes, line spacing, baseline rhythm
- `utils/heading.typ` - Chapter/section heading styles
- `utils/caption.typ` - Figure/table caption formatting

### Word-to-Typst Line Spacing
Word fixed line spacing is a baseline-to-baseline target. The template fixes text edges with `top-edge: 0.7em` and `bottom-edge: -0.3em`, so one line box equals one font-size. Convert fixed Word line spacing with `Typst leading = Word line spacing - font size`.

For small fourth size text, body 20pt line spacing becomes `leading: 8pt`. Body paragraph `spacing` is also `8pt` only to keep cross-paragraph baselines on the same 20pt rhythm; it is not extra paragraph before/after spacing.

Vertical positions reproduce baselines measured in `同济大学研究生学位论文写作参考示例.pdf` (PyMuPDF span origins), not text bounding boxes: Typst writes Times New Roman / Arial with the OS/2 typo ascender (0.693 / 0.728) while Word writes the hhea ascender (0.891 / 0.905), so box gaps differ by about 2.4pt on identical baselines. Word's model: 72pt top margin; body exact 20pt with the baseline 16pt below the line top, so continuation pages start at baseline 88.08pt; headings are single-spaced on the 15.6pt document grid, so a title line occupies a 31.2pt cell with the baseline 21.12pt (level 1/2) or 20.62pt (level 3) below the cell top; space-before survives a manual page break and is dropped after a natural one. Template mapping (`layouts/document.typ`): every page with a header uses `page-top-margin = 79.68pt` (88.08 - 0.7 x 12) and keeps the header rule at `header-rule-y = 71.72pt` (sample 71.64pt) through `header-ascent = top-margin - header-rule-y`; only the cover and declaration pages keep `top-margin: 2.54cm`. Heading blocks use absolute `top-edge` / `bottom-edge` lengths (`title-box`), so page-top chapter-level titles (chapters, 摘要, 目录, 参考文献, 附录, 致谢, 个人简历) sit at baseline 117.14pt (Arial `ABSTRACT` 117.60pt). Baseline-to-baseline targets: chapter title to body 44.08pt, chapter title to level 2 55.20pt, body to level 2 49.12pt, level 2 to body 32.08pt, level 2 to level 3 42.70pt, level 3 to body 37.44pt, body to level 3 36.62pt; after a natural page break a page-top level 2 / level 3 heading sits at baseline 93.12pt / 92.62pt. The TOC title to first entry is 42.46pt with an 18pt entry pitch; references and CV content start 41.02pt below their title with a 16pt pitch. The English abstract page reproduces Word's shorter all-Times header: rule centre 70.20pt, header baseline 66.72pt. Page numbers (五号 per the guide) share one baseline, 797.28pt as on the sample's main-matter pages (`page-number-descent`, about 20.04pt); the sample's front-matter Roman numerals are 小五, which the guide does not ask for.

Typst spacing semantics this relies on (verified on 0.15): paragraph to block uses only `block.above`, block to paragraph only `block.below`, block to block the larger of the two; weak `v` replaces adjacent block/paragraph spacing; a block's `above` is dropped at the top of a page but its `inset` is kept. Directory entries are independent blocks, so keep `par.spacing: 0pt`; use `par.leading` for wrapped lines inside one entry and the entry block gap (`toc-leading: 6pt`) for adjacent entries. `scripts/check-*.py` compare the generated PDF with the sample (they need PyMuPDF, Pillow and poppler's `pdftotext` / `pdftocairo`).

## Bibliography Engine

The template renders BibTeX/BibLaTeX references through the project-local `vendor/gb7714-bilingual` engine instead of the legacy CSL asset. `metadata.typ` exports `bibliography-standard-version` (`"2025"` by default, switchable to `"2015"`), and every Typst entry point must pass that value to `init-gb7714.with(read(...), style: "numeric", version: bibliography-standard-version, show-url: false, show-doi: false)` before using `#references(...)`. The `references(bib: ...)` argument only switches to bibliography-list rendering; the actual BibTeX source comes from `init-gb7714`. Keep `references.bib` entries language-tagged with `language = {zh-CN}` or `language = {en-US}` to preserve per-entry punctuation and bilingual terms. Online/webpage references should use `@online` with `url`, `urldate`, and either `date` or `year`; the webpage renderer always prints the URL as the GB/T 7714 access path, while non-webpage references still obey `show-url: false`. Electronic books/articles/reports should set `medium = {OL}` explicitly. See `docs/gb-t-7714-2025.md` for the 2025 migration rules.

## Development Workflow

1. **Quick iteration**: Use `./scripts/compile-chapter.sh chapterN` for single-chapter preview
2. **Full verification**: Run `./scripts/build.sh` to compile complete thesis
3. **Before commit**: Ensure both full build and chapter preview compile successfully
