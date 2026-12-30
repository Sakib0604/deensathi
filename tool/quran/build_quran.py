#!/usr/bin/env python3
"""Quran data for Deen Sathi: fetch the sources, build app data, verify it.

    python3 -I tool/quran/build_quran.py fetch    # download into tool/quran/sources/
    python3 -I tool/quran/build_quran.py build    # write assets/quran/ (split JSON)
    python3 -I tool/quran/build_quran.py verify   # CI: outputs == sources

Sources (see CLAUDE.md section 5; never edit their text):
  * Arabic: Tanzil Uthmani text, CC BY 3.0, used verbatim - tanzil.net
  * Metadata: Tanzil quran-data.xml (surah names, ayah counts, juz, pages)
  * Translations: QuranEnc.com API - Bangla (Zakaria, Rowwad), English
    (Saheeh International). Terms: no modification, credit the publisher
    and QuranEnc, show the version, keep updated, no inappropriate ads.

Only the standard library is used so CI needs nothing extra.
"""

from __future__ import annotations

import hashlib
import json
import shutil
import sys
import time
import subprocess
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SOURCES = ROOT / "tool" / "quran" / "sources"
OUT = ROOT / "assets" / "quran"

SURAH_COUNT = 114
AYAH_COUNT = 6236

TANZIL_TEXT_URL = (
    "https://tanzil.net/pub/download/index.php?quranType=uthmani&outType=xml"
    "&marks=true&sajdah=true&rub=true&tatweel=true&agree=true"
)
TANZIL_META_URL = "https://tanzil.net/res/text/metadata/quran-data.xml"
QURANENC_SURA_URL = "https://quranenc.com/api/v1/translation/sura/{key}/{sura}"
QURANENC_LIST_URL = "https://quranenc.com/api/v1/translations/list"

# Translations shipped with the app. `version` is filled from QuranEnc's list
# at fetch time; `version_fallback` is used only when the list omits the key
# (bengali_zakaria: version shown on quranenc.com, 22/05/2021).
TRANSLATIONS = [
    {
        "key": "bengali_zakaria",
        "language": "bn",
        "name": "Dr. Abu Bakr Muhammad Zakaria",
        "publisher": "King Fahd Complex for the Printing of the Holy Quran",
        "version_fallback": "1.1.1",
    },
    {
        "key": "bengali_rwwad",
        "language": "bn",
        "name": "Rowwad Translation Center",
        "publisher": "Rowwad Translation Center",
    },
    {
        "key": "english_saheeh",
        "language": "en",
        "name": "Saheeh International",
        "publisher": "Noor International Center",
    },
]

USER_AGENT = "DeenSathiBuild/1.0 (Quran data build script)"


# ── fetch ────────────────────────────────────────────────────────────────


def _get(url: str) -> bytes:
    # curl uses the system's CA certificates (python.org builds on macOS
    # often have none); TLS verification stays on.
    result = subprocess.run(
        ["curl", "--fail", "--silent", "--show-error", "--location",
         "--max-time", "60", "--user-agent", USER_AGENT, url],
        capture_output=True,
        check=False,
    )
    if result.returncode != 0:
        raise RuntimeError(f"download failed: {url}: {result.stderr.decode().strip()}")
    return result.stdout


def fetch() -> None:
    SOURCES.mkdir(parents=True, exist_ok=True)
    (SOURCES / "quran-uthmani.xml").write_bytes(_get(TANZIL_TEXT_URL))
    (SOURCES / "quran-data.xml").write_bytes(_get(TANZIL_META_URL))
    print("tanzil: text and metadata")

    listed = {
        t["key"]: t
        for t in json.loads(_get(QURANENC_LIST_URL)).get("translations", [])
    }
    manifest = {"fetched_at": time.strftime("%Y-%m-%d"), "translations": []}
    for t in TRANSLATIONS:
        rows = []
        for sura in range(1, SURAH_COUNT + 1):
            data = json.loads(_get(QURANENC_SURA_URL.format(key=t["key"], sura=sura)))
            rows.extend(data["result"])
            time.sleep(0.2)  # be polite to QuranEnc
        (SOURCES / f"{t['key']}.json").write_text(
            json.dumps(rows, ensure_ascii=False, indent=0), encoding="utf-8"
        )
        info = listed.get(t["key"], {})
        manifest["translations"].append(
            {
                "key": t["key"],
                "title": info.get("title") or t["name"],
                "version": info.get("version") or t.get("version_fallback"),
                "version_source": "quranenc api list" if info else "quranenc.com page",
                "last_update": info.get("last_update"),
            }
        )
        print(f"quranenc: {t['key']} ({len(rows)} ayahs)")
    (SOURCES / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )


# ── read sources ─────────────────────────────────────────────────────────


def _arabic() -> dict[tuple[int, int], str]:
    tree = ET.parse(SOURCES / "quran-uthmani.xml")
    text = {}
    for sura in tree.getroot().iter("sura"):
        s = int(sura.get("index"))
        for aya in sura.iter("aya"):
            a = int(aya.get("index"))
            # Bismillah is a separate attribute in Tanzil; keep it as given.
            text[(s, a)] = aya.get("text")
    return text


def _bismillah() -> dict[int, str]:
    tree = ET.parse(SOURCES / "quran-uthmani.xml")
    out = {}
    for sura in tree.getroot().iter("sura"):
        first = sura.find("aya")
        if first is not None and first.get("bismillah"):
            out[int(sura.get("index"))] = first.get("bismillah")
    return out


def _metadata() -> dict:
    root = ET.parse(SOURCES / "quran-data.xml").getroot()
    suras = [
        {
            "index": int(s.get("index")),
            "ayas": int(s.get("ayas")),
            "start": int(s.get("start")),
            "name": s.get("name"),
            "tname": s.get("tname"),
            "ename": s.get("ename"),
            "type": s.get("type"),
            "order": int(s.get("order")),
            "rukus": int(s.get("rukus")),
        }
        for s in root.find("suras").iter("sura")
    ]
    def marks(section: str, tag: str) -> list[tuple[int, int]]:
        return [
            (int(e.get("sura")), int(e.get("aya")))
            for e in root.find(section).iter(tag)
        ]
    return {
        "suras": suras,
        "juz": marks("juzs", "juz"),
        "pages": marks("pages", "page"),
        "sajdas": marks("sajdas", "sajda"),
    }


def _translation(key: str) -> dict[tuple[int, int], dict]:
    rows = json.loads((SOURCES / f"{key}.json").read_text(encoding="utf-8"))
    return {
        (int(r["sura"]), int(r["aya"])): {
            "text": r["translation"],
            "footnotes": r.get("footnotes") or "",
        }
        for r in rows
    }


def _manifest() -> dict:
    return json.loads((SOURCES / "manifest.json").read_text(encoding="utf-8"))


def _start_of(marks: list[tuple[int, int]], sura: int, aya: int) -> int:
    """1-based index of the last mark at or before (sura, aya)."""
    number = 0
    for i, mark in enumerate(marks, start=1):
        if mark <= (sura, aya):
            number = i
    return number


def _digest(parts) -> str:
    h = hashlib.sha256()
    for part in parts:
        h.update(part.encode("utf-8"))
        h.update(b"\x00")
    return h.hexdigest()


# ── build ────────────────────────────────────────────────────────────────
#
# Output layout (small files, so opening a surah loads only what is shown):
#   index.json                 surahs (with Bangla names), juz starts,
#                              translations + versions, checksums, sources
#   ar/NNN.json                {"bismillah", "ayahs": [[text, juz, page, sajda], ...]}
#   tr/<key>/NNN.json          [translation text per ayah]
#   fn/<key>/NNN.json          [footnotes per ayah] - loaded only on demand


def _write_json(path: Path, value) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(
        json.dumps(value, ensure_ascii=False, separators=(",", ":")),
        encoding="utf-8",
    )


def _surah_names_bn() -> dict[int, str]:
    names = json.loads((ROOT / "tool" / "quran" / "surah_names_bn.json").read_text(encoding="utf-8"))
    return {int(k): v for k, v in names.items() if not k.startswith("_")}


def build() -> None:
    arabic = _arabic()
    bismillah = _bismillah()
    meta = _metadata()
    manifest = _manifest()
    names_bn = _surah_names_bn()
    translations = {t["key"]: _translation(t["key"]) for t in TRANSLATIONS}
    versions = {t["key"]: t for t in manifest["translations"]}

    keys = sorted(arabic)
    juz_of = {k: _start_of(meta["juz"], *k) for k in keys}
    page_of = {k: _start_of(meta["pages"], *k) for k in keys}
    sajdas = set(meta["sajdas"])

    shutil.rmtree(OUT, ignore_errors=True)
    for s in meta["suras"]:
        sid = s["index"]
        ayahs = range(1, s["ayas"] + 1)
        _write_json(
            OUT / "ar" / f"{sid:03d}.json",
            {
                "bismillah": bismillah.get(sid),
                "ayahs": [
                    [arabic[(sid, a)], juz_of[(sid, a)], page_of[(sid, a)], int((sid, a) in sajdas)]
                    for a in ayahs
                ],
            },
        )
        for t in TRANSLATIONS:
            rows = translations[t["key"]]
            _write_json(OUT / "tr" / t["key"] / f"{sid:03d}.json", [rows[(sid, a)]["text"] for a in ayahs])
            _write_json(OUT / "fn" / t["key"] / f"{sid:03d}.json", [rows[(sid, a)]["footnotes"] for a in ayahs])

    index = {
        "surahs": [
            {"id": s["index"], "ayahs": s["ayas"], "name_ar": s["name"],
             "name_bn": names_bn[s["index"]], "name_translit": s["tname"],
             "name_en": s["ename"], "revelation": s["type"],
             "page": page_of[(s["index"], 1)]}
            for s in meta["suras"]
        ],
        "juz_starts": [{"surah": s, "ayah": a, "page": page_of[(s, a)]} for s, a in meta["juz"]],
        "translations": [
            {**{k: t[k] for k in ("key", "language", "name", "publisher")},
             "title": versions[t["key"]]["title"],
             "version": versions[t["key"]]["version"]}
            for t in TRANSLATIONS
        ],
        "checksums": _checksums(arabic, translations),
        "sources": {
            "arabic": "Tanzil Project, Uthmani text, CC BY 3.0, unchanged - tanzil.net",
            "metadata": "Tanzil Project quran-data.xml - tanzil.net",
            "translations": "QuranEnc.com",
        },
    }
    (OUT / "index.json").write_text(
        json.dumps(index, ensure_ascii=False, indent=1) + "\n", encoding="utf-8"
    )
    print(f"built {len(meta['suras'])} surahs, {len(keys)} ayahs -> {OUT.relative_to(ROOT)}")


def _checksums(arabic, translations) -> dict[str, str]:
    keys = sorted(arabic)
    sums = {"arabic": _digest(arabic[k] for k in keys)}
    for key, rows in translations.items():
        sums[key] = _digest(rows[k]["text"] + "\x01" + rows[k]["footnotes"] for k in keys)
    return sums


# ── verify ───────────────────────────────────────────────────────────────


def _read(path: Path):
    return json.loads(path.read_text(encoding="utf-8"))


def verify() -> None:
    errors: list[str] = []
    arabic = _arabic()
    translations = {t["key"]: _translation(t["key"]) for t in TRANSLATIONS}
    meta = _metadata()

    if len(meta["suras"]) != SURAH_COUNT:
        errors.append(f"metadata: {len(meta['suras'])} surahs")
    if len(arabic) != AYAH_COUNT:
        errors.append(f"arabic: {len(arabic)} ayahs")
    for key, rows in translations.items():
        if set(rows) != set(arabic):
            errors.append(f"{key}: ayah set differs from the Arabic text")

    index = _read(OUT / "index.json")
    if index["checksums"] != _checksums(arabic, translations):
        errors.append("index.json checksums differ from the sources")
    if len(index["surahs"]) != SURAH_COUNT or any(not s["name_bn"] for s in index["surahs"]):
        errors.append("index.json: surah list or Bangla names incomplete")

    # Every output text must be byte-identical to its source.
    seen = 0
    for s in meta["suras"]:
        sid = s["index"]
        ar = _read(OUT / "ar" / f"{sid:03d}.json")["ayahs"]
        if len(ar) != s["ayas"]:
            errors.append(f"surah {sid}: {len(ar)} Arabic ayahs")
        for a, row in enumerate(ar, start=1):
            seen += 1
            if row[0] != arabic[(sid, a)]:
                errors.append(f"{(sid, a)}: Arabic text changed")
        for key, rows in translations.items():
            texts = _read(OUT / "tr" / key / f"{sid:03d}.json")
            notes = _read(OUT / "fn" / key / f"{sid:03d}.json")
            for a in range(1, s["ayas"] + 1):
                if texts[a - 1] != rows[(sid, a)]["text"] or notes[a - 1] != rows[(sid, a)]["footnotes"]:
                    errors.append(f"{(sid, a)}: {key} text changed")
    if seen != AYAH_COUNT:
        errors.append(f"json: {seen} ayahs")

    if errors:
        print("\n".join(errors[:50]))
        sys.exit(f"verify failed: {len(errors)} problem(s)")
    print(f"verify ok: {SURAH_COUNT} surahs, {AYAH_COUNT} ayahs, checksums match")


if __name__ == "__main__":
    commands = {"fetch": fetch, "build": build, "verify": verify}
    if len(sys.argv) != 2 or sys.argv[1] not in commands:
        sys.exit(__doc__)
    commands[sys.argv[1]]()
