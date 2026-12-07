#!/usr/bin/env python3
"""Checks App Store Connect text limits in a submission document.

Mark each copy-paste block with a limit comment on the line before it:

    <!-- limit: subtitle -->
    ```
    垃圾清理、应用卸载、释放空间
    ```

Known kinds: name/subtitle (30 chars), promo (170), description (4000), whatsnew (4000),
keywords (100 UTF-8 bytes), iapname (30), iapdesc (45), notes (4000).
Table cells can be checked with: <!-- limit: iapdesc --> `text` on one line.

Usage: check_lengths.py docs/appstore-submission.md   (exit code 1 if anything is too long)
"""
import re
import sys

LIMITS = {
    "name": (30, "chars"), "subtitle": (30, "chars"), "promo": (170, "chars"),
    "description": (4000, "chars"), "whatsnew": (4000, "chars"), "notes": (4000, "chars"),
    "keywords": (100, "bytes"), "iapname": (30, "chars"), "iapdesc": (45, "chars"),
}


def measure(text, unit):
    return len(text.encode("utf-8")) if unit == "bytes" else len(text)


def keyword_issues(text):
    issues = []
    if ", " in text:
        issues.append("no space after commas")
    words = [w for w in text.split(",") if w]
    if len(words) != len(set(w.lower() for w in words)):
        issues.append("duplicate keywords")
    if any(len(w.strip()) < 2 for w in words):
        issues.append("keyword shorter than 2 characters")
    return issues


def main(path):
    doc = open(path, encoding="utf-8").read()
    found = []
    for m in re.finditer(r"<!--\s*limit:\s*(\w+)\s*-->\s*\n```[^\n]*\n(.*?)\n```", doc, re.S):
        found.append((m.group(1), m.group(2)))
    for m in re.finditer(r"<!--\s*limit:\s*(\w+)\s*-->\s*`([^`\n]+)`", doc):
        found.append((m.group(1), m.group(2)))
    if not found:
        print("No <!-- limit: ... --> markers found.")
        return 1
    bad = 0
    for kind, text in found:
        if kind not in LIMITS:
            print(f"?    unknown limit kind '{kind}'")
            bad += 1
            continue
        limit, unit = LIMITS[kind]
        n = measure(text, unit)
        extra = keyword_issues(text) if kind == "keywords" else []
        ok = n <= limit and not extra
        bad += 0 if ok else 1
        preview = text.splitlines()[0][:40]
        print(f"{'OK  ' if ok else 'OVER'} {n:5}/{limit} {unit:5} {kind:11} {preview}" + (f"  ({'; '.join(extra)})" if extra else ""))
    return 1 if bad else 0


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(2)
    sys.exit(main(sys.argv[1]))
