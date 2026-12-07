#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: 2026 The Linux Foundation
"""Fail when the LF defaults template does not render.

Every managed organization builds on templates/lf-defaults.libsonnet. A
syntax error or a broken import there reaches an organization only when
Otterdog next evaluates its file, so this check renders a minimal
organization through the template and fails on any error.

It resolves imports the way Otterdog does after vendoring: the files of
templates/ sit beside each other.
"""

import sys
from pathlib import Path

# basedpyright type-checks this against its bundled stubs. Installing the
# package in that hook would push its environment past pre-commit.ci's
# size limit, so only the missing-source report is silenced.
import _jsonnet  # pyright: ignore[reportMissingModuleSource]

TEMPLATES = Path("templates")

# One organization with one repository exercises both newOrg and newRepo,
# and so every topic file the importer pulls in.
SNIPPET = """
local orgs = import 'lf-defaults.libsonnet';
orgs.newOrg('check', 'check-org') {
  _repositories+:: [orgs.newRepo('check-repo')],
}
"""


def main() -> int:
    """Render the sample organization and report any evaluation error."""
    try:
        _ = _jsonnet.evaluate_snippet(
            "check-templates.jsonnet",
            SNIPPET,
            jpathdir=[str(TEMPLATES)],
        )
    except RuntimeError as error:
        print(f"{TEMPLATES}/lf-defaults.libsonnet does not render:\n")
        print(error)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
