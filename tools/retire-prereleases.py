#!/usr/bin/env python3
"""
Liara Engine — retire the pre-releases a newly published version replaces.

Only one pre-release of a module is documented at a time (ADR 0020 in the
`liara` repository). Once a version is on the site, every alpha that precedes
it in SemVer order is retired, whether what replaced it is the next alpha or a
final version. 2.0.0-alpha.1 therefore also retires 1.1.0-alpha.2, whose final
version will never exist.

Retiring is make-tombstone.py's job, with the new version as the successor. It
has to be online already, so this runs after it has been placed.

Publishing `dev`, a preview, or a version older than the alpha that is online
retires nothing: rebuilding 1.0.0 leaves 2.0.0-alpha.3 alone.

Usage:
    retire-prereleases.py --site <site-dir> --repo NAME --version X.Y.Z[-alpha.N]
                          [--github-output PATH] [--dry-run]

`--github-output` receives `retired=<count>`, so that a workflow knows whether
there is anything to collect from the asset store.
"""

from __future__ import annotations

import argparse
import importlib.util
import sys
from pathlib import Path

from liara_versions import is_prerelease, parse, sort_versions


def load_make_tombstone():
    """make-tombstone.py, whose name `import` cannot spell."""
    path = Path(__file__).with_name("make-tombstone.py")
    spec = importlib.util.spec_from_file_location("make_tombstone", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def superseded(online: list[str], version: str) -> list[str]:
    """The pre-releases of `online` that `version` replaces."""
    published = parse(version)
    if published is None:
        return []
    return [label for label in sort_versions(online)
            if is_prerelease(label) and parse(label) < published]


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Retire the pre-releases a newly published version replaces.")
    parser.add_argument("--site", type=Path, required=True,
                        help="path to the deployed site/ directory")
    parser.add_argument("--repo", required=True, help="module repository name")
    parser.add_argument("--version", required=True, help="version just published")
    parser.add_argument("--github-output", type=Path, default=None,
                        help="file receiving `retired=<count>`")
    parser.add_argument("--dry-run", action="store_true",
                        help="report what would be retired, write nothing")
    args = parser.parse_args(argv)

    module_dir = args.site / args.repo
    if not (module_dir / args.version).is_dir():
        print(f"error: {args.repo} {args.version} is not deployed", file=sys.stderr)
        return 1

    tombstone = load_make_tombstone()
    retired = superseded(tombstone.available_versions(module_dir, exclude=args.version),
                         args.version)
    if not retired:
        print(f"{args.repo} {args.version} replaces no pre-release")

    for label in retired:
        options = ["--site", str(args.site), "--repo", args.repo, "--version", label,
                   "--successor", args.version, "--reason", f"Superseded by {args.version}."]
        if args.dry_run:
            options.append("--dry-run")
        status = tombstone.main(options)
        if status != 0:
            return status

    if args.github_output:
        with args.github_output.open("a", encoding="utf-8") as handle:
            handle.write(f"retired={len(retired)}\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
