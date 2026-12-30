"""Liara Engine — what the site tools understand by a version.

A published version is `X.Y.Z`, or `X.Y.Z-alpha.N` for a pre-release (ADR 0020
in the `liara` repository). Everything else a version directory can be called,
`dev` and `pr-N`, is not one, and `parse` says so by returning None.

Imported by the scripts beside it, which run from a sparse checkout of this
directory: it must stay free of any dependency.
"""

from __future__ import annotations

import re

VERSION = re.compile(r"^(\d+)\.(\d+)\.(\d+)(?:-alpha\.([1-9]\d*))?$")


def parse(label: str) -> tuple[int, int, int, bool, int] | None:
    """A tuple that sorts in SemVer order: an alpha comes before its final version."""
    match = VERSION.match(label)
    if not match:
        return None
    major, minor, patch, alpha = match.groups()
    return int(major), int(minor), int(patch), alpha is None, int(alpha or 0)


def is_prerelease(label: str) -> bool:
    parsed = parse(label)
    return parsed is not None and not parsed[3]


def sort_versions(labels: list[str]) -> list[str]:
    """`dev` first, then newest version first — the pipeline's usual order."""
    def key(label: str):
        parsed = parse(label)
        if label == "dev":
            return (0,)
        if parsed:
            return (1, tuple(-int(part) for part in parsed))
        return (2, label)
    return sorted(labels, key=key)
