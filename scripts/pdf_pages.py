"""Shared helpers for the layout checks: locate pages of a PDF by their title.

The checks used to hard-code page numbers of the sample thesis, so they broke
whenever the sample chapters grew or were renamed. A page is now identified by
its first text row below the running header, which also keeps entries of the
table of contents from matching.
"""

from __future__ import annotations

import html
import re
import subprocess
import tempfile
from functools import lru_cache
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
HEADER_ZONE_PT = 90.0

_PAGE = re.compile(r"<page [^>]*>(.*?)</page>", re.S)
_WORD = re.compile(r'<word [^>]*xMin="([0-9.]+)" yMin="([0-9.]+)" xMax="[0-9.]+" yMax="([0-9.]+)"[^>]*>(.*?)</word>')


def normalize(text: str) -> str:
    return re.sub(r"\s+", "", text)


@lru_cache(maxsize=None)
def first_rows(pdf: Path) -> tuple[str, ...]:
    """Return, for every page, the first text row below the header zone."""
    if not pdf.exists():
        raise FileNotFoundError(
            f"{pdf} not found; compile the sample first: typst compile thesis.typ thesis.pdf"
        )
    with tempfile.TemporaryDirectory() as tmp_dir:
        out = Path(tmp_dir) / "pages.html"
        subprocess.run(
            ["pdftotext", "-bbox-layout", str(pdf), str(out)],
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        text = out.read_text(errors="ignore")

    rows = []
    for page in _PAGE.finditer(text):
        words = []
        for x_min, y_min, y_max, value in _WORD.findall(page.group(1)):
            value = html.unescape(re.sub("<.*?>", "", value)).strip()
            if value and float(y_min) > HEADER_ZONE_PT:
                words.append((float(y_min), float(x_min), value, float(y_max)))
        if not words:
            rows.append("")
            continue
        # A row is every word that overlaps the topmost word vertically; mixed fonts in
        # one title (e.g. the Arial "A" in "附录A") do not share the same yMin.
        first = min(words, key=lambda word: word[0])
        row = sorted((word for word in words if word[0] < first[3] - 2), key=lambda word: word[1])
        rows.append(normalize("".join(word[2] for word in row)))
    return tuple(rows)


def find_title_page(pdf: Path, title: str) -> int:
    """Return the 1-based number of the first page whose first row starts with `title`."""
    target = normalize(title)
    for number, row in enumerate(first_rows(Path(pdf).resolve()), start=1):
        if row.startswith(target) or (len(row) >= 4 and target.startswith(row)):
            return number
    raise AssertionError(f"could not find a page starting with {title!r} in {pdf}")
