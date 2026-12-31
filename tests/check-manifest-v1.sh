#!/usr/bin/env bash
#
# Checks that a v1 manifest can still be read, by the builder and by the
# navigation index.
#
# Nothing new may declare v1: liara-engine/.github refuses it on pull requests.
# But a tag cut before v2 keeps its manifest forever, and rebuild-version.yml
# reads it from the tag. No current repository exercises that path any more, so
# without this check a change could break it and nothing would say so.
#
# The manifest is not called manifest.json here, or that same pull request
# check would refuse this repository.
#
# Usage: check-manifest-v1.sh <builder-image>

set -Eeuo pipefail

image="${1:?usage: check-manifest-v1.sh <builder-image>}"
here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

fail() { printf 'error: %s\n' "$*" >&2; exit 1; }

# The fixtures again, as a module that never had a v2 manifest.
cp -r "$here/fixtures" "$work/src"
cp "$here/manifest-v1.json" "$work/src/manifest.json"
mkdir -p "$work/out"

docker run --rm \
    -u "$(id -u):$(id -g)" \
    -v "$work/src:/src" \
    -v "$work/out:/out" \
    -e LIARA_DOCS_REPO=docs-shared \
    -e LIARA_DOCS_VERSION=0.1.0 \
    -e LIARA_DOCS_SITE=https://docs.invalid \
    -e LIARA_ASSETS_PREFIX=/_cas/ \
    "$image" --output /out/site --skip-api

page="$work/out/site/index.html"
[ -f "$page" ] || fail "the builder produced no index.html from a v1 manifest"
grep -q 'Manifest V1 Fixture' "$page" || fail "the module's name is missing from its landing page"
grep -q '/docs-shared/dev/' "$page" || fail "the manifest's other version is missing from the landing page"

# The deployed site keeps the manifest it was built from, and the index reads it.
mkdir -p "$work/site/docs-shared/0.1.0"
cp "$work/out/site/manifest.json" "$work/site/docs-shared/manifest.json"
python3 "$here/../tools/build-registry-index.py" "$work/site" --registry "$here/../modules-registry.json"

python3 - "$work/site/registry-index.json" <<'PY'
import json
import sys

index = json.load(open(sys.argv[1], encoding="utf-8"))
module = next(entry for entry in index["modules"] if entry["repo"] == "docs-shared")
found = {label: entry["abi"] for label, entry in module["versions"].items()}
expected = {"dev": ["dev"], "0.1.0": ["0.2.0", "0.2.1"]}
if module["latest"] != "0.1.0" or found != expected:
    sys.exit(f"error: the index read latest {module['latest']!r} and ABI versions {found}, expected {expected}")
PY

echo "a v1 manifest still builds, and the index still reads it"
