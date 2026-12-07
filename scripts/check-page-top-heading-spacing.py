#!/usr/bin/env python3
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import NamedTuple

import pymupdf

from pdf_pages import find_title_page

ROOT = Path(__file__).resolve().parents[1]
PDF = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "thesis.pdf"
REFERENCE = ROOT / "同济大学研究生学位论文写作参考示例.pdf"
TOLERANCE_PT = 1.0
# The sample's format callouts are 9pt text; titles are 五号 (10.5pt) or larger.
MIN_TEXT_SIZE = 10.0

# Page-top titles are compared with the official sample, measured the same way: from
# the centre of the header rule (read from the PDF vector graphics, so the sample's
# callout boxes cannot hide it) to the title baseline. Baselines are used because PDF
# text boxes depend on the producer's font metrics (see check-title-content-spacing.py).
# In Word the chapter-level titles keep their 24pt space-before after the manual page
# break, which puts their baseline about 45.5pt below the header rule; a section heading
# after a natural page break loses its space-before. The sample's CV title sits higher
# than every other title (a Word quirk), so the CV is held to the chapter-title position
# like the guide requires.
# (sample title, reference page, reference title)
PAGE_TOP_TITLES = (
    ("摘要", 9, "摘要"),
    ("ABSTRACT", 10, "ABSTRACT"),
    ("目录", 11, "目录"),
    ("第1章", 12, "第1章"),
    ("第2章", 12, "第1章"),
    ("参考文献", 18, "参考文献"),
    ("附录A", 19, "附录A"),
    ("致谢", 20, "致谢"),
    ("个人简历、在读期间发表的学术成果", 12, "第1章"),
)


class Span(NamedTuple):
    x: float
    top: float
    baseline: float
    text: str


def normalize(text: str) -> str:
    return re.sub(r"\s+", "", text)


def compile_fixture() -> Path:
    tmp_dir = tempfile.TemporaryDirectory()
    fixture_dir = Path(tmp_dir.name)
    entry = fixture_dir / "page-top-heading-fixture.typ"
    pdf = fixture_dir / "page-top-heading-fixture.pdf"
    entry.write_text(
        """#import \"/lib.typ\": tongji-thesis, mainmatter, chapter
#import \"/metadata.typ\": thesis-info

#show: body => tongji-thesis(info: thesis-info)[#body]

#mainmatter[
  #chapter[测试章节][
    #pagebreak()
    == 页首二级标题
    正文。
  ]
]
"""
    )
    with entry.open("rb") as source:
        subprocess.run(
            ["typst", "compile", "--root", str(ROOT), "-", str(pdf)],
            check=True,
            stdin=source,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
    compile_fixture._tmp_dir = tmp_dir
    return pdf


def header_rule_y(page: pymupdf.Page) -> float:
    rules = [
        drawing["rect"]
        for drawing in page.get_drawings()
        if drawing["rect"].width > 300 and drawing["rect"].height < 2 and 40 < drawing["rect"].y0 < 100
    ]
    if not rules:
        raise AssertionError(f"could not locate header rule on page {page.number + 1}")
    rule = min(rules, key=lambda rect: rect.y0)
    return (rule.y0 + rule.y1) / 2


def page_spans(page: pymupdf.Page) -> list[Span]:
    spans = []
    for block in page.get_text("dict")["blocks"]:
        for line in block.get("lines", []):
            for span in line["spans"]:
                text = normalize(span["text"])
                if text and span["size"] >= MIN_TEXT_SIZE:
                    spans.append(Span(span["bbox"][0], span["bbox"][1], span["origin"][1], text))
    return spans


def title_baseline(spans: list[Span], target: str, rule_y: float) -> float:
    target = normalize(target)
    below = sorted((span for span in spans if span.top > rule_y + 0.5), key=lambda span: (span.baseline, span.x))
    for anchor in below:
        # Heading number runs are lowered by 0.1em, so one title line spans a few points.
        line = sorted((span for span in below if abs(span.baseline - anchor.baseline) < 3), key=lambda span: span.x)
        if target in "".join(span.text for span in line):
            # The baseline carrying most of the title text, not the lowered number run.
            return max(line, key=lambda span: len(span.text)).baseline
    raise AssertionError(f"could not locate page-top heading {target!r}")


def measure(pdf: Path, page_number: int, target: str) -> float:
    with pymupdf.open(pdf) as doc:
        page = doc[page_number - 1]
        rule_y = header_rule_y(page)
        return title_baseline(page_spans(page), target, rule_y) - rule_y


def check(pdf: Path, page: int, target: str, expected_gap: float) -> float:
    gap = measure(pdf, page, target)
    print(f"page {page:02d} {target}: header-rule-to-title-baseline={gap:.3f}pt expected={expected_gap:.3f}pt")
    return gap


def main() -> int:
    checks = [
        (PDF, find_title_page(PDF, title), title, measure(REFERENCE, ref_page, ref_title))
        for title, ref_page, ref_title in PAGE_TOP_TITLES
    ]
    fixture = compile_fixture()
    # Reference page 14 starts with the section heading "1.2 随机结构分析现状" after a natural break.
    checks.append((fixture, 2, "页首二级标题", measure(REFERENCE, 14, "1.2")))

    failures = []
    for pdf, page, target, expected_gap in checks:
        gap = check(pdf, page, target, expected_gap)
        if abs(gap - expected_gap) > TOLERANCE_PT:
            failures.append((page, target, gap, expected_gap))

    if failures:
        for page, target, gap, expected_gap in failures:
            print(
                f"FAIL page {page} {target}: header-rule-to-title-baseline should be "
                f"{expected_gap:.1f}±{TOLERANCE_PT:.1f}pt, got {gap:.3f}pt",
                file=sys.stderr,
            )
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
