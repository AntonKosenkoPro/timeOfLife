#!/usr/bin/env python3
"""Release-review panel renderer (review-only set; never a submission set).

Generalizes the scratch prototype composition (`render-review.py` in the
retained wide-panels scratch dir) into a CLI over the full review matrix.
The composition is the prototype's: a blue canvas, a centered top
headline, and the assembled device (official bezel art with the genuine
screenshot inserted 1:1 at its native cavity origin) scaled uniformly
onto the canvas. Screenshot pixels are never resized, rotated, cropped,
or retouched; only the assembled device scales uniformly on the canvas,
exactly as in the prototype. When a localized headline does not fit on
one line, it wraps naturally (word wrap, character wrap for spaceless
CJK) and the caption band grows (the device scales down uniformly);
the font is only reduced as a last resort and the cell blocks loudly if
the headline still cannot fit.

Matrix (app frames only, every target):

  iphone-duo-outer, iphone-duo-inner-portrait,
  iphone-duo-inner-landscape, ipad13, ipad13-landscape, iphone69, iphone63

Frames are `request_schema.APP_CLOCK_FRAMES` (track-running, insights,
history, add-entry). Live Activity panels are off by default. With
`--live-activity`, an iphone69/iphone63 cell additionally renders one
combined Live Activity panel (`builder.la_panel_v11_69` /
`la_panel_v11_63` composition) only when
the same run folder registers genuine `external-lock-screen`
la-lock/la-compact/la-expanded frames under combined pinned+realtime
receipts and the builder's own headline font verifiably covers and
fits the localized headline draft; any absent evidence or unfit font
keeps the cell's Live Activity status `pending` (app panels stand).
For Duo/iPad targets Live Activity stays omitted by owner policy.
Nothing here uploads or submits anything.

Captures layout (produced by the capture workers):

  <captures>/<target>/<locale>/run-id.txt
  <captures>/<target>/<locale>/runs/<run-id>/...

`<locale>` is the internal capture locale (`de`, `ja`, ...); the
store-locale directory form (`de-DE`) is also accepted when looking the
cell up. Store folders in the output follow the release mapping
`de -> de-DE`, `fr -> fr-FR`, `nl -> nl-NL`, identity otherwise.

Evidence gate (per cell, all-or-nothing; no inherited or fabricated
screenshots): frame records load via `executor.load_frame_record`; the
run locale must bind unanimously via `executor._require_locale_binding`
and equal the requested locale; exactly one complete pinned session
receipt must exist (`session_evidence._index_receipts`); every frame
must pass `session_evidence._check_frame_record`,
`_check_frame_png`, and `_check_session_binding`; native PNG geometry
must equal the target size; each record's `expected_totals` must equal
the pinned totals for the locale; screenshot digests must match the
records; and the pinned session's recorded MACH-O SHA256 must equal
`--app-sha` when given. Any failure blocks the whole cell with an
actionable reason in the per-cell statuses — partial cells are never
emitted.

Bezels: `--bezels` is a flat directory of official Apple art. For
`ipad13` and `iphone69` the pins (name, SHA256, native size, slot,
origin) come from `builder.py` (`apple-bezels-v2`); for the Duo targets
and `ipad13-landscape` the exact v3 pins from the prototype are used.
Cavity geometry is re-measured from the alpha channel (prototype
flood-fill method) and must equal the pin exactly; digest mismatch
blocks the cell.

Captions: every non-en caption comes from
`scripts/screenshots/decks/release-copy.json`
(`<locale>.captions.<frame>`); `en` (absent from that file) uses the
owner-fixed `captions_en.json` copy, as in the prototype. A locale
with no caption entry blocks its cells — copy is never substituted.

Fonts: system fonts only, chosen per locale, and verified to cover
every glyph of the caption actually rendered (missing-glyph probe
against the font's `.notdef`); a caption with no covering font blocks
its cell instead of rendering tofu. Korean uses Apple SD Gothic Neo,
Japanese uses Hiragino Sans (W6), Chinese (when requested) uses
Hiragino Sans GB, everything else uses Helvetica Bold, with Arial
Unicode MS as the coverage fallback.

Usage:

  render_release_review.py --captures DIR --bezels DIR --out DIR \\
      --app-sha SHA256 [--targets a,b,c] [--locales de,ja,ko]

`--targets` / `--locales` are comma-delimited subsets (default: the
full six-target matrix x the release-copy locales de, el, fr, it, ja,
ko, nl — matching the capture runner's matrix; `en` renders when
explicitly requested). Outputs under `--out`:

  panels/<store-locale>/<target>/<frame>.png   rendered panels
  contact-sheets/<target>--<store-locale>.jpg  per-cell overviews
  manifest.json        per-panel manifest (+ embedded cell summary)
  statuses.json        per-cell statuses incl. actionable blockers
  README.md            human summary of the same
  lifio-release-review.zip   all of the above for this run only

Exit codes: 0 when every requested cell rendered (and any requested
Live Activity panel rendered); 2 when any cell is blocked (the
ZIP/manifest/statuses are still written) or the CLI arguments are
invalid; 3 when all app cells rendered but a requested Live Activity
panel stayed pending. Dependencies: stdlib + Pillow. No simulator,
no network, no publication.
"""

from __future__ import annotations

import argparse
import hashlib
import io
import json
import platform
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
SCREENSHOTS = HERE.parent / "screenshots"
for _p in (str(HERE), str(SCREENSHOTS)):
    if _p not in sys.path:
        sys.path.insert(0, _p)

import builder as panels_builder
import executor as ex
import inspection as insp
import request_schema as req
import session_evidence as evidence

try:
    import PIL as _PIL
    from PIL import Image, ImageCms, ImageDraw, ImageFilter, ImageFont
except ImportError as exc:  # fail loudly, never silently degrade
    raise SystemExit(f"release-review renderer requires Pillow: {exc}")

EXIT_OK = 0
EXIT_INVALID = 2
EXIT_PENDING_LIVE = 3

FRAMES = tuple(req.APP_CLOCK_FRAMES)
ACCENT = "#0A84FF"
SRGB = ImageCms.ImageCmsProfile(ImageCms.createProfile("sRGB"))
HEX64_RE = re.compile(r"^[0-9a-f]{64}$")

# Internal capture locale -> App Store folder locale.
STORE_LOCALE_MAP = {"de": "de-DE", "fr": "fr-FR", "nl": "nl-NL"}
_INPUT_LOCALE_ALIASES = {"de-DE": "de", "fr-FR": "fr", "nl-NL": "nl",
                         "en-US": "en"}
DEFAULT_LOCALES = tuple(req.RELEASE_LOCALES)
TARGET_ORDER = ("iphone-duo-outer", "iphone-duo-inner-portrait",
                "iphone-duo-inner-landscape", "ipad13",
                "ipad13-landscape", "iphone69", "iphone63")

RELEASE_COPY_PATH = SCREENSHOTS / "decks" / "release-copy.json"
EXISTING_COPY_PATH = SCREENSHOTS / "decks" / "existing-copy.json"
EN_CAPTIONS_PATH = HERE / "captions_en.json"
ZIP_NAME = "lifio-release-review.zip"


def store_locale(locale: str) -> str:
    return STORE_LOCALE_MAP.get(locale, locale)


def internal_locale(value: str) -> str:
    return _INPUT_LOCALE_ALIASES.get(value, value)


class CellBlocked(ValueError):
    """One matrix cell cannot be rendered; reason is actionable."""


# ---------------------------------------------------------------------------
# Target / bezel pins
# ---------------------------------------------------------------------------

def _target(title, size, native, at, candidates, release):
    return {"title": title, "size": tuple(size), "native": tuple(native),
            "at": tuple(at), "bezel_candidates": candidates,
            "bezel_release": release}


def _v3(title, size, native, at, art, sha):
    return _target(title, size, native, at,
                   [(art, frozenset({sha}))], "apple-bezels-v3")


def _build_targets() -> dict:
    ipad = panels_builder.APPLE_SOURCE_IPAD
    pm18 = panels_builder.APPLE_SOURCE_18PM
    pm17 = panels_builder.APPLE_SOURCE_69
    both_69 = frozenset({pm18["sha256"], pm17["sha256"]})
    return {
        "iphone-duo-outer": _v3(
            "iPhone Duo · Outer portrait", (1398, 2034), (1574, 2194),
            (88, 80), "iphone-duo-star-white-outer-closed-portrait.png",
            "1129243087c318fdb993ee64fe1e0df6db27b33d1d8176cd9f4be59a88925145"),
        "iphone-duo-inner-portrait": _v3(
            "iPhone Duo · Inner portrait", (2007, 2853), (2247, 3093),
            (120, 120), "iphone-duo-star-white-inner-open-portrait.png",
            "fb37b8002e055fd10b397bc3b0cd96ab79ad75cf643f50e1839e3c59d8f33714"),
        "iphone-duo-inner-landscape": _v3(
            "iPhone Duo · Inner landscape", (2853, 2007), (3093, 2247),
            (120, 120), "iphone-duo-star-white-inner-open-landscape.png",
            "7a5eb3f52238b68d53d887bd77667a21374cf781b7d18baebb3f69436fca65c0"),
        "ipad13": _target(
            f"{ipad['model']} · Portrait", ipad["slot"], ipad["native"],
            ipad["at"],
            [(ipad["name"], frozenset({ipad["sha256"]})),
             (panels_builder.BEZEL_FILE_IPAD, frozenset({ipad["sha256"]}))],
            panels_builder.APPLE_RELEASE),
        "ipad13-landscape": _v3(
            "iPad Pro 13-inch · Landscape", (2752, 2064), (3000, 2300),
            (124, 118), "ipad-pro-m5-13inch-silver-landscape.png",
            "d3c4cc8f58e0a7d3f40930d688330b7311926f83d81ce9c2cd34041b3b780f0a"),
        "iphone69": _target(
            f"{pm18['model']} · Portrait", pm18["slot"], pm18["native"],
            pm18["at"],
            [(pm18["name"], both_69), (pm17["name"], both_69),
             (panels_builder.BEZEL_FILE_69, both_69)],
            panels_builder.APPLE_RELEASE),
        "iphone63": _target(
            f"{panels_builder.APPLE_SOURCE_63['model']} · Portrait",
            panels_builder.APPLE_SOURCE_63["slot"],
            panels_builder.APPLE_SOURCE_63["native"],
            panels_builder.APPLE_SOURCE_63["at"],
            [(panels_builder.APPLE_SOURCE_63["name"],
              frozenset({panels_builder.APPLE_SOURCE_63["sha256"]})),
             (panels_builder.BEZEL_FILE_63,
              frozenset({panels_builder.APPLE_SOURCE_63["sha256"]}))],
            panels_builder.APPLE_RELEASE),
    }


TARGETS = _build_targets()


LA_TARGETS = ("iphone69", "iphone63")


def live_activity_status(target: str) -> dict:
    if target in LA_TARGETS:
        return {"status": "pending",
                "detail": "Live Activity panel pending — pass "
                          "--live-activity to opt in; rendered only from "
                          "genuine combined evidence in the iphone69 run "
                          "folder, otherwise app frames only."}
    return {"status": "omitted",
            "detail": "Live Activity panels omitted by owner policy for "
                      "this target (prototype review set); app frames only."}


LA_FRAMES = ("la-lock", "la-compact", "la-expanded")
LA_PANEL_FRAME = "live-activities"
# In-file headline drafts for the opt-in combined panel (review-only;
# deliberately not in release-copy.json). English is the approved
# reference verbatim; other locales are drafts of the same phrase.
LA_HEADLINE_DRAFTS = {
    "en": "Live Activities",
    "de": "Live-Aktivitäten",
    "el": "Ζωντανές δραστηριότητες",
    "fr": "Activités en direct",
    "it": "Attività live",
    "ja": "ライブアクティビティ",
    "ko": "실시간 활동",
    "nl": "Live-activiteiten",
}


# ---------------------------------------------------------------------------
# Captions + fonts
# ---------------------------------------------------------------------------

def load_release_copy() -> tuple[dict | None, str | None]:
    try:
        obj = json.loads(RELEASE_COPY_PATH.read_text(encoding="utf-8"))
    except (OSError, ValueError, UnicodeError) as exc:
        return None, f"release-copy.json unreadable ({exc})"
    if not isinstance(obj, dict):
        return None, "release-copy.json must contain a JSON object"
    return obj, None


def captions_for(locale: str, release_copy: dict | None,
                 copy_error: str | None) -> tuple[dict, str]:
    """Frame -> caption text for one internal locale (fail-closed)."""
    if locale == "en":
        mapping = {"track-running": "track", "insights": "insights",
                   "history": "history_primary", "add-entry": "add_entry"}
        flat = {"track-running": panels_builder.EN_FLAT["track"],
                "insights": panels_builder.EN_FLAT["insights"],
                "history": panels_builder.EN_FLAT["history_primary"],
                "add-entry": panels_builder.EN_FLAT["add_entry"]}
        if EN_CAPTIONS_PATH.is_file():
            try:
                obj = json.loads(
                    EN_CAPTIONS_PATH.read_text(encoding="utf-8"))
                caps = obj["captions"]
                out = {}
                for frame, key in mapping.items():
                    text = caps[key]["text"]
                    if text != flat[frame]:
                        raise CellBlocked(
                            f"en caption {key!r} drifted from the "
                            "owner-fixed copy; refusing altered copy")
                    out[frame] = text
                return out, "scripts/panels/captions_en.json"
            except CellBlocked:
                raise
            except (OSError, ValueError, KeyError, TypeError,
                    UnicodeError) as exc:
                raise CellBlocked(
                    f"en captions unreadable ({exc}); no copy substituted")
        return dict(flat), "builder owner-fixed EN copy (captions_en.json absent)"
    entry = release_copy.get(locale) \
        if isinstance(release_copy, dict) else None
    source = "scripts/screenshots/decks/release-copy.json"
    if not isinstance(entry, dict):
        # Pre-existing locales (ru/zh-Hans/es-419/pt-BR) carry captions
        # only; their decks/totals stay on the archived pins.
        try:
            existing_obj = json.loads(
                EXISTING_COPY_PATH.read_text(encoding="utf-8"))
        except (OSError, ValueError, UnicodeError):
            existing_obj = None
        caps_existing = existing_obj.get(locale) \
            if isinstance(existing_obj, dict) else None
        if isinstance(caps_existing, dict):
            entry = {"captions": caps_existing}
            source = "scripts/screenshots/decks/existing-copy.json"
    if not isinstance(entry, dict):
        raise CellBlocked(
            f"no captions for locale {locale!r} in release-copy.json "
            f"or existing-copy.json ({copy_error}); "
            "cell blocked, never rendered with substituted copy")
    caps = entry.get("captions")
    if not isinstance(caps, dict):
        raise CellBlocked(
            f"release-copy.json locale {locale!r} carries no captions object")
    out = {}
    for frame in FRAMES:
        text = caps.get(frame)
        if not isinstance(text, str) or not text.strip():
            raise CellBlocked(
                f"release-copy.json locale {locale!r} missing caption "
                f"for frame {frame!r}")
        out[frame] = text
    return out, source


_FONT_ARIAL_UNICODE = "/System/Library/Fonts/Supplemental/Arial Unicode.ttf"


def _font_candidates(locale: str) -> list[tuple[str, int]]:
    if locale == "ko":
        return [("/System/Library/Fonts/AppleSDGothicNeo.ttc", 4),
                ("/System/Library/Fonts/AppleSDGothicNeo.ttc", 2),
                ("/System/Library/Fonts/AppleSDGothicNeo.ttc", 0),
                ("/System/Library/Fonts/Supplemental/AppleGothic.ttf", 0),
                (_FONT_ARIAL_UNICODE, 0)]
    if locale == "ja":
        return [("/System/Library/Fonts/ヒラギノ角ゴシック W6.ttc", 0),
                ("/System/Library/Fonts/Hiragino Sans GB.ttc", 2),
                ("/System/Library/Fonts/Hiragino Sans GB.ttc", 1),
                (_FONT_ARIAL_UNICODE, 0)]
    if locale in ("zh-Hans", "zh"):
        return [("/System/Library/Fonts/Hiragino Sans GB.ttc", 2),
                ("/System/Library/Fonts/Hiragino Sans GB.ttc", 3),
                ("/System/Library/Fonts/Hiragino Sans GB.ttc", 1),
                (_FONT_ARIAL_UNICODE, 0)]
    return [("/System/Library/Fonts/Helvetica.ttc", 1),
            ("/System/Library/Fonts/Supplemental/Arial Bold.ttf", 0),
            (_FONT_ARIAL_UNICODE, 0)]


def _font_covers(font: ImageFont.FreeTypeFont, text: str) -> bool:
    """True when every non-space glyph renders as itself, not `.notdef`."""
    try:
        notdef = font.getmask("\uffff")
        notdef_sig = (notdef.size, bytes(notdef))
    except Exception:
        return False
    for ch in text:
        if ch.isspace():
            continue
        try:
            mask = font.getmask(ch)
        except Exception:
            return False
        if mask.size[0] <= 0 or mask.size[1] <= 0:
            return False
        sig = (mask.size, bytes(mask))
        if sig == notdef_sig or not sig[1].strip(b"\x00"):
            return False
    return True


def load_covering_font(locale: str, size: int,
                       text: str) -> tuple[ImageFont.FreeTypeFont, str]:
    """First system font (per locale) covering `text`, else CellBlocked."""
    tried = []
    for path, index in _font_candidates(locale):
        tried.append(f"{Path(path).name}#{index}")
        if not Path(path).is_file():
            continue
        try:
            font = ImageFont.truetype(path, size, index=index)
        except OSError:
            continue
        if _font_covers(font, text):
            try:
                name = " ".join(font.getname())
            except Exception:
                name = "unknown face"
            return font, f"{Path(path).name} index {index} ({name})"
    raise CellBlocked(
        f"no system font covers locale {locale!r} caption {text!r} "
        f"(tried {', '.join(tried)}); refusing tofu rendering — install "
        "a covering system font for this locale")


# ---------------------------------------------------------------------------
# Capture evidence (all-or-nothing per cell)
# ---------------------------------------------------------------------------

def digest(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def resolve_run(captures_dir: Path, target: str,
                locale: str) -> tuple[Path, str]:
    """Locate <captures>/<target>/<locale>/runs/<run-id> (fail-closed)."""
    looked: list[str] = []
    loc_names = [locale, store_locale(locale)]
    if locale == "en":
        loc_names.append("en-US")
    for loc_name in dict.fromkeys(loc_names):
        cell_dir = captures_dir / target / loc_name
        pointer = cell_dir / "run-id.txt"
        looked.append(str(pointer))
        if pointer.is_symlink():
            raise CellBlocked(
                f"capture pointer {pointer} is a symlink; refusing escape")
        if not pointer.is_file():
            continue
        try:
            run_id = pointer.read_text(encoding="utf-8").strip()
        except (OSError, UnicodeError) as exc:
            raise CellBlocked(f"capture pointer {pointer} unreadable: {exc}")
        if not req.RUN_ID_RE.match(run_id or ""):
            raise CellBlocked(
                f"capture pointer {pointer} carries invalid run-id "
                f"{run_id!r}; refusing traversal/selection")
        run = cell_dir / "runs" / run_id
        if run.is_symlink():
            raise CellBlocked(f"capture run {run} is a symlink; refusing escape")
        if not run.is_dir():
            raise CellBlocked(
                f"capture run dir missing: {run} (pointer names "
                f"{run_id!r}); produce runs/{run_id} beside run-id.txt")
        return run, run_id
    raise CellBlocked(
        f"capture run-id.txt not found for {target}/{locale}; looked at "
        f"{', '.join(looked)}; produce captures as "
        "<captures>/<target>/<locale>/run-id.txt with that cell's "
        "runs/<run-id>/ beside it, or point --captures at the produced root")


def verify_evidence(run: Path, target: str, profile: dict, locale: str,
                    app_sha: str | None) -> tuple[dict, str]:
    """Verify one pinned capture run; returns (records, macho_sha256)."""
    records: dict[str, dict] = {}
    for frame in FRAMES:
        try:
            records[frame] = ex.load_frame_record(run, frame)
        except ex.FrameError as exc:
            raise CellBlocked(
                f"capture evidence missing for {target}/{locale}: {exc}; "
                "recapture the pinned app frames")
    # A run that also carries a realtime session (regular iPhone Live
    # Activity) archives those commands beside the pinned ones; the
    # binding must see every record present, or it would refuse the
    # LA envelopes as foreign. Unloadable LA stubs stay out here and
    # still block binding fail-closed below.
    binding_records = list(records.values())
    for frame in LA_FRAMES:
        try:
            binding_records.append(ex.load_frame_record(run, frame))
        except ex.FrameError:
            pass
    try:
        bound_locale = ex._require_locale_binding(
            run, binding_records, run.name)
    except ex.FrameError as exc:
        raise CellBlocked(
            f"locale binding failed for {target}/{locale}: {exc}")
    if bound_locale != locale:
        raise CellBlocked(
            f"run locale {bound_locale!r} != requested locale {locale!r} "
            f"for {target}; refusing cross-locale rendering")

    errs: list[str] = []
    receipts = evidence._index_receipts(run, errs)
    pinned = {n: r for n, r in receipts.items()
              if isinstance(r, dict) and r.get("session_domain") == "pinned"}
    if len(pinned) != 1:
        errs.append(f"expected exactly one pinned session receipt for the "
                    f"app frames, found {len(pinned)}")
        raise CellBlocked(
            f"capture evidence failed for {target}/{locale}: "
            + "; ".join(errs))
    nonce, receipt = next(iter(pinned.items()))
    if receipt.get("status") != "complete":
        errs.append(f"pinned receipt status {receipt.get('status')!r} != "
                    "'complete' (partial session contaminates the cell)")
    if receipt.get("run_id") != run.name:
        errs.append(f"pinned receipt run_id {receipt.get('run_id')!r} != "
                    f"run directory {run.name!r}")
    if isinstance(receipt.get("device_key"), str) \
            and receipt["device_key"] != target:
        errs.append(f"pinned receipt device_key "
                    f"{receipt['device_key']!r} != target {target!r}")

    model_path = run / "sessions" / f"{nonce}.json"
    macho: str | None = None
    if model_path.is_symlink() or not model_path.is_file():
        errs.append(f"pinned session record missing: {model_path}")
    else:
        try:
            model = json.loads(model_path.read_text(encoding="utf-8"))
        except (OSError, ValueError, UnicodeError) as exc:
            errs.append(f"pinned session record unreadable: {exc}")
            model = None
        if isinstance(model, dict):
            if isinstance(model.get("device_key"), str) \
                    and model["device_key"] != target:
                errs.append(f"session device_key "
                            f"{model['device_key']!r} != target {target!r}")
            prov = model.get("app_provenance")
            if isinstance(prov, dict):
                macho = prov.get("macho_sha256")
    if not isinstance(macho, str) or not HEX64_RE.match(macho):
        errs.append("pinned session carries no valid MACH-O sha256 "
                    "(app_provenance.macho_sha256); refusing unattested build")
    elif app_sha is not None and macho != app_sha:
        errs.append(
            f"app MACH-O mismatch: session {macho[:16]}… != --app-sha "
            f"{app_sha[:16]}…; recapture with the requested build or "
            "rerun with the session SHA")

    try:
        expected_totals = req.load_pinned_totals_for_locale(locale)
    except Exception as exc:
        errs.append(f"pinned totals unavailable for locale {locale!r}: {exc}")
        expected_totals = None

    size = tuple(profile["size"])
    for frame in FRAMES:
        rec = records[frame]
        evidence._check_frame_record(run, frame, rec, errs)
        evidence._check_frame_png(run, frame, rec, errs)
        evidence._check_session_binding(run, frame, rec, receipts, errs)
        if rec.get("session_nonce") != nonce:
            errs.append(f"{frame}: session_nonce "
                        f"{str(rec.get('session_nonce'))[:8]}… != the single "
                        "pinned session nonce")
        if isinstance(rec.get("device_key"), str) \
                and rec["device_key"] != target:
            errs.append(f"{frame}: device_key {rec['device_key']!r} != "
                        f"target {target!r}")
        if rec.get("run_id") != run.name:
            errs.append(f"{frame}: run_id {rec.get('run_id')!r} != run "
                        f"directory {run.name!r}")
        geo = rec.get("geometry") or {}
        if (geo.get("width"), geo.get("height")) != size:
            errs.append(f"{frame}: record geometry "
                        f"{(geo.get('width'), geo.get('height'))} != native "
                        f"{size} (no resize/rotate)")
        png = ex.frame_png_path(run, frame)
        if png.is_file() and not png.is_symlink():
            try:
                dims = tuple(insp.png_dimensions(str(png)))
            except insp.InspectionError as exc:
                errs.append(f"{frame}: screenshot unreadable: {exc}")
            else:
                if dims != size:
                    errs.append(f"{frame}: native geometry {dims} != {size}")
            if rec.get("screenshot_sha256") != digest(png):
                errs.append(f"{frame}: screenshot digest drift vs record")
        prov = rec.get("app_provenance")
        if isinstance(prov, dict) and isinstance(macho, str) \
                and prov.get("macho_sha256") not in (None, macho):
            errs.append(f"{frame}: record MACH-O drift vs pinned session")
        if expected_totals is not None \
                and rec.get("expected_totals") != expected_totals:
            errs.append(f"{frame}: expected_totals drift vs pinned totals "
                        f"for locale {locale!r}")
    if errs:
        raise CellBlocked(
            f"capture evidence failed for {target}/{locale}: "
            + "; ".join(errs))
    assert isinstance(macho, str)
    return records, macho


# ---------------------------------------------------------------------------
# Bezels (prototype load_art, generalized pins)
# ---------------------------------------------------------------------------

def as_srgb(image: Image.Image) -> Image.Image:
    rgb = image.convert("RGB")
    if "icc_profile" in image.info:
        src = ImageCms.getOpenProfile(io.BytesIO(image.info["icc_profile"]))
        rgb = ImageCms.profileToProfile(rgb, src, SRGB, outputMode="RGB")
    rgb.putalpha(image.getchannel("A"))
    return rgb


def resolve_bezel(bezels_dir: Path, target: str,
                  profile: dict) -> tuple[Path, frozenset]:
    for name, allowed in profile["bezel_candidates"]:
        path = bezels_dir / name
        if path.is_file() and not path.is_symlink():
            return path, allowed
        if path.is_symlink():
            raise CellBlocked(
                f"bezel {path} is a symlink; refusing escape")
        if bezels_dir.is_dir():
            hits = sorted(p for p in bezels_dir.rglob(name)
                          if p.is_file() and not p.is_symlink())
            if hits:
                return hits[0], allowed
    names = ", ".join(n for n, _ in profile["bezel_candidates"])
    shas = sorted({s for _, allowed in profile["bezel_candidates"]
                   for s in allowed})
    raise CellBlocked(
        f"bezel for {target} not found under {bezels_dir}; expected one "
        f"of [{names}] with sha256 {', '.join(shas)} "
        f"({profile['bezel_release']}); stage the official art there")


def load_art(path: Path, profile: dict, allowed_shas: frozenset,
             target: str) -> tuple[Image.Image, Image.Image, str]:
    actual_sha = digest(path)
    if actual_sha not in allowed_shas:
        raise CellBlocked(
            f"bezel digest mismatch for {target}: {path.name} sha256 "
            f"{actual_sha[:16]}… not in pinned "
            f"{', '.join(sorted(allowed_shas))}; refusing tampered art")
    with Image.open(path) as file:
        if file.mode != "RGBA" or tuple(file.size) != tuple(profile["native"]):
            raise CellBlocked(
                f"unexpected native bezel geometry/mode for {target}: "
                f"{file.size} {file.mode} != {tuple(profile['native'])} RGBA")
        a = file.getchannel("A")
        # Alpha <=1 is the antialiased cavity edge; keeping it includes
        # the full native screen rows (prototype method, verbatim).
        islands = a.point([255 if x <= 1 else 0 for x in range(256)])
        ImageDraw.floodfill(islands,
                            (file.width // 2, file.height // 2), 128)
        mask = islands.point([255 if x == 128 else 0 for x in range(256)])
        x, y = profile["at"]
        w, h = profile["size"]
        expected = (x, y, x + w, y + h)
        if mask.getbbox() != expected or mask.getpixel(
                (x + w // 2, y + h // 2)) != 255:
            raise CellBlocked(
                f"bezel alpha cavity for {target} differs: "
                f"{mask.getbbox()} != {expected}")
        return as_srgb(file), mask.crop(expected).filter(
            ImageFilter.MaxFilter(5)), actual_sha


# ---------------------------------------------------------------------------
# Opt-in regular-iPhone Live Activity panel (iphone69 / iphone63)
# ---------------------------------------------------------------------------

def _la_headline_lines(locale: str, headline: str,
                       target: str = "iphone69") -> list[str]:
    """Builder-font fit gate: coverage + builder metrics, never widened."""
    pt = (panels_builder.TYPE_63 if target == "iphone63"
          else panels_builder.TYPE_69)["la"][0][0]
    try:
        font = panels_builder.font_for(locale, pt, True)
    except panels_builder.BuilderError as exc:
        raise CellBlocked(f"builder headline font unavailable: {exc}")
    if not _font_covers(font, headline):
        raise CellBlocked(
            f"builder headline font ({panels_builder.font_label(locale, True)}) "
            f"does not cover locale {locale!r} headline {headline!r}; "
            "verified fonts do not fit the v11 composition — pending")
    probe = ImageDraw.Draw(Image.new("RGB", (8, 8)))
    max_w = (panels_builder.HEADLINE_MAX_W_63 if target == "iphone63"
             else panels_builder.HEADLINE_MAX_W_69)
    lines = panels_builder.wrap(probe, headline, font, max_w)
    if any(probe.textlength(line, font=font) > max_w for line in lines):
        raise CellBlocked(
            f"headline {headline!r} wider than builder max {max_w}px — pending")
    asc, desc = font.getmetrics()
    band = (panels_builder.HEADLINE_BOX_63 if target == "iphone63"
            else panels_builder.HEADLINE_BOX_FIGMA)
    if (asc + desc + 6) * len(lines) > band[1] - band[0]:
        raise CellBlocked(
            f"headline {headline!r} taller than builder band "
            f"{band[1] - band[0]}px — pending")
    return lines


def verify_la_evidence(run: Path, locale: str, app_sha: str | None,
                       pinned_macho: str,
                       target: str = "iphone69") -> dict:
    """Strict combined-evidence gate for the three genuine LA frames.

    Raises CellBlocked (caller keeps the panel pending) on any absent
    or invalid evidence: genuine capture_window records, one complete
    realtime receipt joining all three frames, one shared start
    anchor, native geometry, pinned totals, and a realtime-session
    MACH-O matching the pinned session / `--app-sha`.
    """
    errs: list[str] = []
    records: dict[str, dict] = {}
    for frame in LA_FRAMES:
        try:
            records[frame] = ex.load_frame_record(run, frame)
        except ex.FrameError as exc:
            raise CellBlocked(
                f"Live Activity evidence absent in the pinned run folder: "
                f"{exc}; panel stays pending")
    receipts = evidence._index_receipts(run, errs)
    realtime = {n: r for n, r in receipts.items()
                if isinstance(r, dict)
                and r.get("session_domain") == "realtime"}
    nonce = next(iter(realtime)) if len(realtime) == 1 else None
    if nonce is None:
        errs.append(f"expected exactly one realtime session receipt for "
                    f"the Live Activity frames, found {len(realtime)}")
    try:
        expected_totals = req.load_pinned_totals_for_locale(locale)
    except Exception as exc:
        errs.append(f"pinned totals unavailable for locale {locale!r}: {exc}")
        expected_totals = None
    anchors: set = set()
    size = tuple(panels_builder.CANVAS_63 if target == "iphone63"
                 else panels_builder.CANVAS_69)
    for frame in LA_FRAMES:
        rec = records[frame]
        if rec.get("capture") != "external-lock-screen":
            errs.append(f"{frame}: capture {rec.get('capture')!r} is not "
                        "genuine external-lock-screen (pending stubs never render)")
        evidence._check_genuine_binding(frame, rec, errs)
        evidence._check_frame_record(run, frame, rec, errs)
        evidence._check_frame_png(run, frame, rec, errs)
        evidence._check_session_binding(run, frame, rec, receipts, errs)
        if nonce is not None and rec.get("session_nonce") != nonce:
            errs.append(f"{frame}: session_nonce is not the realtime session")
        if rec.get("session_domain") != "realtime":
            errs.append(f"{frame}: session_domain "
                        f"{rec.get('session_domain')!r} != 'realtime'")
        if rec.get("run_id") != run.name:
            errs.append(f"{frame}: run_id != run directory {run.name!r}")
        if isinstance(rec.get("device_key"), str) \
                and rec["device_key"] != target:
            errs.append(f"{frame}: device_key {rec['device_key']!r} != {target!r}")
        geo = rec.get("geometry") or {}
        if (geo.get("width"), geo.get("height")) != size:
            errs.append(f"{frame}: record geometry != native {size}")
        png = ex.frame_png_path(run, frame)
        if png.is_file() and not png.is_symlink():
            try:
                if tuple(insp.png_dimensions(str(png))) != size:
                    errs.append(f"{frame}: native geometry != {size}")
            except insp.InspectionError as exc:
                errs.append(f"{frame}: screenshot unreadable: {exc}")
        cw = rec.get("capture_window")
        anchors.add(cw.get("started_at") if isinstance(cw, dict) else None)
        if expected_totals is not None \
                and rec.get("expected_totals") != expected_totals:
            errs.append(f"{frame}: expected_totals drift vs pinned totals")
    if len(anchors) != 1 or None in anchors:
        errs.append("genuine Live Activity states do not share one start anchor")
    if nonce is not None:
        model_path = run / "sessions" / f"{nonce}.json"
        macho = None
        if model_path.is_symlink() or not model_path.is_file():
            errs.append(f"realtime session record missing: {model_path}")
        else:
            try:
                model = json.loads(model_path.read_text(encoding="utf-8"))
                prov = model.get("app_provenance") if isinstance(model, dict) else None
                macho = prov.get("macho_sha256") if isinstance(prov, dict) else None
            except (OSError, ValueError, UnicodeError) as exc:
                errs.append(f"realtime session record unreadable: {exc}")
        want = app_sha or pinned_macho
        if not isinstance(macho, str) or not HEX64_RE.match(macho):
            errs.append("realtime session carries no valid MACH-O sha256")
        elif macho != want:
            errs.append(f"realtime MACH-O {macho[:16]}… != pinned/app-want "
                        f"{want[:16]}… (combined receipts must share the build)")
    if errs:
        raise CellBlocked(
            "Live Activity evidence absent/invalid (panel stays pending): "
            + "; ".join(errs))
    return records


def render_la_panel(*, run: Path, locale: str, app_sha: str | None,
                    pinned_macho: str, art: Image.Image, bezel_path: Path,
                    bezel_sha: str, profile: dict, cell_out: Path,
                    out_root: Path, store: str, run_id: str,
                    target: str = "iphone69") -> tuple[dict, Path]:
    """Render the combined LA panel via builder v11, or raise CellBlocked."""
    headline = LA_HEADLINE_DRAFTS.get(locale)
    if headline is None:
        raise CellBlocked(
            f"no Live Activity headline draft for locale {locale!r} — pending")
    records = verify_la_evidence(run, locale, app_sha, pinned_macho,
                                 target=target)
    lines = _la_headline_lines(locale, headline, target=target)
    pt = (panels_builder.TYPE_63 if target == "iphone63"
          else panels_builder.TYPE_69)["la"][0][0]
    canvas = (panels_builder.CANVAS_63 if target == "iphone63"
              else panels_builder.CANVAS_69)
    la_fn = (panels_builder.la_panel_v11_63 if target == "iphone63"
             else panels_builder.la_panel_v11_69)
    dest = cell_out / f"{LA_PANEL_FRAME}.png"
    imgs: list[Image.Image] = []
    try:
        for frame in LA_FRAMES:
            imgs.append(Image.open(ex.frame_png_path(run, frame)))
        try:
            if target == "iphone63":
                panel_rgba, layout = la_fn(
                    imgs[0], imgs[1], imgs[2], art,
                    tuple(profile["size"]), tuple(profile["at"]),
                    tuple(profile["native"]), locale,
                    [(headline, pt, True, 0)],
                    panels_builder.APPLE_SOURCE_63["mask_r"])
            else:
                panel_rgba, layout = la_fn(
                    imgs[0], imgs[1], imgs[2], art, locale,
                    [(headline, pt, True, 0)])
        except panels_builder.BuilderError as exc:
            raise CellBlocked(
                f"builder v11 composition refused the panel ({exc}) — pending")
    finally:
        for im in imgs:
            im.close()
    panel = panel_rgba.convert("RGB")
    if tuple(panel.size) != tuple(canvas):
        raise CellBlocked(f"LA panel size drift: {panel.size} — pending")
    try:
        panel.save(dest, icc_profile=SRGB.tobytes(), optimize=True)
        with Image.open(dest) as check:
            if tuple(check.size) != tuple(panel.size) or check.mode != "RGB":
                raise CellBlocked(f"LA panel verification failed: "
                                  f"{check.size} {check.mode}")
    except BaseException:
        if dest.is_file() or dest.is_symlink():
            dest.unlink()
        raise
    row = {
        "target": target, "title": profile["title"], "locale": locale,
        "store_locale": store, "frame": LA_PANEL_FRAME,
        "caption": headline,
        "caption_source": "in-file Live Activity headline draft "
                          "(review-only; not in release-copy.json)",
        "review_status": "review-only",
        "panel": dest.relative_to(out_root).as_posix(),
        "pixel_size": list(panel.size), "panel_sha256": digest(dest),
        "composition": f"builder.{la_fn.__name__} (v11 owner-Figma geometry)",
        "headline_lines": lines,
        "headline_font": f"{panels_builder.font_label(locale, True)} {pt}pt "
                         "(builder v11, coverage-verified)",
        "headline_font_size_px": pt,
        "source_run": run_id,
        "source_frames": list(LA_FRAMES),
        "source_sha256": records["la-lock"]["screenshot_sha256"],
        "source_sha256_by_frame": {
            f: records[f]["screenshot_sha256"] for f in LA_FRAMES},
        "app_macho_sha256": pinned_macho,
        "bezel": bezel_path.name, "bezel_release": profile["bezel_release"],
        "bezel_native_size": list(profile["native"]),
        "bezel_sha256": bezel_sha,
        "screen_origin_native": list(profile["at"]),
        "screen_size_native": list(profile["size"]),
        "la_layout": layout,
    }
    return row, dest


# ---------------------------------------------------------------------------
# Composition (prototype compose + natural headline wrap)
# ---------------------------------------------------------------------------

def wrap_lines(draw: ImageDraw.ImageDraw, text: str,
               font: ImageFont.FreeTypeFont, max_w: int) -> list[str]:
    """Greedy wrap; character-level when the text has no spaces (CJK)."""
    if draw.textlength(text, font=font) <= max_w:
        return [text]
    lines: list[str] = []

    def split_long(word: str) -> str:
        """Emit maximal fitting prefixes of an over-wide word; return rest."""
        while word and draw.textlength(word, font=font) > max_w:
            cut = 0
            for i in range(1, len(word) + 1):
                if draw.textlength(word[:i], font=font) <= max_w:
                    cut = i
                else:
                    break
            if cut == 0:
                raise CellBlocked(
                    f"headline word {word!r} wider than {max_w}px; "
                    "caption does not fit this panel")
            lines.append(word[:cut])
            word = word[cut:]
        return word

    if " " not in text:
        rest = split_long(text)
        if rest:
            lines.append(rest)
        return lines
    cur = ""
    for word in text.split(" "):
        if not word:
            continue
        if cur and draw.textlength(f"{cur} {word}", font=font) <= max_w:
            cur = f"{cur} {word}"
            continue
        if cur:
            lines.append(cur)
            cur = ""
        cur = split_long(word)
    if cur:
        lines.append(cur)
    return lines


def compose(raw: Path, art: Image.Image, cavity: Image.Image,
            profile: dict, caption: str, locale: str) -> dict:
    """One panel: 1:1 screenshot into the cavity, device on blue canvas."""
    with Image.open(raw) as image:
        if tuple(image.size) != tuple(profile["size"]):
            raise CellBlocked(
                f"refusing to resize screenshot {raw.name} "
                f"{image.size} into bezel slot {tuple(profile['size'])}")
        shot = as_srgb(image.convert("RGBA"))
    fill = Image.new("RGBA", shot.size, "white")
    fill.alpha_composite(shot)
    assembled = Image.new("RGBA", art.size)
    assembled.paste(fill, profile["at"], cavity)
    assembled.alpha_composite(art)

    w, h = profile["size"]
    base_cap_h = round(h * 0.135)
    pad_bottom = round(h * 0.055)
    pad_side = round(w * 0.055)
    base_pt = round(h * (0.036 if w < h else 0.046))
    max_text_w = w - 2 * pad_side
    max_cap_h = round(h * 0.32)

    # Find the first (largest) font whose wrapped block fits the band.
    chosen = None
    for scale in (1.0, 0.9, 0.82, 0.75):
        pt = max(10, int(round(base_pt * scale)))
        font, font_label = load_covering_font(locale, pt, caption)
        probe = ImageDraw.Draw(Image.new("RGB", (8, 8)))
        lines = wrap_lines(probe, caption, font, max_text_w)
        asc, desc = font.getmetrics()
        line_h = asc + desc + 6
        block_h = line_h * len(lines)
        cap_h = max(base_cap_h, block_h + 40)
        if cap_h <= max_cap_h:
            chosen = (pt, font, font_label, lines, line_h, block_h, cap_h)
            break
    if chosen is None:
        raise CellBlocked(
            f"headline does not fit {w}x{h} panel even wrapped/smallest: "
            f"{caption!r}")
    pt, font, font_label, lines, line_h, block_h, cap_h = chosen

    scale = min((w - 2 * pad_side) / art.width,
                (h - cap_h - pad_bottom) / art.height, 1)
    if scale <= 0:
        raise CellBlocked("headline band leaves no room for the device")
    device_w, device_h = round(art.width * scale), round(art.height * scale)
    device = assembled.resize((device_w, device_h),
                              Image.Resampling.LANCZOS)
    top = h - pad_bottom - device_h
    if top < cap_h:
        raise CellBlocked("headline band overlaps the device placement")
    canvas = Image.new("RGBA", (w, h), ACCENT)
    canvas.alpha_composite(device, ((w - device_w) // 2, top))
    draw = ImageDraw.Draw(canvas)
    if len(lines) == 1:
        text_at = (w // 2, top // 2)
        bbox = draw.textbbox(text_at, caption, font=font, anchor="mm")
        if bbox[0] < pad_side or bbox[1] < 20 \
                or bbox[2] > w - pad_side or bbox[3] > top - 20:
            raise CellBlocked(
                f"headline does not fit: {caption!r} in {bbox}")
        draw.text(text_at, caption, fill="white", font=font, anchor="mm")
    else:
        y = (top - block_h) // 2
        for line in lines:
            bbox = draw.textbbox((w // 2, y), line, font=font, anchor="ma")
            if bbox[0] < pad_side or bbox[1] < 20 \
                    or bbox[2] > w - pad_side or bbox[3] > top - 20:
                raise CellBlocked(
                    f"wrapped headline line does not fit: {line!r} in {bbox}")
            draw.text((w // 2, y), line, fill="white", font=font,
                      anchor="ma")
            y += line_h
    return {"panel": canvas.convert("RGB"), "device_top_px": top,
            "device_draw_size": [device_w, device_h],
            "headline_lines": lines, "headline_font": font_label,
            "headline_font_size_px": pt, "caption_band_px": cap_h}


def make_contact_sheet(panel_paths: list[Path], dest: Path) -> None:
    thumbs = []
    for path in panel_paths:
        with Image.open(path) as im:
            thumb = im.copy()
            thumb.thumbnail((640, 760), Image.Resampling.LANCZOS)
            thumbs.append(thumb)
    gap = 18
    sheet = Image.new(
        "RGB",
        (sum(i.width for i in thumbs) + gap * (len(thumbs) + 1),
         max(i.height for i in thumbs) + gap * 2),
        "#E5EBF5")
    x = gap
    for img in thumbs:
        sheet.paste(img, (x, gap))
        x += img.width + gap
    sheet.save(dest, quality=94, icc_profile=SRGB.tobytes())


# ---------------------------------------------------------------------------
# CLI + cell rendering
# ---------------------------------------------------------------------------

def _parse_csv(value: str | None, name: str,
               parser: argparse.ArgumentParser) -> list[str] | None:
    if value is None:
        return None
    parts = [p.strip() for p in value.split(",") if p.strip()]
    if not parts:
        parser.error(f"--{name} must name at least one value")
    return parts


def build_parser() -> argparse.ArgumentParser:
    ap = argparse.ArgumentParser(
        description="Render the full review-only release panel set "
                    "(app frames; no upload, no submission).")
    ap.add_argument("--captures", required=True,
                    help="captures root: <target>/<locale>/run-id.txt + runs/")
    ap.add_argument("--bezels", required=True,
                    help="directory holding the official bezel PNGs")
    ap.add_argument("--out", required=True, help="output directory (created)")
    ap.add_argument("--app-sha", default=None,
                    help="expected session MACH-O SHA256 (hex64); when "
                         "given every rendered cell must match it")
    ap.add_argument("--targets", default=None,
                    help="comma-delimited target subset (default: all seven)")
    ap.add_argument("--locales", default=None,
                    help="comma-delimited locale subset, internal or "
                         "store form (default: release locales)")
    ap.add_argument("--live-activity", "--with-live-activity",
                    dest="live_activity", action="store_true",
                    help="iphone69/iphone63: also render the combined Live "
                         "Activity panel when the same run folder "
                         "registers genuine la-lock/la-compact/la-expanded "
                         "with combined receipts; otherwise pending")
    return ap


def _clear_cell_outputs(cell_out: Path, contact: Path) -> None:
    """Remove this run's stale files for one cell before rendering it."""
    for frame in (*FRAMES, LA_PANEL_FRAME):
        stale = cell_out / f"{frame}.png"
        if stale.is_file() or stale.is_symlink():
            stale.unlink()
    if contact.is_file() or contact.is_symlink():
        contact.unlink()


def render_cell(*, target: str, locale: str, captures_dir: Path,
                bezels_dir: Path, out_root: Path, app_sha: str | None,
                release_copy: dict | None,
                copy_error: str | None,
                live_activity: bool = False) -> tuple[dict, list[dict], list[Path]]:
    """Render one cell; returns (cell_status, rows, produced_files)."""
    profile = TARGETS[target]
    store = store_locale(locale)
    cell_out = out_root / "panels" / store / target
    contact = out_root / "contact-sheets" / f"{target}--{store}.jpg"
    cell_out.mkdir(parents=True, exist_ok=True)
    contact.parent.mkdir(parents=True, exist_ok=True)
    _clear_cell_outputs(cell_out, contact)
    cell = {"target": target, "title": profile["title"], "locale": locale,
            "store_locale": store, "status": "blocked", "reason": None,
            "run_id": None, "app_macho_sha256": None, "panels": [],
            "contact_sheet": None,
            "live_activity": live_activity_status(target)}
    produced: list[Path] = []
    try:
        captions, caption_source = captions_for(locale, release_copy,
                                                copy_error)
        run, run_id = resolve_run(captures_dir, target, locale)
        cell["run_id"] = run_id
        records, macho = verify_evidence(run, target, profile, locale,
                                         app_sha)
        cell["app_macho_sha256"] = macho
        bezel_path, allowed = resolve_bezel(bezels_dir, target, profile)
        art, cavity, bezel_sha = load_art(bezel_path, profile, allowed,
                                          target)
        rows = []
        panel_paths: list[Path] = []
        for frame in FRAMES:
            raw = ex.frame_png_path(run, frame)
            result = compose(raw, art, cavity, profile, captions[frame],
                             locale)
            dest = cell_out / f"{frame}.png"
            result["panel"].save(dest, icc_profile=SRGB.tobytes(),
                                 optimize=True)
            with Image.open(dest) as check:
                if tuple(check.size) != tuple(profile["size"]) \
                        or check.mode != "RGB":
                    raise CellBlocked(
                        f"panel verification failed for {target}/{frame}: "
                        f"{check.size} {check.mode}")
            panel_paths.append(dest)
            produced.append(dest)
            rows.append({
                "target": target, "title": profile["title"],
                "locale": locale, "store_locale": store, "frame": frame,
                "caption": captions[frame], "caption_source": caption_source,
                "review_status": "review-only",
                "panel": dest.relative_to(out_root).as_posix(),
                "pixel_size": list(profile["size"]),
                "panel_sha256": digest(dest),
                "device_top_px": result["device_top_px"],
                "device_draw_size": result["device_draw_size"],
                "headline_lines": result["headline_lines"],
                "headline_font": result["headline_font"],
                "headline_font_size_px": result["headline_font_size_px"],
                "source_run": run_id,
                "source_sha256": records[frame]["screenshot_sha256"],
                "app_macho_sha256": macho,
                "bezel": bezel_path.name,
                "bezel_release": profile["bezel_release"],
                "bezel_native_size": list(profile["native"]),
                "bezel_sha256": bezel_sha,
                "screen_origin_native": list(profile["at"]),
                "screen_size_native": list(profile["size"]),
            })
        if target in LA_TARGETS and live_activity:
            try:
                la_row, la_dest = render_la_panel(
                    run=run, locale=locale, app_sha=app_sha,
                    pinned_macho=macho, art=art, bezel_path=bezel_path,
                    bezel_sha=bezel_sha, profile=profile,
                    cell_out=cell_out, out_root=out_root, store=store,
                    run_id=run_id, target=target)
                rows.append(la_row)
                panel_paths.append(la_dest)
                produced.append(la_dest)
                cell["live_activity"] = {
                    "status": "rendered",
                    "detail": "Combined Live Activity panel rendered from "
                              "genuine external-lock-screen frames in the "
                              "pinned run folder (builder v11 composition).",
                    "panel": la_dest.relative_to(out_root).as_posix(),
                    "source_frames": list(LA_FRAMES),
                    "headline": la_row["caption"]}
            except CellBlocked as exc:
                cell["live_activity"] = {"status": "pending",
                                          "detail": str(exc)}
            except Exception as exc:
                cell["live_activity"] = {
                    "status": "pending",
                    "detail": f"Live Activity render failed "
                              f"({type(exc).__name__}: {exc}); panel "
                              "stays pending"}
        try:
            make_contact_sheet(panel_paths, contact)
            cell["contact_sheet"] = contact.relative_to(
                out_root).as_posix()
            produced.append(contact)
        except Exception as exc:  # overview is optional; panels stand
            cell["contact_sheet_note"] = f"contact sheet failed: {exc}"
        cell["status"] = "rendered"
        cell["panels"] = [p.relative_to(out_root).as_posix()
                          for p in panel_paths]
        return cell, rows, produced
    except CellBlocked as exc:
        _clear_cell_outputs(cell_out, contact)
        cell["reason"] = str(exc)
        if target in LA_TARGETS and live_activity:
            cell["live_activity"] = {
                "status": "pending",
                "detail": "Live Activity pending — app cell blocked; "
                          "not attempted (see cell reason)."}
        return cell, [], []
    except Exception as exc:  # one bad cell must never kill the batch
        _clear_cell_outputs(cell_out, contact)
        cell["reason"] = f"unexpected {type(exc).__name__}: {exc}"
        if target in LA_TARGETS and live_activity:
            cell["live_activity"] = {
                "status": "pending",
                "detail": "Live Activity pending — app cell blocked; "
                          "not attempted (see cell reason)."}
        return cell, [], []


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)

    targets_in = _parse_csv(args.targets, "targets", parser)
    if targets_in is None:
        targets = list(TARGET_ORDER)
    else:
        unknown = [t for t in targets_in if t not in TARGETS]
        if unknown:
            parser.error(f"unknown target(s) {unknown}; choices: "
                         f"{', '.join(TARGET_ORDER)}")
        targets = list(dict.fromkeys(targets_in))

    locales_in = _parse_csv(args.locales, "locales", parser)
    if locales_in is None:
        locales = list(DEFAULT_LOCALES)
    else:
        locales = [internal_locale(v) for v in locales_in]
        unknown = [v for v in locales if v not in req.KNOWN_LOCALES]
        if unknown:
            parser.error(f"unknown locale(s) {unknown}; known internal "
                         f"locales: {', '.join(req.KNOWN_LOCALES)} "
                         "(store forms de-DE/fr-FR/nl-NL/en-US accepted)")
        locales = list(dict.fromkeys(locales))

    app_sha = args.app_sha.lower() if args.app_sha else None
    if app_sha is not None and not HEX64_RE.match(app_sha):
        parser.error("--app-sha must be a 64-char lowercase hex SHA256")

    captures_dir = Path(args.captures)
    bezels_dir = Path(args.bezels)
    out_root = Path(args.out)
    try:
        out_root.mkdir(parents=True, exist_ok=True)
        (out_root / "panels").mkdir(parents=True, exist_ok=True)
        (out_root / "contact-sheets").mkdir(parents=True, exist_ok=True)
    except OSError as exc:
        print(f"invalid: cannot create output dir {out_root}: {exc}",
              file=sys.stderr)
        return EXIT_INVALID

    release_copy, copy_error = load_release_copy()
    generated = datetime.now(timezone.utc).isoformat(
        timespec="seconds").replace("+00:00", "Z")

    rows: list[dict] = []
    cells: list[dict] = []
    produced_all: list[Path] = []
    for target in targets:
        for locale in locales:
            cell, cell_rows, produced = render_cell(
                target=target, locale=locale, captures_dir=captures_dir,
                bezels_dir=bezels_dir, out_root=out_root, app_sha=app_sha,
                release_copy=release_copy, copy_error=copy_error,
                live_activity=args.live_activity)
            cells.append(cell)
            rows.extend(cell_rows)
            produced_all.extend(produced)
            if cell["status"] == "rendered":
                print(f"rendered {target}/{locale} ({len(cell_rows)} panels, "
                      f"run {cell['run_id']})")
            else:
                print(f"blocked: {target}/{locale}: {cell['reason']}",
                      file=sys.stderr)

    rendered = sum(1 for c in cells if c["status"] == "rendered")
    pending_live = [
        c for c in cells if args.live_activity and c["target"] in LA_TARGETS
        and c.get("live_activity", {}).get("status") != "rendered"
    ]
    if rendered != len(cells):
        completeness = "incomplete"
    elif pending_live:
        completeness = "app-panels-complete-live-activity-pending"
    else:
        completeness = "complete-for-requested-scope"
    subset_note = (
        "Requested scope is the full default matrix."
        if targets == list(TARGET_ORDER) and locales == list(DEFAULT_LOCALES)
        else f"Requested scope is a subset: targets={','.join(targets)} "
             f"locales={','.join(locales)}.")
    counts = {"cells": len(cells), "rendered_cells": rendered,
              "blocked_cells": len(cells) - rendered,
              "panels": len(rows),
              "live_activity_panels": sum(r["frame"] == LA_PANEL_FRAME for r in rows),
              "requested_live_activity_pending": len(pending_live)}
    statuses = {
        "schema_version": 1,
        "generated_utc": generated,
        "status": "review-only",
        "completeness": completeness,
        "scope_note": subset_note,
        "app_sha256_requested": app_sha,
        "live_activity_opt_in": args.live_activity,
        "targets": targets, "locales": locales,
        "store_locale_map": STORE_LOCALE_MAP,
        "counts": counts,
        "cells": cells,
    }
    manifest = {
        "schema_version": 1,
        "template": "release-review-v1",
        "composition": "prototype wide-feature composition generalized: "
                       "blue canvas, centered top headline, assembled "
                       "device at the bezel's native screen origin; "
                       "screenshot pixels inserted 1:1 (no retouch)",
        "status": "review-only",
        "completeness": completeness,
        "generated_utc": generated,
        "scope_note": subset_note,
        "scope": f"App frames {list(FRAMES)} for every target. Live "
                 "Activity (regular iPhone only, opt-in --live-activity): one "
                 "combined panel rendered only from genuine combined "
                 "evidence in the same run folder, otherwise pending per "
                 "cell; Duo/iPad omitted by owner policy. Review-only "
                 "set; this renderer performs no submission or upload.",
        "frames": list(FRAMES),
        "live_activity_opt_in": args.live_activity,
        "app_sha256_requested": app_sha,
        "targets": targets, "locales": locales,
        "store_locale_map": STORE_LOCALE_MAP,
        "bezel_releases": sorted({TARGETS[t]["bezel_release"]
                                  for t in targets}),
        "renderer": {"tool": Path(__file__).name, "pillow_version": _PIL.__version__,
                     "python_version": platform.python_version()},
        "counts": counts,
        "rows": rows,
        "cells": cells,
    }
    manifest_path = out_root / "manifest.json"
    statuses_path = out_root / "statuses.json"
    manifest_path.write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8")
    statuses_path.write_text(
        json.dumps(statuses, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8")

    lines = [
        "# Lifio — release review panels",
        "",
        "Review-only set. Every panel traces to one verified pinned "
        "capture run (receipt, locale binding, native geometry, pinned "
        "totals, and digests checked before rendering); no screenshot "
        "was inherited from another cell or fabricated. This archive "
        "is for owner review of the new template only.",
        "",
        subset_note,
        "",
        f"Frames: {', '.join(FRAMES)} (app frames). Live Activity: "
        "opt-in for iphone69 (--live-activity) from genuine combined "
        "evidence, otherwise pending per cell; omitted by owner policy "
        "for Duo/iPad targets.",
        "",
        f"Cells rendered: {rendered}/{len(cells)}; panels: {len(rows)}.",
        "",
    ]
    blocked = [c for c in cells if c["status"] != "rendered"]
    if blocked:
        lines += ["## Blocked cells (actionable)", ""]
        for cell in blocked:
            lines.append(f"- {cell['target']}/{cell['locale']} "
                         f"({cell['store_locale']}): {cell['reason']}")
        lines.append("")
    if pending_live:
        lines += ["## Regular iPhone Live Activity panels pending", ""]
        for cell in pending_live:
            lines.append(f"- {cell['store_locale']}: {cell['live_activity']['detail']}")
        lines.append("")
    lines += [
        "See `manifest.json` for the per-panel record (caption, font, "
        "source run and digests, bezel pin) and `statuses.json` for "
        "the per-cell record.",
        "",
    ]
    readme_path = out_root / "README.md"
    readme_path.write_text("\n".join(lines), encoding="utf-8")
    produced_all += [manifest_path, statuses_path, readme_path]

    archive = out_root / ZIP_NAME
    from zipfile import ZIP_DEFLATED, ZipFile
    with ZipFile(archive, "w", ZIP_DEFLATED) as zf:
        for path in sorted(set(produced_all)):
            if path.is_file():
                zf.write(path, path.relative_to(out_root).as_posix())
    with ZipFile(archive) as zf:
        bad = zf.testzip()
    if bad is not None:
        print(f"invalid: archive verification failed at {bad}",
              file=sys.stderr)
        return EXIT_INVALID
    print(f"wrote {manifest_path}")
    print(f"wrote {archive} ({len(rows)} panels, {rendered}/{len(cells)} "
          "cells rendered, review-only)")
    if rendered != len(cells):
        return EXIT_INVALID
    return EXIT_PENDING_LIVE if pending_live else EXIT_OK


if __name__ == "__main__":
    sys.exit(main())
