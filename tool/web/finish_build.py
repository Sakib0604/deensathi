#!/usr/bin/env python3
"""Adds the offline copy to a finished web app build (see build_web.sh).

    finish_build.py <build folder>

Never for the admin panel: it must always be the newest version.
"""
import base64
import hashlib
import json
import pathlib
import shutil
import sys

HERE = pathlib.Path(__file__).parent
# Needed by every visitor. What only some need is kept when first used.
CORE = (
    "index.html",
    "flutter_bootstrap.js",
    "offline.js",
    "main.dart.js",
    "manifest.json",
    "favicon.png",
    "icons/icon.svg",
    "assets/AssetManifest.bin.json",
    "assets/FontManifest.json",
    "assets/assets/quran/index.json",
)
CORE_FOLDERS = ("assets/assets/data/", "assets/assets/fonts/", "assets/fonts/", "assets/packages/")
# About 1 MB as the host sends it.
QURAN_FOLDERS = ("assets/assets/quran/ar/", "assets/assets/quran/tr/bengali_zakaria/")
SKIPPED = {"sw.js", "version.json", "404.html", "flutter_service_worker.js"}


def checksum(file: pathlib.Path) -> str:
    return "sha256-" + base64.b64encode(hashlib.sha256(file.read_bytes()).digest()).decode()


def finish(build: pathlib.Path) -> None:
    page = build / "index.html"
    html = page.read_text(encoding="utf-8")
    if "offline.js" in html:
        sys.exit("This build is finished already; build again first")
    if html.count("</body>") != 1:
        sys.exit("index.html has changed: no single </body>")
    page.write_text(
        html.replace("</body>", '  <script src="offline.js" defer></script>\n</body>'), encoding="utf-8"
    )
    shutil.copy(HERE / "offline.js", build / "offline.js")
    for unneeded in [*build.rglob("*.symbols"), build / "flutter_service_worker.js"]:
        unneeded.unlink(missing_ok=True)

    files = {}
    for file in sorted(build.rglob("*")):
        path = file.relative_to(build).as_posix()
        if file.is_file() and not file.name.startswith(".") and path not in SKIPPED:
            files[path] = checksum(file)
    missing = [path for path in CORE if path not in files]
    if missing:
        sys.exit(f"Missing from the build: {missing}")
    core = [path for path in files if path in CORE or path.startswith(CORE_FOLDERS)]

    quran = [path for path in files if path.startswith(QURAN_FOLDERS)]
    if len(quran) != 2 * 114:
        sys.exit(f"Expected 228 Quran files, found {len(quran)}")

    worker = (HERE / "sw.js").read_text(encoding="utf-8")
    for empty, value in (("{}; /* files */", files), ("[]; /* core */", core), ("[]; /* quran */", quran)):
        if worker.count(empty) != 1:
            sys.exit(f"sw.js has changed: no single {empty}")
        worker = worker.replace(empty, json.dumps(value, ensure_ascii=False, indent=1) + ";")
    (build / "sw.js").write_text(worker, encoding="utf-8")
    # Hosts without rewrites (GitHub Pages) show this for /quran/2 and so on.
    shutil.copy(page, build / "404.html")

    size = sum((build / path).stat().st_size for path in core)
    print(f"Offline copy: {len(files)} files, {len(core)} fetched at once ({size / 1e6:.1f} MB)")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    finish(pathlib.Path(sys.argv[1]))
