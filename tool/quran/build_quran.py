#!/usr/bin/env python3
"""Quran data for Deen Sathi: fetch the sources, build app data, verify it.

    python3 -I tool/quran/build_quran.py fetch    # download into tool/quran/sources/
    python3 -I tool/quran/build_quran.py build    # write assets/quran/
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
import sqlite3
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


def build() -> None:
    arabic = _arabic()
    bismillah = _bismillah()
    meta = _metadata()
    manifest = _manifest()
    translations = {t["key"]: _translation(t["key"]) for t in TRANSLATIONS}
    versions = {t["key"]: t for t in manifest["translations"]}

    keys = sorted(arabic)
    juz_of = {k: _start_of(meta["juz"], *k) for k in keys}
    page_of = {k: _start_of(meta["pages"], *k) for k in keys}
    sajdas = set(meta["sajdas"])

    (OUT / "surah").mkdir(parents=True, exist_ok=True)
    db_path = OUT / "quran.sqlite"
    if db_path.exists():
        db_path.unlink()
    db = sqlite3.connect(db_path)
    db.executescript(
        """
        CREATE TABLE surah (id INTEGER PRIMARY KEY, ayah_count INTEGER,
          name_ar TEXT, name_translit TEXT, name_en TEXT, revelation TEXT,
          revelation_order INTEGER, rukus INTEGER, bismillah TEXT);
        CREATE TABLE ayah (surah INTEGER, ayah INTEGER, text_ar TEXT,
          juz INTEGER, page INTEGER, sajda INTEGER,
          PRIMARY KEY (surah, ayah));
        CREATE TABLE translation (key TEXT PRIMARY KEY, language TEXT,
          name TEXT, publisher TEXT, title TEXT, version TEXT);
        CREATE TABLE ayah_translation (key TEXT, surah INTEGER, ayah INTEGER,
          text TEXT, footnotes TEXT, PRIMARY KEY (key, surah, ayah));
        CREATE TABLE info (name TEXT PRIMARY KEY, value TEXT);
        """
    )

    for t in TRANSLATIONS:
        v = versions[t["key"]]
        db.execute(
            "INSERT INTO translation VALUES (?,?,?,?,?,?)",
            (t["key"], t["language"], t["name"], t["publisher"], v["title"], v["version"]),
        )

    for s in meta["suras"]:
        sid = s["index"]
        db.execute(
            "INSERT INTO surah VALUES (?,?,?,?,?,?,?,?,?)",
            (sid, s["ayas"], s["name"], s["tname"], s["ename"], s["type"],
             s["order"], s["rukus"], bismillah.get(sid)),
        )
        ayahs = []
        for a in range(1, s["ayas"] + 1):
            k = (sid, a)
            db.execute(
                "INSERT INTO ayah VALUES (?,?,?,?,?,?)",
                (sid, a, arabic[k], juz_of[k], page_of[k], int(k in sajdas)),
            )
            entry = {
                "n": a,
                "ar": arabic[k],
                "juz": juz_of[k],
                "page": page_of[k],
                "tr": {},
            }
            if k in sajdas:
                entry["sajda"] = True
            for t in TRANSLATIONS:
                row = translations[t["key"]][k]
                db.execute(
                    "INSERT INTO ayah_translation VALUES (?,?,?,?,?)",
                    (t["key"], sid, a, row["text"], row["footnotes"]),
                )
                entry["tr"][t["key"]] = row
            ayahs.append(entry)
        surah_json = {
            "id": sid,
            "name_ar": s["name"],
            "name_translit": s["tname"],
            "name_en": s["ename"],
            "revelation": s["type"],
            "bismillah": bismillah.get(sid),
            "ayahs": ayahs,
        }
        (OUT / "surah" / f"{sid:03d}.json").write_text(
            json.dumps(surah_json, ensure_ascii=False, separators=(",", ":")),
            encoding="utf-8",
        )

    index = {
        "surahs": [
            {"id": s["index"], "ayahs": s["ayas"], "name_ar": s["name"],
             "name_translit": s["tname"], "name_en": s["ename"],
             "revelation": s["type"]}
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
    for name, value in (("index", index),):
        (OUT / f"{name}.json").write_text(
            json.dumps(value, ensure_ascii=False, indent=1) + "\n", encoding="utf-8"
        )
    for k, v in index["checksums"].items():
        db.execute("INSERT INTO info VALUES (?,?)", (f"sha256_{k}", v))
    db.commit()
    db.execute("VACUUM")
    db.close()
    print(f"built {len(meta['suras'])} surahs, {len(keys)} ayahs -> {OUT.relative_to(ROOT)}")


def _checksums(arabic, translations) -> dict[str, str]:
    keys = sorted(arabic)
    sums = {"arabic": _digest(arabic[k] for k in keys)}
    for key, rows in translations.items():
        sums[key] = _digest(rows[k]["text"] + "\x01" + rows[k]["footnotes"] for k in keys)
    return sums


# ── verify ───────────────────────────────────────────────────────────────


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

    expected = _checksums(arabic, translations)
    index = json.loads((OUT / "index.json").read_text(encoding="utf-8"))
    if index["checksums"] != expected:
        errors.append("index.json checksums differ from the sources")

    # Every output text must be byte-identical to its source.
    seen = 0
    for s in meta["suras"]:
        data = json.loads((OUT / "surah" / f"{s['index']:03d}.json").read_text(encoding="utf-8"))
        if len(data["ayahs"]) != s["ayas"]:
            errors.append(f"surah {s['index']}: {len(data['ayahs'])} ayahs")
        for entry in data["ayahs"]:
            k = (s["index"], entry["n"])
            seen += 1
            if entry["ar"] != arabic[k]:
                errors.append(f"{k}: Arabic text changed")
            for key, rows in translations.items():
                if entry["tr"][key] != rows[k]:
                    errors.append(f"{k}: {key} text changed")
    if seen != AYAH_COUNT:
        errors.append(f"json: {seen} ayahs")

    db = sqlite3.connect(OUT / "quran.sqlite")
    if db.execute("SELECT count(*) FROM surah").fetchone()[0] != SURAH_COUNT:
        errors.append("sqlite: surah count")
    for s, a, text in db.execute("SELECT surah, ayah, text_ar FROM ayah"):
        if arabic.get((s, a)) != text:
            errors.append(f"sqlite {(s, a)}: Arabic text changed")
    for key, s, a, text, notes in db.execute("SELECT * FROM ayah_translation"):
        if translations[key].get((s, a)) != {"text": text, "footnotes": notes}:
            errors.append(f"sqlite {(s, a)}: {key} text changed")
    db.close()

    if errors:
        print("\n".join(errors[:50]))
        sys.exit(f"verify failed: {len(errors)} problem(s)")
    print(f"verify ok: {SURAH_COUNT} surahs, {AYAH_COUNT} ayahs, checksums match")


if __name__ == "__main__":
    commands = {"fetch": fetch, "build": build, "verify": verify}
    if len(sys.argv) != 2 or sys.argv[1] not in commands:
        sys.exit(__doc__)
    commands[sys.argv[1]]()
