#!/usr/bin/env python3
"""Convert a gettext .po file into a QML JS translation table."""
from __future__ import annotations

import ast
import json
import pathlib
import sys

CONTEXT_SEPARATOR = "\u0004"


def quoted(line: str) -> str:
    start = line.find('"')
    if start < 0:
        return ""
    return ast.literal_eval(line[start:])


def parse_po(path: pathlib.Path) -> dict:
    table: dict = {}
    context: str | None = None
    msgid: str | None = None
    msgid_plural: str | None = None
    msgstr: str = ""
    plurals: dict[int, str] = {}
    mode = ""

    def commit() -> None:
        nonlocal context, msgid, msgid_plural, msgstr, plurals, mode
        if msgid is None or msgid == "":
            context = None
            msgid = None
            msgid_plural = None
            msgstr = ""
            plurals = {}
            mode = ""
            return
        key = f"{context}{CONTEXT_SEPARATOR}{msgid}" if context else msgid
        if msgid_plural is not None:
            count = max(plurals) + 1 if plurals else 0
            table[key] = [plurals.get(index, "") for index in range(count)]
        else:
            table[key] = msgstr
        context = None
        msgid = None
        msgid_plural = None
        msgstr = ""
        plurals = {}
        mode = ""

    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line:
            commit()
            continue
        if line.startswith("#"):
            continue
        if line.startswith("msgctxt "):
            context = quoted(line)
            mode = "context"
        elif line.startswith("msgid_plural "):
            msgid_plural = quoted(line)
            mode = "plural"
        elif line.startswith("msgid "):
            msgid = quoted(line)
            mode = "id"
        elif line.startswith("msgstr["):
            index = int(line[line.index("[") + 1 : line.index("]")])
            plurals[index] = quoted(line)
            mode = f"plural-{index}"
        elif line.startswith("msgstr "):
            msgstr = quoted(line)
            mode = "str"
        elif line.startswith('"'):
            value = quoted(line)
            if mode == "context":
                context = (context or "") + value
            elif mode == "id":
                msgid = (msgid or "") + value
            elif mode == "plural":
                msgid_plural = (msgid_plural or "") + value
            elif mode == "str":
                msgstr += value
            elif mode.startswith("plural-"):
                index = int(mode.split("-", 1)[1])
                plurals[index] = plurals.get(index, "") + value

    commit()
    return table


def main() -> int:
    if len(sys.argv) != 3:
        print("usage: po_to_js.py <input.po> <output.js>", file=sys.stderr)
        return 2
    source = pathlib.Path(sys.argv[1])
    target = pathlib.Path(sys.argv[2])
    table = parse_po(source)
    target.parent.mkdir(parents=True, exist_ok=True)
    body = json.dumps(table, ensure_ascii=False, indent=2)
    target.write_text(
        ".pragma library\n\nvar table = " + body + ";\n",
        encoding="utf-8",
    )
    print(f"wrote {len(table)} strings to {target}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
