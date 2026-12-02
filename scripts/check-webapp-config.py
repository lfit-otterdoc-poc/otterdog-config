#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: 2026 The Linux Foundation
"""Fail when webapp-config.json does not match otterdog.jsonnet.

The webapp reads webapp-config.json, while people edit otterdog.jsonnet.
A stale copy would make the webapp act on a configuration nobody
reviewed, so this check renders the entry point and compares it byte for
byte with the committed copy.

On a mismatch it rewrites webapp-config.json with the rendered output,
prints the difference, and exits 1. Review and stage the rewritten file.
"""

import difflib
import sys
from pathlib import Path

# basedpyright type-checks this against its bundled stubs. Installing the
# package in that hook would push its environment past pre-commit.ci's
# size limit, so only the missing-source report is silenced.
import _jsonnet  # pyright: ignore[reportMissingModuleSource]

SOURCE = Path("otterdog.jsonnet")
TARGET = Path("webapp-config.json")


def main() -> int:
    """Render the entry point and compare it with the committed copy."""
    expected = _jsonnet.evaluate_file(str(SOURCE))
    actual = TARGET.read_text(encoding="utf-8") if TARGET.exists() else ""

    if actual == expected:
        return 0

    _ = sys.stdout.writelines(
        difflib.unified_diff(
            actual.splitlines(keepends=True),
            expected.splitlines(keepends=True),
            fromfile=f"{TARGET} (committed)",
            tofile=f"{TARGET} (rendered from {SOURCE})",
        )
    )
    _ = TARGET.write_text(expected, encoding="utf-8")
    print(f"\n{TARGET} was out of date and has been regenerated.")
    print("Review the change above, then stage the file.")
    return 1


if __name__ == "__main__":
    sys.exit(main())
