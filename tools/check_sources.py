"""Checks docs/sources.md against the live pages: every page still answers, and every sentence we quote is still on it.
Before that it checks the guide against docs/sources.md: every sentence in quotation marks in the README and the pages
under docs/ must be one of the quoted sentences there, or a part of one.

  python3 tools/check_sources.py              all of them
  python3 tools/check_sources.py W3 S10       only these
  python3 tools/check_sources.py --near W3    for a quote that is not found, show the page around its first words

It reads the pages as a browser would, with no key and no account, one request for each page.
It ends with status 1 if a page is gone or a quote is no longer on it. Python 3.8 or newer, no packages.
"""
import html
import re
import sys
import urllib.request
from pathlib import Path

SOURCES = Path(__file__).resolve().parents[1] / "docs" / "sources.md"
AGENT = "Mozilla/5.0 (X11; Linux x86_64) vpn-comparison-source-check"
SAME = {0x2018: "'", 0x2019: "'", 0x201C: '"', 0x201D: '"', 0x00A0: " ", 0x2011: "-", 0x2013: "-", 0x2014: "-",
        0x2060: None, 0x200B: None, 0x00AD: None, 0x00AE: None}


def clean(text):
    return re.sub(r"\s+", " ", html.unescape(text).translate(SAME)).strip()


def rows():
    """id, address and quoted sentences of every row of the tables in docs/sources.md."""
    for line in SOURCES.read_text(encoding="utf-8").splitlines():
        found = re.match(r'\|\s*<a name="(\w+)"></a>', line)
        if found:
            address = re.search(r"\]\((https://[^)\s]+)\)", line).group(1)
            yield found.group(1).upper(), address, re.findall("“([^”]+)”", line)


def strays():
    """Sentences the guide puts in quotation marks that are not on the sources page: (file, sentence)."""
    known = [clean(q).replace(" ", "") for _, _, said in rows() for q in said]
    root = SOURCES.parents[1]
    for file in [root / "README.md", *sorted((root / "docs").glob("*.md"))]:
        if file != SOURCES:
            for q in re.findall("“([^”]+)”", file.read_text(encoding="utf-8")):
                if not any(clean(q).replace(" ", "") in k for k in known):
                    yield file.name, q


def page(address):
    """The words of a page. A file on GitHub is read as the file itself, not as GitHub's page around it."""
    raw = re.sub(r"^https://github\.com/([^/]+/[^/]+)/blob/", r"https://raw.githubusercontent.com/\1/", address)
    request = urllib.request.Request(raw, headers={"User-Agent": AGENT, "Accept-Language": "en-US,en"})
    with urllib.request.urlopen(request, timeout=45) as answer:
        text = answer.read().decode("utf-8", "replace")
    if raw == address:
        text = re.sub(r"(?is)<(script|style|noscript)\b.*?</\1>", " ", text)
        text = re.sub(r"(?s)<[^>]+>", " ", text)
    return clean(text)


def main():
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    near = "--near" in sys.argv
    only = {a.upper() for a in sys.argv[1:] if not a.startswith("--")}
    pages = quotes = failed = 0
    for file, q in strays():                               # first the guide against its own sources page
        failed += 1
        print(f"FAIL  {file} quotes a sentence that is not in docs/sources.md: {q}")
    for name, address, said in rows():
        if only and name not in only:
            continue
        pages += 1
        try:
            text = page(address)
        except Exception as problem:
            failed += 1
            print(f"FAIL  {name:<4} {address}\n      {problem!r}"[:300])
            continue
        joined = text.replace(" ", "")                     # a link inside a sentence leaves stray spaces: compare without any
        missing = [q for q in said if clean(q).replace(" ", "") not in joined]
        quotes += len(said)
        failed += len(missing)
        print(f"{'FAIL' if missing else 'ok':<5} {name:<4} {len(said) - len(missing)} of {len(said)} quotes  {address}")
        for q in missing:
            print(f"      not on the page: {q}")
            start = text.find(" ".join(clean(q).split()[:3]))
            if near and start >= 0:
                print(f"      the page says:   {text[start:start + len(q) + 80]}")
    print(f"\n{pages} pages, {quotes} quotes, {failed} problems")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
