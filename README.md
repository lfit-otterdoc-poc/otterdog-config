<!--
SPDX-License-Identifier: Apache-2.0
SPDX-FileCopyrightText: 2026 The Linux Foundation
-->

# otterdog-config

Central [Otterdog](https://github.com/eclipse-csi/otterdog) configuration
for the Linux Foundation. Otterdog manages GitHub organization settings
as code: a plan on every pull request, an apply on merge.

This is the **central** repo. It lists which organizations Otterdog
manages and holds the LF-wide defaults. Each managed organization keeps
its own settings in a `.otterdog` repo inside that organization.

<!-- markdownlint-disable MD013 -->

| Path | Purpose |
| --- | --- |
| `otterdog.jsonnet` | Entry point. The list of managed organizations, the defaults template to use, and how the CLI finds credentials. |
| `webapp-config.json` | Generated copy of the entry point for the webapp. Do not edit by hand. |
| `templates/lf-defaults.libsonnet` | LF-wide defaults every organization file builds on. It wires together the `templates/lf-*.libsonnet` topic files: organization settings, repository defaults, the base ruleset and the Actions limits. |
| `templates/otterdog-*.libsonnet` | Upstream Otterdog defaults, copied unchanged (EPL-2.0). |

<!-- markdownlint-enable MD013 -->

The LF base ruleset requires both verified commit signatures and the
DCO sign-off check on default branches. Template changes take effect
when an organization adopts the new version and applies it.

## Handling legacy repository descriptions

The pinned Otterdog v1.4.0 template rejects repository descriptions over
350 characters, including descriptions that already exist unchanged on
GitHub. `fetch-config` generates the local `orgs/` directory and fills it
with vendored template files; Git ignores it. Do not patch that snapshot or
edit imported FDio configuration to work around this validation failure.

Keep an existing description unchanged unless its repository owner approves
the exact shorter replacement. After approval, make that intentional change
in the organization's `.otterdog` source configuration. Never truncate
descriptions automatically or apply a shortening without separate approval.
The validation fix belongs in Otterdog's authoritative source or a later
pinned release: unchanged over-limit live descriptions should warn, while
new or changed over-limit values should remain errors.

## Adding an organization

1. Create a `.otterdog` repo in the organization with
   `otterdog/<github-id>.jsonnet`.
2. Install the Otterdog GitHub App on the organization.
3. Add the organization to `organizations` in `otterdog.jsonnet` here.
4. Regenerate the webapp config and include it in the same PR.

## Updating the webapp config

The pinned webapp (1.6.1) downloads its configuration to a file without
an extension and reads it as JSON. Keep editing `otterdog.jsonnet`, then
render it from this directory:

```bash
jsonnet -o webapp-config.json otterdog.jsonnet
```

To check that the copy is current without changing it:

```bash
jsonnet otterdog.jsonnet | diff -u webapp-config.json -
```

The `webapp-config-current` pre-commit hook runs the same check on every
commit and on every pull request through pre-commit.ci. When the copy is
stale, the hook fails, regenerates the file, and prints the difference.
Review it, stage the file, and commit again.

The deployment reads `webapp-config.json` from `main`. Merge the generated
file before deploying the webapp values that reference it. This filename
keeps the CLI using `otterdog.jsonnet` as its editable entry point.

## Checks on pull requests

- **pre-commit.ci** runs the hooks in `.pre-commit-config.yaml`. They include
  `webapp-config-current` and `templates-render`, which fails when
  `templates/lf-defaults.libsonnet` does not render.
- **Linting** (`.github/workflows/linting.yaml`) runs the hooks pre-commit.ci
  cannot, those listed under `ci.skip`: `gha-workflow-linter` and `aislop`.
- **DCO** checks the sign-off on every commit.

## Using the CLI

```bash
export OTTERDOG_API_TOKEN="$(gh auth token)"
otterdog fetch-config <github-id>
otterdog plan --no-web-ui <github-id>
```

`fetch-config` pulls the organization's settings file from its
`.otterdog` repo into the local `orgs/` folder, which starts empty.
`--no-web-ui` limits the plan to settings GitHub exposes through its
API. Some settings live in GitHub's web UI and not in the API; planning
those also needs `OTTERDOG_USERNAME`, `OTTERDOG_PASSWORD` and
`OTTERDOG_TOTP_SEED`.

The token needs the scopes `repo`, `workflow`, `admin:org`,
`admin:org_hook` and `delete_repo`. `.gitignore` excludes `orgs/`.

## Status

Proof of concept. See `docs/` in the working folder for the setup log.
