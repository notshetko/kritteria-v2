#!/usr/bin/env python3
"""Kritteria v2 - synced lyrics fetcher (LRCLIB, stdlib only).

Usage: fetch-lrclib.py <title> <artist> [album] [duration_seconds]
Prints a single JSON line:
  {"status":"ok","source":"LRCLIB","synced":true,"plain":"","lines":[{"t":1.23,"text":"..."}]}
  {"status":"not_found"|"no_info"}
"""

import hashlib
import json
import os
import re
import sys
import time
import urllib.parse
import urllib.request

API = "https://lrclib.net/api/"
UA = "Kritteria-v2/0.1 (Quickshell lyrics client)"
CACHE_DIR = os.path.expanduser("~/.cache/kritteria-v2/lyrics")
CACHE_TTL = 7 * 24 * 3600
TS_RE = re.compile(r"\[(\d{1,3}):(\d{1,2}(?:[.:]\d{1,3})?)\]")


def emit(obj):
    sys.stdout.write(json.dumps(obj, ensure_ascii=False, separators=(",", ":")) + "\n")


def norm(value):
    return re.sub(r"[^\w]+", " ", (value or "").casefold(), flags=re.UNICODE).strip()


def get_json(url, timeout=5.0):
    request = urllib.request.Request(url, headers={"User-Agent": UA, "Accept": "application/json"})
    with urllib.request.urlopen(request, timeout=timeout) as response:
        return json.loads(response.read().decode("utf-8", "replace"))


def parse_lrc(raw):
    lines = []
    for row in (raw or "").splitlines():
        stamps = TS_RE.findall(row)
        if not stamps:
            continue
        text = TS_RE.sub("", row).strip()
        for minutes, seconds in stamps:
            try:
                stamp = int(minutes) * 60 + float(seconds.replace(":", "."))
            except ValueError:
                continue
            lines.append({"t": round(stamp, 3), "text": text})
    lines.sort(key=lambda line: line["t"])
    result = []
    for line in lines:
        if result and abs(result[-1]["t"] - line["t"]) < 0.001:
            if not result[-1]["text"] and line["text"]:
                result[-1]["text"] = line["text"]
            continue
        result.append(line)
    return result


def score(item, title, artist, duration):
    value = 0.0
    if norm(item.get("trackName")) == norm(title):
        value += 4.0
    elif norm(title) in norm(item.get("trackName")):
        value += 1.5
    if norm(item.get("artistName")) == norm(artist):
        value += 3.0
    elif norm(artist) in norm(item.get("artistName")):
        value += 1.0
    if item.get("syncedLyrics"):
        value += 2.0
    item_duration = item.get("duration") or 0
    if duration and item_duration:
        value -= min(abs(item_duration - duration) / 10.0, 3.0)
    return value


def pick_best(items, title, artist, duration):
    if not items:
        return None
    return max(items, key=lambda item: score(item, title, artist, duration))


def build(item):
    if not item:
        return {"status": "not_found"}
    synced_raw = item.get("syncedLyrics") or ""
    plain = item.get("plainLyrics") or ""
    if synced_raw:
        lines = parse_lrc(synced_raw)
        if lines:
            return {"status": "ok", "source": "LRCLIB", "synced": True, "plain": plain, "lines": lines}
    if plain.strip():
        return {"status": "ok", "source": "LRCLIB", "synced": False, "plain": plain, "lines": []}
    return {"status": "not_found"}


def fetch(title, artist, album, duration):
    base_params = {"track_name": title, "artist_name": artist}
    if album:
        base_params["album_name"] = album
    if duration:
        base_params["duration"] = str(int(round(duration)))
        try:
            return build(get_json(API + "get?" + urllib.parse.urlencode(base_params)))
        except Exception:
            pass
    try:
        items = get_json(API + "search?" + urllib.parse.urlencode(base_params))
        if isinstance(items, list):
            return build(pick_best(items, title, artist, duration))
    except Exception:
        pass
    return {"status": "not_found"}


def main():
    title = (sys.argv[1] if len(sys.argv) > 1 else "").strip()
    artist = (sys.argv[2] if len(sys.argv) > 2 else "").strip()
    album = (sys.argv[3] if len(sys.argv) > 3 else "").strip()
    try:
        duration = float(sys.argv[4]) if len(sys.argv) > 4 else 0.0
    except ValueError:
        duration = 0.0

    if not title or not artist:
        emit({"status": "no_info"})
        return

    key = hashlib.sha1(
        f"{norm(title)}|{norm(artist)}|{norm(album)}|{int(duration)}".encode("utf-8")
    ).hexdigest()
    cache_file = os.path.join(CACHE_DIR, key + ".json")
    try:
        if os.path.exists(cache_file) and time.time() - os.path.getmtime(cache_file) < CACHE_TTL:
            with open(cache_file, "r", encoding="utf-8") as handle:
                cached = json.load(handle)
            if isinstance(cached, dict):
                emit(cached)
                return
    except Exception:
        pass

    result = fetch(title, artist, album, duration)
    if result.get("status") == "ok":
        try:
            os.makedirs(CACHE_DIR, exist_ok=True)
            with open(cache_file, "w", encoding="utf-8") as handle:
                json.dump(result, handle, ensure_ascii=False)
        except Exception:
            pass
    emit(result)


if __name__ == "__main__":
    main()
