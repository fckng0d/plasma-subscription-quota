#!/usr/bin/env python3
"""Build a reproducible .plasmoid archive from package/."""
from __future__ import annotations

import hashlib
import json
import os
import pathlib
import stat
import sys
import time
import zipfile
from typing import NoReturn

ROOT = pathlib.Path(__file__).resolve().parent.parent
PACKAGE = ROOT / "package"


def fail(message: str) -> "NoReturn":
    print(f"build-plasmoid: {message}", file=sys.stderr)
    raise SystemExit(1)


def main() -> int:
    force = "--force" in sys.argv[1:]
    unknown = [arg for arg in sys.argv[1:] if arg != "--force"]
    if unknown:
        fail(f"unknown option: {unknown[0]}")

    metadata_path = PACKAGE / "metadata.json"
    try:
        metadata = json.loads(metadata_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        fail(f"invalid metadata.json: {error}")
    if metadata.get("KPackageStructure") != "Plasma/Applet":
        fail("KPackageStructure must be Plasma/Applet")
    plugin = metadata.get("KPlugin")
    if not isinstance(plugin, dict):
        fail("KPlugin must be an object")
    plugin_id = plugin.get("Id")
    version = plugin.get("Version")
    if not isinstance(plugin_id, str) or not plugin_id:
        fail("KPlugin.Id is missing")
    if not isinstance(version, str) or not version:
        fail("KPlugin.Version is missing")

    out_dir = ROOT / "dist"
    out_dir.mkdir(exist_ok=True)
    artifact = out_dir / f"{plugin_id}-{version}.plasmoid"
    checksum = out_dir / f"{artifact.name}.sha256"
    if not force and (artifact.exists() or checksum.exists()):
        fail(f"artifact already exists: {artifact} (use --force)")

    epoch = int(os.environ.get("SOURCE_DATE_EPOCH", "315532800"))
    date_time = time.gmtime(epoch)[:6]

    files = [
        path
        for path in sorted(PACKAGE.rglob("*"))
        if path.is_file()
        and "__pycache__" not in path.parts
        and path.suffix != ".pyc"
    ]
    if not files:
        fail("package/ is empty")
    for path in files:
        if path.is_symlink():
            fail(f"symbolic links are not allowed: {path}")

    license_path = ROOT / "LICENSE"
    if not license_path.is_file():
        fail("LICENSE is missing")

    with zipfile.ZipFile(
        artifact, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9
    ) as archive:
        for path in files:
            relative = path.relative_to(PACKAGE).as_posix()
            info = zipfile.ZipInfo(relative, date_time=date_time)
            info.compress_type = zipfile.ZIP_DEFLATED
            info.create_system = 3
            mode = 0o755 if os.access(path, os.X_OK) else 0o644
            info.external_attr = (stat.S_IFREG | mode) << 16
            archive.writestr(
                info,
                path.read_bytes(),
                compress_type=zipfile.ZIP_DEFLATED,
                compresslevel=9,
            )
        license_info = zipfile.ZipInfo("LICENSE", date_time=date_time)
        license_info.compress_type = zipfile.ZIP_DEFLATED
        license_info.create_system = 3
        license_info.external_attr = (stat.S_IFREG | 0o644) << 16
        archive.writestr(
            license_info,
            license_path.read_bytes(),
            compress_type=zipfile.ZIP_DEFLATED,
            compresslevel=9,
        )

    with zipfile.ZipFile(artifact) as archive:
        names = archive.namelist()
        if "metadata.json" not in names:
            fail("metadata.json is not at the archive root")
        if "contents/ui/main.qml" not in names:
            fail("contents/ui/main.qml is missing")

    digest = hashlib.sha256(artifact.read_bytes()).hexdigest()
    checksum.write_text(f"{digest}  {artifact.name}\n", encoding="utf-8")
    print(f"built {artifact}")
    print(f"checksum {checksum}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
