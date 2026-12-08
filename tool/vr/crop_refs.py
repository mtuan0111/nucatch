#!/usr/bin/env python3
"""Crops each 3x3 reference screen sheet in design/refs/ into its 8 numbered
panels (panel 9 is always empty — see design/nucatch-design-consistency-rules.md
rule R7's screen order).

The grid is found automatically, without assuming a fixed gap colour (several
sheets have no colour in common — e.g. Bold Swiss alternates dark/light panel
backgrounds right up to the sheet edge, and some "phone" sheets have no outer
frame at all on two sides). Instead:

  1. For each column/row, compute the pixel std-dev across the full sheet
     height/width. A true grid line is a flat strip spanning 3 entirely
     different panels end to end, so it reads as near-zero variance; no
     in-panel content (UI, text, gradients, dithering) stays that flat for
     the sheet's full height/width.
  2. Sweep the variance threshold upward from the strictest; at each step,
     drop any flat band touching the sheet's outer edge (an outer frame, if
     present, isn't a divider) and keep only the two interior bands.
  3. Accept the first threshold whose two interior bands split the sheet
     into 3 segments that are each a plausible third of the sheet (22-45%),
     which rules out coincidental flat-but-misplaced bands.

Usage:
    python3 tool/vr/crop_refs.py [--refs-dir design/refs] [--out-dir build/vr/ref]
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image

SHEET_RE = re.compile(r"^(?P<theme>[a-z]+)_screens_(?P<device>[a-z0-9]+)_(?P<lang>[a-z]+)\.png$")
EXPECTED_GRID = 3
MAX_THRESHOLD = 40
MIN_SEGMENT_FRACTION = 0.22
MAX_SEGMENT_FRACTION = 0.45


def find_bands(is_flat_line: np.ndarray) -> list[tuple[int, int]]:
    """Collapses a boolean 1-D array into contiguous (start, end) True runs."""
    bands: list[tuple[int, int]] = []
    start: int | None = None
    for i, v in enumerate(is_flat_line.tolist()):
        if v and start is None:
            start = i
        elif not v and start is not None:
            bands.append((start, i))
            start = None
    if start is not None:
        bands.append((start, len(is_flat_line)))
    return bands


def strip_edge_bands(bands: list[tuple[int, int]], length: int) -> list[tuple[int, int]]:
    """Drops bands touching index 0 or `length` — an outer frame isn't a
    divider between panels."""
    return [b for b in bands if not (b[0] == 0 or b[1] == length)]


def segments_from_dividers(
    dividers: list[tuple[int, int]], length: int
) -> list[tuple[int, int]]:
    (d1_start, d1_end), (d2_start, d2_end) = dividers
    return [(0, d1_start), (d1_end, d2_start), (d2_end, length)]


def is_plausible_grid(segments: list[tuple[int, int]], length: int) -> bool:
    if len(segments) != EXPECTED_GRID:
        return False
    return all(
        MIN_SEGMENT_FRACTION <= (e - s) / length <= MAX_SEGMENT_FRACTION
        for s, e in segments
    )


def find_grid_segments(std: np.ndarray, length: int) -> list[tuple[int, int]]:
    """Sweeps the flatness threshold upward and returns the first plausible
    3-way split, or raises ValueError if none of them work out."""
    for threshold in range(1, MAX_THRESHOLD + 1):
        dividers = strip_edge_bands(find_bands(std < threshold), length)
        if len(dividers) != 2:
            continue
        segments = segments_from_dividers(dividers, length)
        if is_plausible_grid(segments, length):
            return segments
    raise ValueError(
        f"no flatness threshold up to {MAX_THRESHOLD} found a plausible "
        f"{EXPECTED_GRID}x{EXPECTED_GRID} grid along this axis (length={length})"
    )


def crop_sheet(path: Path) -> list[Image.Image]:
    img = Image.open(path).convert("RGB")
    arr = np.array(img).astype(np.float64)
    h, w, _ = arr.shape

    col_std = arr.std(axis=0).mean(axis=-1)
    row_std = arr.std(axis=1).mean(axis=-1)

    col_segments = find_grid_segments(col_std, w)
    row_segments = find_grid_segments(row_std, h)

    panels = []
    for ry0, ry1 in row_segments:
        for cx0, cx1 in col_segments:
            panels.append(img.crop((cx0, ry0, cx1, ry1)))
    return panels


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--refs-dir", default="design/refs")
    parser.add_argument("--out-dir", default="build/vr/ref")
    args = parser.parse_args()

    refs_dir = Path(args.refs_dir)
    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    sheets = sorted(refs_dir.glob("*_screens_*_*.png"))
    if not sheets:
        sys.exit(f"No screen sheets found in {refs_dir}")

    failures: list[str] = []
    for path in sheets:
        m = SHEET_RE.match(path.name)
        if not m:
            print(f"skip (name doesn't match <theme>_screens_<device>_<lang>.png): {path.name}")
            continue
        theme, device, lang = m["theme"], m["device"], m["lang"]
        try:
            panels = crop_sheet(path)
        except ValueError as e:
            print(f"FAIL {path.name}: {e}")
            failures.append(path.name)
            continue

        for i, panel in enumerate(panels, start=1):
            if i == 9:
                continue  # always empty, per rule R7's 8-screen order
            out_path = out_dir / f"{theme}_{device}_{lang}_p{i}.png"
            panel.save(out_path)
            print(f"{out_path}  {panel.size[0]}x{panel.size[1]}")

    if failures:
        sys.exit(
            f"\n{len(failures)} sheet(s) failed automatic grid detection "
            f"(needs a manual crop or a tool/vr tweak): {failures}"
        )


if __name__ == "__main__":
    main()
