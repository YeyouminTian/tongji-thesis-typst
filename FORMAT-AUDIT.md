# Tongji Graduate Thesis Typst Format Audit

This audit compares the Typst template against:

- `../写作资料/FORMAT-SPEC.md`
- `../写作资料/同济大学研究生学位论文写作参考示例.docx`
- `https://typst.dev/guide/word.html`
- Direct OOXML inspection of the DOCX styles and paragraph properties

LibreOffice is not available locally, so DOCX visual rendering was checked via
Quick Look thumbnails and the Typst output was checked by rendered PNG pages.

## Global Page Setup

| Element | Reference Requirement | Typst Implementation | Status |
| --- | --- | --- | --- |
| Paper | A4 | `paper: "a4"` | Matched |
| Margins | top/bottom 2.54cm, left/right 3.17cm | left/right 3.17cm, bottom 2.54cm; pages with a header use a 79.68pt top margin so the first body baseline lands at Word's 88.08pt (2.54cm + 16pt); cover and declaration pages keep 2.54cm | Matched |
| Header position | header rule directly below the header text; measured rule centre 71.64pt, and 70.20pt on the all-Times English abstract page | rule kept at `header-rule-y = 71.72pt` via `header-ascent = top-margin - header-rule-y`; the English abstract page uses 70.20pt and a 0.87pt shorter header text box, so its header baseline is 66.72pt as in the sample | Matched |
| Footer position | guide: footer 1.5cm, page numbers Songti 10.5pt centered; sample page-number baseline 797.28pt | one `page-number-descent` (about 20.04pt) puts every page number on baseline 797.28pt; the sample's 9pt front-matter Roman numerals are not followed because the guide asks for 10.5pt | Matched |
| Header text | Songti 10.5pt; English abstract uses Times New Roman 10.5pt | `fonts.song` or `fonts.en`, `size.wu` | Matched |
| Page number | Songti 10.5pt centered | footer uses `fonts.song`, `size.wu` | Matched |
| Page transitions | Structure order should be continuous unless an intentional blank page is inserted | `mainmatter()` and `backmatter()` use weak page breaks to avoid accidental blank pages | Matched |

## Font Tokens

| Element | Reference Requirement | Typst Implementation | Status |
| --- | --- | --- | --- |
| Songti | 宋体 | `("STSong", "Songti SC", "FZQingKeBenYueSongS")` | Matched by local fallback |
| Heiti | 黑体 | `("Heiti SC", "STHeiti", "PingFang SC", "Microsoft YaHei")` | Matched by local fallback |
| Fangsong | 仿宋 | `("STFangsong", "Songti SC")` | Matched if `STFangsong` exists |
| English serif | Times New Roman | `("Times New Roman", "Times", "Libertinus Serif")` | Matched by fallback |
| English sans | Arial | `("Arial", "Helvetica")` | Matched by fallback |

## Cover Pages

| Element | Reference Requirement | Typst Implementation | Status |
| --- | --- | --- | --- |
| Tongji logo | 10.0cm x 2.6cm | extracted DOCX image at `assets/tongji-logo.jpeg`, rendered 10cm x 2.6cm | Matched |
| Chinese thesis type | Lishu 22pt bold centered, single spacing, 0.5-line before | `fonts.li`, `size.er`, cover faux-bold stroke, 8pt gap after logo | Matched visually |
| Chinese degree type | Lishu 16pt bold centered, single spacing | `fonts.li`, `size.san`, cover faux-bold stroke | Matched visually |
| Chinese title | Heiti 22pt bold centered, single spacing | `fonts.hei`, `size.er`, bold | Matched |
| Chinese metadata | Fangsong 16pt, single spacing, 4.5-character indent, label text distributed/aligned | `fonts.fang`, `size.san`; single-column metadata block, left pad `4.5em`; labels up to 4 chars distributed across `4em`, long labels natural width | Matched visually |
| Chinese date | Songti 16pt centered | `fonts.song`, `size.san` | Matched |
| English title | Arial 18pt bold centered | `fonts.arial`, `size.xiaoer`, bold | Matched |
| English metadata | Times New Roman 16pt | `fonts.en`, `size.san` | Matched |
| English date | Times New Roman 16pt centered | `fonts.en`, `size.san` | Matched |
| Cover paragraph behavior | no justification stretching | cover pages set `justify: false` | Matched |

## Spine

| Element | Reference Requirement | Typst Implementation | Status |
| --- | --- | --- | --- |
| Spine text | Fangsong 14pt bold, 16pt line height, before/after 0pt | `thesis-spine()` uses vertical Fangsong 14pt bold text with 2pt row gutter | Matched visually |
| Spine placement | about 5cm blank area before the first text group and after the university name | `thesis-spine()` uses a 27.5cm spine box on a full A4 page, with exact 5cm internal top/bottom spacer rows | Matched visually |
| Spine contents | title, author name, 同济大学 | metadata-driven vertical title, author, university text | Matched |

## Front Matter

| Element | Reference Requirement | Typst Implementation | Status |
| --- | --- | --- | --- |
| Chinese abstract title | Heiti 16pt bold centered, 24pt before, 18pt after | level 1 heading rule (Word line-box model): baseline 117.14pt, first body baseline 44.08pt lower (sample 44.14pt) | Matched |
| Chinese abstract body | Songti 12pt, first-line indent 2 chars, 20pt line height, before/after 0pt | `fonts.song + fonts.en`, `size.xiaosi`, `body-indent`, fixed text edges, `body-leading: 8pt`, `body-spacing: 8pt` so cross-paragraph baselines stay 20pt apart | Matched |
| Chinese keywords | Songti 12pt, label bold | label set with `weight: "bold"` and rendered with CJK fake bold; colon and keywords regular | Matched |
| English abstract title | Arial 16pt bold centered, 24pt before, 18pt after | local level 1 heading rule with Arial display and plain outline text; baseline 117.60pt as in the sample | Matched |
| English abstract body | Times New Roman 12pt, 20pt line height, before/after 0pt | `fonts.en`, `size.xiaosi`, fixed text edges, `body-leading: 8pt`, `body-spacing: 8pt` so cross-paragraph baselines stay 20pt apart | Matched |
| English keywords | Times New Roman 12pt, label bold | explicit bold label and normal keyword text | Matched |
| TOC title | Heiti 16pt bold centered, 24pt before, 18pt after | level 1 heading rule; first entry baseline 42.46pt below the title baseline | Matched |
| TOC entries | Songti 12pt, 18pt line height, page numbers right aligned, before/after 0pt | custom outline, `toc-leading: 6pt` (12pt line box + 6pt gap = 18pt pitch); each entry is an independent block, so wrapped lines use `par.leading` and adjacent entries use the block gap rather than `par.spacing`; half-width space between number and title, leader dots start right after the title | Matched |
| TOC level 2 indent | left indent 2 chars | `2em` | Matched |
| TOC level 3 indent | left indent 4 chars | `4em` | Matched |
| Symbols body | Songti/TNR 10.5pt, 16pt line height, before/after 0pt | `size.wu`, `compact-leading: 5.5pt`, `compact-spacing: 0pt` | Matched |

## Main Matter

| Element | Reference Requirement | Typst Implementation | Status |
| --- | --- | --- | --- |
| Chapter title | Heiti 16pt bold centered, 24pt before, 18pt after | level 1 heading in a 31.2pt line box (two 15.6pt grid cells, as Word lays out single spacing), bold via CJK fake-bold stroke; baseline 117.14pt on the chapter page | Matched |
| First-level heading | Heiti 15pt, single spacing, 24pt before, 6pt after | level 2 heading rule, regular weight; baselines: body to heading 49.12pt, heading to body 32.08pt, chapter title to heading 55.20pt, 93.12pt at the top of a page after a natural break | Matched |
| Second-level heading | Heiti 14pt, single spacing, 24pt before, 18pt after | level 3 heading rule, regular weight; baselines: body to heading 36.62pt, heading to body 37.44pt, level 2 to level 3 42.70pt, 92.62pt at the top of a page after a natural break | Matched |
| Third-level heading | Heiti 12pt, single spacing, 24pt before, 18pt after | level 4 heading rule | Matched |
| Heading number gap | one character between number and title; no automatic CJK/Latin spacing inside the number | dedicated Heiti number run with `cjk-latin-spacing: none`, then `heading-number-gap = h(0.5em)` (the sample uses a half-width space); the same gap is used in page headers and the TOC | Matched |
| Body paragraph | Songti/TNR 12pt, justified, first-line indent 2 chars | global `set text`, `set par`, `body-indent` | Matched |
| Body line height | Word fixed 20pt | Typst fixes text edges to `0.7em/-0.3em` and uses `body-leading: 8pt` for 12pt text, i.e. 20pt baseline rhythm | Matched |
| Paragraph boundary | Word before/after 0pt | Typst uses `body-spacing: body-leading`; this is not extra Word paragraph spacing, it keeps the paragraph boundary on the same 20pt baseline rhythm as normal line breaks | Matched |
| Figure caption | Songti 10.5pt centered, 6pt before, 12pt after, one-character gap between number and title | native `figure(...)` with `i-figured`; component-to-body spacing is additive with `body-spacing` | Matched |
| Table caption | Songti 10.5pt centered, 6pt before, 12pt after, one-character gap between number and title | `figure(table(...), caption: ...)`; body-to-caption spacing is `body-spacing + 6pt`, caption-to-table gap is 12pt | Matched |
| Equation numbering | Formula centered, number right aligned and chapter-aware, e.g. （3.2） in the Tongji sample | block math equations are handled by `i-figured.show-equation`, numbered `(chapter.item)`; appendix equations use the appendix letter | Matched |

## Back Matter

| Element | Reference Requirement | Typst Implementation | Status |
| --- | --- | --- | --- |
| References title | Heiti 16pt bold centered, single spacing, 24pt before, 18pt after | shared level 1 heading rule; first entry baseline 41.02pt below the title (sample 41.02pt) | Matched |
| Reference body | Songti/TNR 10.5pt, hanging indent 2 chars, 16pt line height; adjacent entries use the same Word-style 16pt line rhythm | `size.wu`, `hanging-indent: 2em`, `compact-leading: 5.5pt`; reference paragraph/block spacing also uses `compact-leading` so paragraph boundaries keep the same 16pt baseline rhythm; supports `.bib` through the local `gb7714-bilingual` engine, with 2025 selected by default | Matched |
| Appendix body | same as main body | inherits global body settings | Matched |
| Acknowledgements title | same as chapter title | level 1 heading rule | Matched |
| Acknowledgements body | Fangsong 12pt, first-line indent 2 chars, 20pt line height | `fonts.fang`, `size.xiaosi`, body paragraph rhythm | Matched visually |
| CV/publications title | same as chapter title | level 1 heading rule at the chapter-title position (the sample's CV title sits about 18pt higher, a Word quirk); content starts 41.02pt below the title | Matched |
| CV/publications body | Songti/TNR 10.5pt, 16pt line height | `size.wu`, exact compact rhythm | Matched |
| Originality/copyright title | DOCX uses Heiti 18pt bold centered | `declaration-title()` uses Heiti 18pt with CJK fake bold (0.48pt stroke, as Word renders it), at the sample's measured position | Matched |
| Originality/copyright body | DOCX uses Songti 14pt with automatic line spacing | `declaration-statements()` puts both statements on one page as in the sample: Songti 14pt with the measured line pitch (25.44pt originality, 27.24pt authorization), the sample's signature/date indents and spaces, a dashed separator, “√” quotes and Songti □ boxes | Matched |

## Notes

- Typst `leading` and paragraph `spacing` are not identical to Word's fixed
  line height and before/after settings. Fixed line height is implemented as
  `leading = line height - font size`; Word paragraph before/after `0pt` is
  implemented by keeping the same baseline rhythm across paragraph boundaries,
  so body `par.spacing` equals body `par.leading`.
- The reference list is generated from BibTeX/BibLaTeX through the local
  `gb7714-bilingual` engine; `metadata.typ` selects GB/T 7714—2025 by default,
  while the previous manual `items` fallback remains available for small static
  lists.
- citegeist turns BibTeX `--` into an en dash (`–`) while parsing. Because the
  Latin fonts are declared with `covers: "latin-in-cjk"`, that en dash falls back
  to the CJK font and renders at full width, so the renderers normalize both `--`
  and `–` in page ranges to `-`. Dashes inside titles are kept as written in the
  `.bib` file: use `—` for Chinese standard numbers and English em dashes, and
  `-` for English compound words.
- The thesis entry sets `show-url: false` to keep URLs off print-carrier
  entries, but GB/T 7714 requires the access path for online resources, so
  entries with an `OL` carrier (explicit `medium = {OL}`, and 2025 preprints and
  datasets) always print the URL and access date; webpage entries end with a
  full stop after the URL. Title and journal case is read from the raw `.bib`
  per entry, so single-line entries keep their case as written.
- Typst automatically inserts CJK/Latin spacing in mixed Chinese-number text.
  It is disabled for thesis headings and the TOC so `第1章` matches the DOCX
  instead of rendering as `第 1 章`.
- The declaration page follows the Word sample: both statements on one page at
  the measured positions, and the thesis title in 《》 as plain text (the earlier
  underline and bold were dropped to match the sample).
- Vertical positions are reproduced from baselines measured in the sample PDF
  (PyMuPDF span origins), not from text bounding boxes: Typst and Word write
  different ascent/descent metrics for Latin fonts, so box gaps disagree by
  about 2.4pt on identical baselines. The line-box model and the targets are in
  the "Word-to-Typst Line Spacing" section of `AGENTS.md`.
- CJK fonts have no bold face, so bold Chinese text (`strong`, `weight: "bold"`,
  chapter titles, declaration titles and labels) is stroked with Word's fake-bold
  width (size/50 + 0.12pt); Latin text uses the real bold face.
- Figure, table, and formula numbering use `i-figured`, following the structure
  of `modern-nju-thesis` while retaining Tongji caption and equation formatting.
  Numbers use the chapter.item form of the Tongji sample (图3.2, （3.2）), and
  cross-references are built the same way. Appendix headings are unnumbered, so
  items inside an appendix use the appendix letter (表A.1) instead of inheriting
  the last chapter number.
