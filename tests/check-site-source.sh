#!/usr/bin/env bash
#
# Checks that a site links to the files it was built from.
#
# A site's first URL segment is usually the name of its repository. The user
# guide is the exception: /user/ is built from `user/` in the `liara`
# repository, which its `source` in modules-registry.json says. Anything that
# still takes the segment for a repository links to liara-engine/user, which
# does not exist, and a dead link fails no build.
#
# The fixtures are built twice, side by side: as the user guide, and as
# themselves, since the links of an ordinary site go through the same code.
#
# Usage: check-site-source.sh <builder-image>

set -Eeuo pipefail

image="${1:?usage: check-site-source.sh <builder-image>}"
here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

failures=0
fail() { printf 'error: %s\n' "$*" >&2; failures=$((failures + 1)); }

build() { # site
    local dir="$work/$1"
    mkdir -p "$dir/out"
    docker run --rm \
        -u "$(id -u):$(id -g)" \
        -v "$dir/src:/src" \
        -v "$dir/out:/out" \
        -e "LIARA_DOCS_REPO=$1" \
        -e LIARA_DOCS_VERSION=dev \
        -e LIARA_DOCS_SITE=https://docs.invalid \
        -e LIARA_ASSETS_PREFIX=/_cas/ \
        "$image" --output /out/site --skip-api > "$dir/log" 2>&1
}

links() { # site, page, url
    grep -qF "href=\"$3\"" "$work/$1/out/site/$2" || fail "$1: $2 does not link to $3"
}

for site in user docs-shared; do
    mkdir -p "$work/$site"
    cp -r "$here/fixtures" "$work/$site/src"
    printf '# A readme\n\nPublished under About.\n' > "$work/$site/src/README.md"
done

python3 - "$work/user/src/manifest.json" <<'PY'
import json
import sys

manifest = json.load(open(sys.argv[1], encoding="utf-8"))
manifest["kind"] = "guide"
manifest["metadata"].update(name="User guide", repo="user")
json.dump(manifest, open(sys.argv[1], "w", encoding="utf-8"))
PY

build user & user=$!
build docs-shared & own=$!
wait "$user" || { cat "$work/user/log" >&2; fail "the guide does not build"; exit 1; }
wait "$own" || { cat "$work/docs-shared/log" >&2; fail "the fixtures do not build"; exit 1; }

github=https://github.com/liara-engine

links user guides/prose/index.html "$github/liara/edit/main/user/docs/prose.mdx"
links user about/readme/index.html "$github/liara/edit/main/user/README.md"
links docs-shared guides/prose/index.html "$github/docs-shared/edit/main/docs/prose.mdx"
links docs-shared guides/index.html "$github/docs-shared/edit/main/docs/index.mdx"
links docs-shared about/readme/index.html "$github/docs-shared/edit/main/README.md"
links docs-shared index.html "$github/docs-shared"

if grep -rlE "liara-engine/user([\"/]|$)" --include='*.html' "$work/user/out/site"; then
    fail "the pages above take the guide for a repository"
fi

landing="$work/user/out/site/index.html"
grep -qF 'Guide · dev' "$landing" || fail "the guide's landing page does not say what it is"
if grep -qF 'for this module' "$landing"; then fail "the guide's landing page calls it a module"; fi

[ "$failures" -eq 0 ] || exit 1
echo "a site links to the files it was built from, in a subdirectory or not"
