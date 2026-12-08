#!/usr/bin/env python3
"""Scores each app render in build/vr/app/ against its reference panel in
build/vr/ref/ (produced by tool/vr/crop_refs.py), and writes
build/vr/report.md + a diff heat-map per panel in build/vr/diff/.

Pipeline per panel pair (<theme>_<device>_<lang>_p<n>.png):
  1. Resize the app render to the reference panel's pixel size.
  2. Normalise both: downscale to 360px on the long side, Gaussian blur
     sigma=1.5 (judge the look, not anti-aliasing or exact glyphs).
  3. OCR the reference (pytesseract) to find text boxes, and exclude them
     from every score — AI references often misspell text, so text is
     checked against the spec separately, never by pixel match.
  4. Score (each 0-1):
       S_struct = SSIM on luminance (masked)
       S_color  = 1 - mean deltaE2000 / 25 in Lab (masked), clamped 0-1
       S_layout = IoU of Canny edge maps dilated 5px (masked)
     composite = 0.5*S_struct + 0.3*S_color + 0.2*S_layout ; PASS >= 0.95

Usage:
    python3 tool/vr/compare.py [--ref-dir build/vr/ref] [--app-dir build/vr/app]
                                [--diff-dir build/vr/diff] [--report build/vr/report.md]
"""
from __future__ import annotations

import argparse
import re
import sys
from dataclasses import dataclass
from pathlib import Path

import cv2
import numpy as np
import pytesseract
from PIL import Image
from skimage.color import deltaE_ciede2000, rgb2lab
from skimage.metrics import structural_similarity

PANEL_RE = re.compile(r"^(?P<theme>[a-z]+)_(?P<device>[a-z0-9]+)_(?P<lang>[a-z]+)_p(?P<panel>\d)\.png$")
NORMALIZED_LONG_SIDE = 360
BLUR_SIGMA = 1.5
EDGE_DILATE_PX = 5
PASS_THRESHOLD = 0.95
WEIGHT_STRUCT = 0.5
WEIGHT_COLOR = 0.3
WEIGHT_LAYOUT = 0.2
DELTA_E_SCALE = 25.0


@dataclass
class PanelKey:
    theme: str
    device: str
    lang: str
    panel: int

    @property
    def stem(self) -> str:
        return f"{self.theme}_{self.device}_{self.lang}_p{self.panel}"


@dataclass
class PanelScore:
    key: PanelKey
    s_struct: float
    s_color: float
    s_layout: float

    @property
    def composite(self) -> float:
        return (
            WEIGHT_STRUCT * self.s_struct
            + WEIGHT_COLOR * self.s_color
            + WEIGHT_LAYOUT * self.s_layout
        )

    @property
    def passed(self) -> bool:
        return self.composite >= PASS_THRESHOLD


def parse_key(path: Path) -> PanelKey | None:
    m = PANEL_RE.match(path.name)
    if not m:
        return None
    return PanelKey(m["theme"], m["device"], m["lang"], int(m["panel"]))


def normalize(img: Image.Image) -> np.ndarray:
    """Downscale to NORMALIZED_LONG_SIDE on the long side, then Gaussian
    blur. Returns an RGB float64 array in [0, 255]."""
    w, h = img.size
    scale = NORMALIZED_LONG_SIDE / max(w, h)
    size = (max(1, round(w * scale)), max(1, round(h * scale)))
    small = img.convert("RGB").resize(size, Image.LANCZOS)
    arr = np.array(small).astype(np.float64)
    return cv2.GaussianBlur(arr, (0, 0), sigmaX=BLUR_SIGMA)


def text_mask(ref_img: Image.Image, normalized_shape: tuple[int, int]) -> np.ndarray:
    """OCRs the (full-resolution) reference panel and returns a boolean mask,
    in the normalized canvas's coordinate space, that is True over detected
    text (so scores ignore glyphs — references may misspell text; the spec
    string is the source of truth, not the image)."""
    norm_h, norm_w = normalized_shape
    scale_x = norm_w / ref_img.width
    scale_y = norm_h / ref_img.height

    mask = np.zeros((norm_h, norm_w), dtype=bool)
    try:
        data = pytesseract.image_to_data(ref_img, output_type=pytesseract.Output.DICT)
    except pytesseract.TesseractNotFoundError:
        return mask  # degrade gracefully: no masking rather than crashing the run

    pad = 2
    for i, text in enumerate(data["text"]):
        if not text.strip():
            continue
        x, y, w, h = (data[k][i] for k in ("left", "top", "width", "height"))
        x0 = max(0, int(x * scale_x) - pad)
        y0 = max(0, int(y * scale_y) - pad)
        x1 = min(norm_w, int((x + w) * scale_x) + pad)
        y1 = min(norm_h, int((y + h) * scale_y) + pad)
        mask[y0:y1, x0:x1] = True
    return mask


def score_struct(ref: np.ndarray, app: np.ndarray, mask: np.ndarray) -> float:
    ref_l = cv2.cvtColor(ref.astype(np.float32), cv2.COLOR_RGB2GRAY)
    app_l = cv2.cvtColor(app.astype(np.float32), cv2.COLOR_RGB2GRAY)
    _, ssim_map = structural_similarity(ref_l, app_l, data_range=255, full=True)
    visible = ~mask
    if not visible.any():
        return float(ssim_map.mean())
    return float(ssim_map[visible].mean())


def score_color(ref: np.ndarray, app: np.ndarray, mask: np.ndarray) -> float:
    ref_lab = rgb2lab(ref / 255.0)
    app_lab = rgb2lab(app / 255.0)
    delta = deltaE_ciede2000(ref_lab, app_lab)
    visible = ~mask
    mean_delta = delta[visible].mean() if visible.any() else delta.mean()
    return float(np.clip(1 - mean_delta / DELTA_E_SCALE, 0, 1))


def canny_edges(arr: np.ndarray) -> np.ndarray:
    gray = cv2.cvtColor(arr.astype(np.uint8), cv2.COLOR_RGB2GRAY)
    edges = cv2.Canny(gray, 50, 150)
    kernel = np.ones((2 * EDGE_DILATE_PX + 1, 2 * EDGE_DILATE_PX + 1), np.uint8)
    return cv2.dilate(edges, kernel) > 0


def score_layout(ref: np.ndarray, app: np.ndarray, mask: np.ndarray) -> float:
    ref_edges = canny_edges(ref) & ~mask
    app_edges = canny_edges(app) & ~mask
    intersection = np.logical_and(ref_edges, app_edges).sum()
    union = np.logical_or(ref_edges, app_edges).sum()
    if union == 0:
        return 1.0
    return float(intersection / union)


def save_diff_heatmap(ref: np.ndarray, app: np.ndarray, out_path: Path) -> None:
    diff = np.abs(ref - app).mean(axis=-1).astype(np.uint8)
    heat = cv2.applyColorMap(diff, cv2.COLORMAP_JET)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    cv2.imwrite(str(out_path), heat)


def score_panel(ref_path: Path, app_path: Path, diff_path: Path) -> PanelScore:
    key = parse_key(ref_path)
    assert key is not None
    ref_img = Image.open(ref_path)
    app_img = Image.open(app_path).resize(ref_img.size, Image.LANCZOS)

    ref_norm = normalize(ref_img)
    app_norm = normalize(app_img)
    mask = text_mask(ref_img, ref_norm.shape[:2])

    s_struct = score_struct(ref_norm, app_norm, mask)
    s_color = score_color(ref_norm, app_norm, mask)
    s_layout = score_layout(ref_norm, app_norm, mask)
    save_diff_heatmap(ref_norm, app_norm, diff_path)
    return PanelScore(key, s_struct, s_color, s_layout)


def write_report(
    scores: list[PanelScore], missing: list[PanelKey], report_path: Path
) -> None:
    lines = [
        "# Visual-match report",
        "",
        f"Composite = {WEIGHT_STRUCT}*S_struct + {WEIGHT_COLOR}*S_color + {WEIGHT_LAYOUT}*S_layout"
        f" ; PASS >= {PASS_THRESHOLD}",
        "",
        "| Theme | Device | Lang | Panel | S_struct | S_color | S_layout | Composite | Status |",
        "|---|---|---|---|---|---|---|---|---|",
    ]
    for s in sorted(scores, key=lambda s: s.key.stem):
        status = "PASS" if s.passed else "FAIL"
        lines.append(
            f"| {s.key.theme} | {s.key.device} | {s.key.lang} | {s.key.panel} | "
            f"{s.s_struct:.3f} | {s.s_color:.3f} | {s.s_layout:.3f} | "
            f"{s.composite:.3f} | {status} |"
        )
    for k in sorted(missing, key=lambda k: k.stem):
        lines.append(
            f"| {k.theme} | {k.device} | {k.lang} | {k.panel} | — | — | — | — | NO RENDER |"
        )

    passed = sum(1 for s in scores if s.passed)
    lines += [
        "",
        f"**{passed}/{len(scores)} scored panels passed** "
        f"({len(missing)} have no app render yet).",
    ]
    report_path.parent.mkdir(parents=True, exist_ok=True)
    report_path.write_text("\n".join(lines) + "\n")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ref-dir", default="build/vr/ref")
    parser.add_argument("--app-dir", default="build/vr/app")
    parser.add_argument("--diff-dir", default="build/vr/diff")
    parser.add_argument("--report", default="build/vr/report.md")
    args = parser.parse_args()

    ref_dir = Path(args.ref_dir)
    app_dir = Path(args.app_dir)
    diff_dir = Path(args.diff_dir)

    ref_panels = sorted(ref_dir.glob("*_p*.png"))
    if not ref_panels:
        sys.exit(f"No reference panels in {ref_dir} — run tool/vr/crop_refs.py first")

    scores: list[PanelScore] = []
    missing: list[PanelKey] = []
    for ref_path in ref_panels:
        key = parse_key(ref_path)
        if key is None:
            continue
        app_path = app_dir / ref_path.name
        if not app_path.exists():
            missing.append(key)
            continue
        diff_path = diff_dir / ref_path.name
        score = score_panel(ref_path, app_path, diff_path)
        scores.append(score)
        print(
            f"{key.stem}: S_struct={score.s_struct:.3f} S_color={score.s_color:.3f} "
            f"S_layout={score.s_layout:.3f} composite={score.composite:.3f} "
            f"{'PASS' if score.passed else 'FAIL'}"
        )

    write_report(scores, missing, Path(args.report))
    print(f"\nWrote {args.report}")
    if missing:
        print(f"{len(missing)} panel(s) have no app render yet: {[k.stem for k in missing]}")


if __name__ == "__main__":
    main()
