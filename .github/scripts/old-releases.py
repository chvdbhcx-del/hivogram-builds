#!/usr/bin/env python3
"""Prints the tags of the app releases that release-all.sh may delete. Usage: old-releases.py <releases.json> <plan.tsv>

A release goes only when a newer build of its app has been out for GRACE. An installed app looks for updates once an
hour and downloads the build it found then: on 2026-12-22 builds 125 and 126 came out 43 minutes apart, 125 was deleted
a minute after 126, and apps that still offered 125 could not download it («Не получилось скачать установщик»).
"""
import json, re, sys
from datetime import datetime, timedelta, timezone

GRACE = timedelta(days=3)
KEEP = {"android": 3}  # native Android (android-v…): at least the last 3 builds, every other app its newest
TAG = re.compile(r"(hivogram|lite|unigram|android|desktop)-v[0-9.]+-build\.(\d+)$")


def old_releases(releases, used, now):
    """`used`: tags a file of the shared release comes from."""
    published = lambda r: datetime.fromisoformat(r["published_at"].replace("Z", "+00:00"))
    apps = {}
    for r in releases:
        m = TAG.match(r["tag_name"])
        if m and not r["draft"] and not r.get("prerelease") and r.get("published_at"):
            apps.setdefault(m.group(1), []).append((int(m.group(2)), published(r), r["tag_name"]))
    old = []
    for app, rs in apps.items():
        # Newest = highest build number (builds can run side by side and finish out of order), then publish time
        rs.sort(reverse=True)
        for i, (_, _, tag) in enumerate(rs):
            if i < KEEP.get(app, 1) or tag in used:
                continue
            replaced = min(at for _, at, _ in rs[:i])  # when the first newer build came out
            if now - replaced >= GRACE:
                old.append(tag)
    return old


if __name__ == "__main__":
    releases = json.load(open(sys.argv[1]))
    used = {l.split("\t")[1] for l in open(sys.argv[2]) if l.strip()}
    for tag in old_releases(releases, used, datetime.now(timezone.utc)):
        print(tag)
