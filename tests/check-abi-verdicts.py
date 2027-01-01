#!/usr/bin/env python3
"""Checks that the navigation index carries its ABI compatibility verdicts.

build-registry-index.py only warns when it finds no ABI module to judge the
others against, because an index without verdicts is still a correct index. So
losing them breaks nothing visible, and this check is what notices.

It runs against the real modules-registry.json, on a small site made up here.
The oracle is a stand-in: the rule belongs to liara-interfaces, and only the
pairs it is asked about, and their order, are this repository's business.

Usage: check-abi-verdicts.py
"""

import json
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Answers with the pair it was given, so a swapped argument shows.
ORACLE = """#!/usr/bin/env python3
import sys
for line in sys.stdin:
    provided, required = line.split()
    print(provided, required, f"{provided}>{required}")
"""

MANIFESTS = {
    "liara-interfaces": {
        "manifest_version": 2, "kind": "contract", "metadata": {"latest": "0.2.0"},
        "versions": {"dev": {}, "0.1.0": {}, "0.2.0": {}},
    },
    "liara-core": {
        "manifest_version": 2, "kind": "module", "metadata": {"latest": "0.3.0"},
        "versions": {"dev": "dev", "0.3.0": "0.2.0"},
    },
    # As a tag cut before the v2 schema would have left it.
    "liara-renderer": {
        "metadata": {"latest": "0.1.0"},
        "versions": {"0.1.0": {"abi_compatibility": ["0.1.0"]}},
    },
    "liara": {
        "manifest_version": 2, "kind": "infrastructure", "metadata": {"latest": "0.2.0"},
        "versions": {"0.2.0": {}},
    },
}

EXPECTED = {
    ("liara-interfaces", "0.2.0"): None,
    ("liara-core", "0.3.0"): {"0.1.0": ["0.2.0>0.1.0"], "0.2.0": ["0.2.0>0.2.0"]},
    ("liara-renderer", "0.1.0"): {"0.1.0": ["0.1.0>0.1.0"], "0.2.0": ["0.1.0>0.2.0"]},
    ("liara", "0.2.0"): None,
}


def main() -> int:
    with tempfile.TemporaryDirectory() as work:
        site = Path(work) / "site"
        for repo, manifest in MANIFESTS.items():
            (site / repo).mkdir(parents=True)
            (site / repo / "manifest.json").write_text(json.dumps(manifest), encoding="utf-8")

        oracle = Path(work) / "oracle"
        oracle.write_text(ORACLE, encoding="utf-8")
        oracle.chmod(0o755)

        subprocess.run(
            [sys.executable, str(ROOT / "tools/build-registry-index.py"), str(site),
             "--registry", str(ROOT / "modules-registry.json"), "--abi-oracle", str(oracle)],
            check=True)
        index = json.loads((site / "registry-index.json").read_text(encoding="utf-8"))

    modules = {module["repo"]: module for module in index["modules"]}
    failures = 0
    for (repo, version), expected in EXPECTED.items():
        found = modules[repo]["versions"][version].get("compat")
        if found != expected:
            print(f"error: {repo} {version} has verdicts {found}, expected {expected}", file=sys.stderr)
            failures += 1

    if failures == 0:
        print("the index carries the ABI verdicts of every module that targets the ABI")
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
