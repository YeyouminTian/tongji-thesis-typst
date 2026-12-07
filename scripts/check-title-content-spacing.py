#!/usr/bin/env python3
import re
import sys
from pathlib import Path
from typing import NamedTuple

import pymupdf

from pdf_pages import ROOT, find_title_page

PDF = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "thesis.pdf"
REFERENCE = Path(sys.argv[2]) if len(sys.argv) > 2 else ROOT / "同济大学研究生学位论文写作参考示例.pdf"
TOLERANCE_PT = 1.0
# Page-top titles start in this band (text top, pt). The sample's format callouts are
# 9pt text; titles and content are 五号 (10.5pt) or larger.
TITLE_TOP_RANGE = (80.0, 130.0)
MIN_TEXT_SIZE = 10.0
CONTENT_TOP_LIMIT = 260.0

# The distance from a page-top title to the first content line is compared baseline to
# baseline (PyMuPDF span origins). Text boxes are not comparable across PDF producers:
# their height comes from the font descriptor, and Typst writes Times New Roman / Arial
# with the OS/2 typo ascender (0.693 / 0.728) while Word writes the hhea ascender
# (0.891 / 0.905), so box gaps differ by about 2.4pt on identical baselines.
#
# Pages of the generated sample are looked up from the titles (see pdf_pages.py).
# The official reference PDF never changes and its pages start with format
# callouts rather than the title, so its page numbers stay fixed. The sample's
# chapter page continues with a section heading, so the chapter title is compared
# with the abstract page (same 三号黑体 title and 小四 20pt body).
# (name, sample title, reference page, reference title, content x range)
CASES = [
    ("摘要", "摘要", 9, "摘要", 80, 340),
    ("Abstract", "ABSTRACT", 10, "ABSTRACT", 80, 340),
    ("正文第1章", "第1章", 9, "摘要", 80, 340),
    ("参考文献", "参考文献", 18, "参考文献", 80, 340),
    ("致谢", "致谢", 20, "致谢", 80, 340),
    ("个人简历", "个人简历、在读期间发表的学术成果", 21, "个人简历、在读期间发表的学术成果", 80, 340),
]


class Span(NamedTuple):
    x: float
    top: float
    bottom: float
    baseline: float
    text: str


def normalize(text: str) -> str:
    return re.sub(r"\s+", "", text)


def page_spans(pdf: Path, page: int) -> list[Span]:
    with pymupdf.open(pdf) as doc:
        blocks = doc[page - 1].get_text("dict")["blocks"]
    spans = []
    for block in blocks:
        for line in block.get("lines", []):
            for span in line["spans"]:
                text = normalize(span["text"])
                if text and span["size"] >= MIN_TEXT_SIZE:
                    x_min, top, _x_max, bottom = span["bbox"]
                    spans.append(Span(x_min, top, bottom, span["origin"][1], text))
    return spans


def title_line(spans: list[Span], target: str) -> list[Span]:
    target = normalize(target)
    zone = sorted(
        (span for span in spans if TITLE_TOP_RANGE[0] <= span.top <= TITLE_TOP_RANGE[1]),
        key=lambda span: (span.baseline, span.x),
    )
    for anchor in zone:
        # Heading number runs are lowered by 0.1em, so one title line spans a few points.
        line = sorted((span for span in zone if abs(span.baseline - anchor.baseline) < 3), key=lambda span: span.x)
        if target in "".join(span.text for span in line):
            return line
    raise AssertionError(f"could not locate title {target!r}")


def title_baseline(line: list[Span]) -> float:
    # The baseline carrying most of the title text, not the lowered number run.
    return max(line, key=lambda span: len(span.text)).baseline


def next_content(spans: list[Span], title: list[Span], x_min: float, x_max: float) -> tuple[float, str]:
    title_bottom = max(span.bottom for span in title)
    candidates = [
        span
        for span in spans
        if title_bottom + 0.5 < span.top <= CONTENT_TOP_LIMIT
        and x_min <= span.x <= x_max
        and not re.fullmatch(r"[.。…]+", span.text)
    ]
    if not candidates:
        raise AssertionError(f"could not locate content below title {''.join(span.text for span in title)!r}")
    baseline = min(span.baseline for span in candidates)
    row = sorted((span for span in candidates if abs(span.baseline - baseline) < 2), key=lambda span: span.x)
    return baseline, "".join(span.text for span in row)


def title_to_content(pdf: Path, page: int, title: str, x_min: float, x_max: float) -> tuple[float, str]:
    spans = page_spans(pdf, page)
    line = title_line(spans, title)
    content_baseline, content_text = next_content(spans, line, x_min, x_max)
    return content_baseline - title_baseline(line), content_text


def main() -> int:
    failures = []
    for name, current_title, ref_page, ref_title, x_min, x_max in CASES:
        current_page = find_title_page(PDF, current_title)
        current_gap, current_next = title_to_content(PDF, current_page, current_title, x_min, x_max)
        ref_gap, ref_next = title_to_content(REFERENCE, ref_page, ref_title, x_min, x_max)
        delta = current_gap - ref_gap
        print(
            f"{name}: current_baseline_gap={current_gap:.3f}pt ref_baseline_gap={ref_gap:.3f}pt "
            f"delta={delta:+.3f}pt current_next={current_next[:24]} ref_next={ref_next[:24]}"
        )
        if abs(delta) > TOLERANCE_PT:
            failures.append((name, delta))

    if failures:
        for name, delta in failures:
            print(f"FAIL {name}: title-to-content baseline distance differs by {delta:+.3f}pt", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
