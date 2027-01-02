#!/usr/bin/env bash
#
# Checks that the sidebar names a directory of the guide the way a reader would.
#
# Starlight labels a generated group with the name of its directory, so
# `getting-started/` shows up as "getting-started". The group takes the title
# of the directory's index page instead, or the name in plain words when there
# is no such page.
#
# Usage: check-sidebar.sh <builder-image>

set -Eeuo pipefail

image="${1:?usage: check-sidebar.sh <builder-image>}"
here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

mkdir -p "$work/out"
cp -r "$here/fixtures" "$work/src"

page() { # path, title
    mkdir -p "$work/src/docs/$(dirname "$1")"
    printf -- '---\ntitle: %s\ndescription: A page.\n---\n\nText.\n' "$2" > "$work/src/docs/$1"
}
page getting-started/first-page.md "First page"
page getting-started/next-steps/second-page.md "Second page"
page adr/index.md "Decision records"
page adr/0001-a-record.md "A record"

docker run --rm \
    -u "$(id -u):$(id -g)" \
    -v "$work/src:/src" \
    -v "$work/out:/out" \
    -e LIARA_DOCS_REPO=docs-shared \
    -e LIARA_DOCS_VERSION=dev \
    -e LIARA_DOCS_SITE=https://docs.invalid \
    -e LIARA_ASSETS_PREFIX=/_cas/ \
    "$image" --output /out/site --skip-api > "$work/log" 2>&1 \
    || { cat "$work/log" >&2; echo "error: the fixtures do not build" >&2; exit 1; }

# Every page renders the sidebar again, so more than one is read.
python3 - "$work/out/site/guides" <<'PY'
import re
import sys
from pathlib import Path

wanted = ["Decision records", "Getting started", "Next steps"]
failed = False
for page in ("prose", "adr/0001-a-record", "getting-started/next-steps/second-page"):
    html = (Path(sys.argv[1]) / page / "index.html").read_text(encoding="utf-8")
    summaries = re.findall(r"<summary\b.*?</summary>", html, re.S)
    labels = {" ".join(re.sub(r"<[^>]+>", " ", summary).split()) for summary in summaries}
    for label in wanted:
        if label not in labels:
            print(f"error: {page}: no group named {label!r} among {sorted(labels)}", file=sys.stderr)
            failed = True
sys.exit(failed)
PY
echo "the sidebar names its groups after their index page, or in plain words"
