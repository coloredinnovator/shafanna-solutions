#!/usr/bin/env bash
# Proper-coder local audit for shafanna-solutions (static GitHub Pages site).
#
# Read-only. Validates index.html structure with the Python standard library,
# checks local links/assets/anchors (external URLs are not fetched), scans for
# secret patterns (file:line and pattern label only; values never printed), and
# checks README/LICENSE/.gitignore plus the Pages workflow.
#
# Exit status: non-zero if any FAIL. WARN items are recorded but do not fail.

set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

FAILS=0
WARNS=0
TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/shafanna-audit.XXXXXX") || exit 1
trap 'rm -rf "$TMP_DIR"' EXIT

pass() { printf '  PASS  %s\n' "$*"; }
warn() { printf '  WARN  %s\n' "$*"; WARNS=$((WARNS + 1)); }
fail() { printf '  FAIL  %s\n' "$*"; FAILS=$((FAILS + 1)); }

echo "== Proper-coder audit: shafanna-solutions =="

if [ ! -f index.html ]; then
  fail "index.html missing"
else
  echo "[1/4] HTML structural validation (python stdlib HTMLParser)"
  python3 >"$TMP_DIR/html.out" 2>&1 <<'PY'
import re
import sys
from collections import Counter
from html.parser import HTMLParser
from pathlib import Path


class Collector(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.ids = []
        self.imgs = []
        self.h1 = 0

    def handle_starttag(self, tag, attrs):
        values = dict(attrs)
        if "id" in values:
            self.ids.append(values["id"])
        if tag == "img":
            self.imgs.append(values)
        if tag == "h1":
            self.h1 += 1


html = Path("index.html").read_text(encoding="utf-8")
parser = Collector()
parser.feed(html)
parser.close()

checks = [
    ("doctype", html.lstrip().lower().startswith("<!doctype html>")),
    ("html-lang", re.search(r'<html[^>]*\blang="[A-Za-z-]+"', html) is not None),
    ("charset", re.search(r'<meta[^>]*charset="utf-8"', html, re.I) is not None),
    ("viewport", re.search(r'<meta[^>]*name="viewport"[^>]*content="[^"]+"', html, re.I) is not None),
    ("title", re.search(r"<title>\s*\S.*?</title>", html, re.S) is not None),
    (
        "meta-description",
        re.search(r'<meta[^>]*name="description"[^>]*content="[^"]+"', html, re.I) is not None,
    ),
    ("single-h1", parser.h1 == 1),
    ("unique-ids", not [i for i, n in Counter(parser.ids).items() if n > 1]),
    ("img-alt", all("alt" in img for img in parser.imgs)),
]
failed = [name for name, ok in checks if not ok]
passed = len(checks) - len(failed)
if failed:
    for name in failed:
        print(f"FAIL check: {name}")
    print(f"{passed}/{len(checks)} HTML structural checks passed; failed: {', '.join(failed)}")
    sys.exit(1)
print(f"index.html — {passed}/{len(checks)} structural checks passed ({', '.join(name for name, _ in checks)})")
PY
  html_rc=$?
  if [ "$html_rc" -eq 0 ]; then
    pass "HTML structure — $(tail -n 1 "$TMP_DIR/html.out")"
  else
    fail "HTML structure"
    sed 's/^/    /' "$TMP_DIR/html.out"
  fi

  echo "[2/4] Local links, assets, and anchors (external URLs not fetched)"
  python3 >"$TMP_DIR/links.out" 2>&1 <<'PY'
import re
import sys
from pathlib import Path

html = Path("index.html").read_text(encoding="utf-8")
ids = set(re.findall(r'\bid="([^"]+)"', html))
broken = []
local_targets = set()
external = set()

# href attributes
hrefs = re.findall(r'\bhref="([^"]+)"', html)
anchors = 0
for href in hrefs:
    if href.startswith("#"):
        anchors += 1
        fragment = href[1:]
        if fragment and fragment not in ids:
            broken.append(f"anchor {href} (no matching id)")
    elif href.startswith(("http://", "https://", "mailto:", "tel:")):
        external.add(href)
    else:
        local_targets.add(href.split("#", 1)[0].split("?", 1)[0])

# src attributes
imgs = 0
for src in re.findall(r'\bsrc="([^"]+)"', html):
    if src.startswith(("http://", "https://")):
        external.add(src)
    else:
        local_targets.add(src)

# srcset attributes
for srcset in re.findall(r'\bsrcset="([^"]+)"', html):
    for candidate in srcset.split(","):
        url = candidate.strip().split(" ")[0]
        if url:
            imgs += 1
            if url.startswith(("http://", "https://")):
                external.add(url)
            else:
                local_targets.add(url)

# The Pages workflow publishes only index.html + assets/, so every local
# reference must resolve inside assets/.
for target in sorted(local_targets):
    path = target.lstrip("/")
    if not path:
        continue
    if not Path(path).is_file():
        broken.append(f"missing local target {target}")
    elif not path.startswith("assets/"):
        broken.append(f"local target outside the Pages artifact: {target}")

for item in broken:
    print(f"broken: {item}")
if broken:
    print(f"{len(broken)} broken local reference(s)")
    sys.exit(1)
print(
    f"{len(hrefs)} hrefs ({anchors} anchors, {len(external)} external, {len(local_targets)} local); "
    f"{imgs} srcset entries; 0 broken local references; all local targets resolve under assets/"
)
PY
  links_rc=$?
  if [ "$links_rc" -eq 0 ]; then
    pass "links/assets — $(tail -n 1 "$TMP_DIR/links.out")"
  else
    fail "links/assets"
    sed 's/^/    /' "$TMP_DIR/links.out"
  fi
fi

echo "[3/4] Secret scan (file:line and pattern label only; values never printed)"
python3 >"$TMP_DIR/secret.out" 2>&1 <<'PY'
import re
import subprocess
import sys
from pathlib import Path

raw = subprocess.run(["git", "ls-files", "-z"], capture_output=True, check=True).stdout
files = [f for f in raw.decode("utf-8", "replace").split("\0") if f and Path(f).is_file()]

HIGH = (
    ("sk-live-", re.compile(r"sk-live-[A-Za-z0-9_-]{8,}")),
    ("AKIA", re.compile(r"AKIA[0-9A-Z]{16}")),
    ("private-key", re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH |DSA )?PRIVATE KEY-----")),
)
ASSIGN = re.compile(r"""(api_key|password)\s*=\s*([^\s&"',;)}<>]+)""")
PLACEHOLDER = re.compile(r"^(?:example|changeme|placeholder|your_|xxx|<|\$\{|\{\{)", re.I)

findings = []
review = []
scanned = 0
for f in files:
    try:
        data = Path(f).read_bytes()
    except OSError:
        continue
    if b"\x00" in data[:8192] or len(data) > 3_000_000:
        continue
    scanned += 1
    text = data.decode("utf-8", "replace")
    for lineno, line in enumerate(text.splitlines(), 1):
        for label, rx in HIGH:
            if rx.search(line):
                findings.append((f, lineno, label))
        for match in ASSIGN.finditer(line):
            key, value = match.group(1), match.group(2)
            literal_like = (
                len(value) >= 16
                and re.fullmatch(r"[A-Za-z0-9_.\-]+", value) is not None
                and re.search(r"[A-Za-z]", value) is not None
                and re.search(r"\d", value) is not None
                and PLACEHOLDER.match(value) is None
            )
            if literal_like:
                findings.append((f, lineno, key))
            else:
                review.append((f, lineno, key))

for f, lineno, label in review:
    print(f"review {f}:{lineno} [{label}] (value not printed)")
for f, lineno, label in findings:
    print(f"FINDING {f}:{lineno} [{label}] (value not printed)")
print(
    f"secret scan: {scanned} tracked text files scanned; "
    f"{len(findings)} high-confidence finding(s); {len(review)} review-level match(es)"
)
sys.exit(1 if findings else 0)
PY
sec_rc=$?
if [ "$sec_rc" -eq 0 ]; then
  pass "secret scan — $(tail -n 1 "$TMP_DIR/secret.out")"
  sed '$d' "$TMP_DIR/secret.out" | sed 's/^/    /'
else
  fail "secret scan"
  sed 's/^/    /' "$TMP_DIR/secret.out"
fi

echo "[4/4] README / LICENSE / .gitignore / Pages workflow"
if [ -f README.md ]; then
  pass "README.md present ($(wc -l < README.md | tr -d ' ') lines)"
else
  fail "README.md missing"
fi
if [ -f LICENSE ] || [ -f LICENSE.md ] || [ -f COPYING ]; then
  pass "LICENSE present"
else
  warn "LICENSE missing — choosing a license is a founder/legal decision (owed item; not a CI gate)"
fi
ignored_tracked=$(git ls-files -ci --exclude-standard)
if [ -z "$ignored_tracked" ]; then
  pass ".gitignore — no tracked files are ignored"
else
  warn ".gitignore ignores $(printf '%s\n' "$ignored_tracked" | wc -l | tr -d ' ') tracked file(s): $(printf '%s' "$ignored_tracked" | tr '\n' ' ')"
fi
if [ -f .github/workflows/pages.yml ] && grep -q 'upload-pages-artifact' .github/workflows/pages.yml && grep -q 'deploy-pages' .github/workflows/pages.yml; then
  pass "Pages workflow present (.github/workflows/pages.yml builds _site and deploys with deploy-pages)"
else
  warn "Pages workflow missing or incomplete (.github/workflows/pages.yml)"
fi
if [ -f docs/site-refreshed/ABOUT_REFRESHED_2026-12-20.md ] && grep -qi 'nonprofit' index.html README.md; then
  warn "README.md/index.html still carry pre-refresh nonprofit/services copy while docs/site-refreshed/ holds 2026-12-20 refreshed drafts (owed content PR; not auto-rewritten)"
else
  pass "README/index copy consistent with refreshed drafts"
fi

echo "== Summary =="
echo "  FAIL: $FAILS  WARN: $WARNS"
if [ "$FAILS" -eq 0 ]; then
  echo "  RESULT: PASS ($WARNS warning(s))"
  exit 0
fi
echo "  RESULT: FAIL"
exit 1
