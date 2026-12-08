#!/usr/bin/env python3
"""Store quota samples and aggregate daily consumption for charts."""
from __future__ import annotations

import datetime as dt
import fcntl
import json
import os
import pathlib
import re

RETENTION_DAYS = 35
HEARTBEAT_SECONDS = 3600
MIN_INTERVAL_SECONDS = 300
MAX_GAP_SECONDS = 2 * 3600
MAX_LINES = 20000


def cache_root() -> pathlib.Path:
    base = os.environ.get("XDG_CACHE_HOME")
    root = pathlib.Path(base) if base else pathlib.Path.home() / ".cache"
    return root / "subscription-quota"


def history_root() -> pathlib.Path:
    return cache_root() / "history"


def safe_name(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9._-]", "_", str(value))


def sample_path(connection_id: str, window_key: str) -> pathlib.Path:
    return history_root() / safe_name(connection_id) / f"{safe_name(window_key)}.jsonl"


def parse_timestamp(value: str) -> float:
    text = str(value or "").strip()
    if not text:
        raise ValueError("empty timestamp")
    if text.endswith("Z"):
        text = text[:-1] + "+00:00"
    return dt.datetime.fromisoformat(text).timestamp()


def _load_lines(path: pathlib.Path) -> list[dict]:
    samples = []
    if not path.exists():
        return samples
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line:
            continue
        try:
            item = json.loads(line)
        except json.JSONDecodeError:
            continue
        if isinstance(item.get("ts"), (int, float)) and isinstance(item.get("left"), (int, float)):
            samples.append(item)
    samples.sort(key=lambda item: item["ts"])
    return samples


def _reset_info(previous: dict, current: dict) -> tuple[bool, str]:
    previous_reset = str(previous.get("resets_at") or "")
    current_reset = str(current.get("resets_at") or "")
    if not previous_reset or previous_reset == current_reset:
        return False, ""
    try:
        previous_ts = parse_timestamp(previous_reset)
        current_ts = parse_timestamp(current_reset)
    except ValueError:
        return True, previous_reset
    # resets_at is returned with sub-second jitter, so a tiny shift is not a reset.
    if abs(current_ts - previous_ts) < 60:
        return False, ""
    now = float(current.get("ts", 0))
    if previous_ts <= now + 60 and current_ts > previous_ts:
        return True, previous_reset
    return False, ""


def _delta(previous: dict, current: dict, reset: bool) -> float:
    before = float(previous.get("left", 0))
    after = float(current.get("left", 0))
    if before < 0 or after < 0:
        return 0.0
    if reset:
        return max(0.0, before) + max(0.0, 100.0 - after)
    if after <= before:
        return before - after
    return 0.0


def _migrate(samples: list[dict]) -> None:
    for index, item in enumerate(samples):
        if "burned" in item:
            item.setdefault("gap", False)
            item.setdefault("gap_from", 0)
            item.setdefault("reset_at", "")
            continue
        if index == 0:
            item.update(burned=0.0, gap=False, gap_from=0, reset_at="")
            continue
        previous = samples[index - 1]
        gap = float(item["ts"]) - float(previous["ts"]) > MAX_GAP_SECONDS
        reset, reset_at = _reset_info(previous, item)
        item.update(
            burned=0.0 if gap else _delta(previous, item, reset),
            gap=gap,
            gap_from=int(previous["ts"]) if gap else 0,
            reset_at=reset_at,
        )


def record_sample(
    connection_id: str,
    window_key: str,
    ts: float,
    left: float,
    resets_at: str,
) -> bool:
    path = sample_path(connection_id, window_key)
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("a+", encoding="utf-8") as handle:
        fcntl.flock(handle, fcntl.LOCK_EX)
        handle.seek(0)
        lines = handle.readlines()
        last = None
        for line in reversed(lines):
            try:
                candidate = json.loads(line)
            except json.JSONDecodeError:
                continue
            last = candidate
            break

        current = {"ts": int(ts), "left": float(left), "resets_at": resets_at or ""}
        reset = False
        reset_at = ""
        if last is not None:
            last_ts = float(last.get("ts", 0))
            if ts <= last_ts:
                fcntl.flock(handle, fcntl.LOCK_UN)
                return False
            delta = ts - last_ts
            reset, reset_at = _reset_info(last, current)
            unchanged = last.get("left") == left and not reset
            if unchanged and delta < HEARTBEAT_SECONDS:
                fcntl.flock(handle, fcntl.LOCK_UN)
                return False
            if not reset and delta < MIN_INTERVAL_SECONDS:
                fcntl.flock(handle, fcntl.LOCK_UN)
                return False
            gap = delta > MAX_GAP_SECONDS
            current["gap"] = gap
            current["gap_from"] = int(last_ts) if gap else 0
            current["burned"] = 0.0 if gap else _delta(last, current, reset)
            current["reset_at"] = reset_at
        else:
            current.update(gap=False, gap_from=0, burned=0.0, reset_at="")

        handle.seek(0, os.SEEK_END)
        handle.write(json.dumps(current, ensure_ascii=False) + "\n")
        handle.flush()
        if len(lines) >= MAX_LINES:
            cutoff = ts - RETENTION_DAYS * 86400
            handle.seek(0)
            kept = []
            for line in handle.readlines():
                try:
                    candidate = json.loads(line)
                except json.JSONDecodeError:
                    continue
                if float(candidate.get("ts", 0)) >= cutoff:
                    kept.append(line)
            handle.seek(0)
            handle.truncate()
            handle.writelines(kept)
            handle.flush()
        fcntl.flock(handle, fcntl.LOCK_UN)
    return True


def daily_values(connection_id: str, window_key: str, days: int, now: float | None = None) -> dict:
    days = max(1, min(90, int(days)))
    now = now if now is not None else dt.datetime.now().timestamp()
    samples = _load_lines(sample_path(connection_id, window_key))
    _migrate(samples)

    buckets: dict[str, float] = {}
    partial_days: set[str] = set()
    reset_days: dict[str, list[str]] = {}

    for item in samples:
        timestamp = float(item["ts"])
        if timestamp > now:
            continue
        day = dt.date.fromtimestamp(timestamp).isoformat()
        burned = float(item.get("burned", 0) or 0)
        if burned > 0:
            buckets[day] = buckets.get(day, 0.0) + burned
        if item.get("gap"):
            gap_from = int(item.get("gap_from") or 0)
            gap_day = dt.date.fromtimestamp(gap_from) if gap_from > 0 else dt.date.fromtimestamp(timestamp)
            while gap_day <= dt.date.fromtimestamp(timestamp):
                partial_days.add(gap_day.isoformat())
                gap_day += dt.timedelta(days=1)
        reset_at = str(item.get("reset_at") or "")
        if reset_at:
            try:
                reset_day = dt.date.fromtimestamp(parse_timestamp(reset_at)).isoformat()
            except ValueError:
                reset_day = day
            reset_days.setdefault(reset_day, []).append(reset_at)

    today = dt.date.fromtimestamp(now)
    result = []
    for offset in range(days - 1, -1, -1):
        day = today - dt.timedelta(days=offset)
        key = day.isoformat()
        result.append(
            {
                "date": key,
                "weekday": day.weekday(),
                "value": round(buckets.get(key, 0.0), 1),
                "partial": key in partial_days,
                "resets": reset_days.get(key, []),
            }
        )
    total = sum(item["value"] for item in result)
    dates = [dt.date.fromtimestamp(float(item["ts"])).isoformat() for item in samples]
    return {
        "ok": True,
        "days": result,
        "total": round(total, 1),
        "average": round(total / days, 1),
        "since": min(dates) if dates else None,
    }


def all_daily_values(days: int, now: float | None = None) -> dict:
    days = max(1, min(90, int(days)))
    charts = []
    root = history_root()
    if root.exists():
        for directory in sorted(path for path in root.iterdir() if path.is_dir()):
            for path in sorted(directory.glob("*.jsonl")):
                charts.append(
                    {
                        "connection": directory.name,
                        "window": path.stem,
                        **daily_values(directory.name, path.stem, days, now),
                    }
                )
    return {"ok": True, "days": days, "charts": charts}
