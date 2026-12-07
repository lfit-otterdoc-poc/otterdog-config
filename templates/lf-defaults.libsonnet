// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 The Linux Foundation
//
// LF-wide Otterdog defaults for lfit-otterdog.
//
// Every organization file starts from this file:
//
//   local orgs = import 'vendor/otterdog-config/templates/lf-defaults.libsonnet';
//   orgs.newOrg('my-project', 'my-github-org') { ... }
//
// It builds on the upstream Otterdog defaults (otterdog-defaults.libsonnet,
// EPL-2.0, copied unchanged from eclipse-csi/otterdog) and changes only
// what the Linux Foundation wants to be true in every organization.
// Those settings are written out in the topic files, even when upstream
// already agrees, so the LF policy is explicit:
//
//   lf-org-settings.libsonnet   organization settings
//   lf-repo-defaults.libsonnet  repository defaults (newRepo)
//   lf-base-ruleset.libsonnet   branch rules on every default branch
//   lf-actions.libsonnet        GitHub Actions limits, shared by both
//
// This file only wires them together and re-exports the upstream
// functions.
//
// Source of these defaults: the live settings of the lfreleng-actions,
// onap and FDio organizations, reviewed in the Otterdog POC. The
// strictest (lfreleng-actions) won.
//
// An organization can still override anything below in its own file.
// Repos mirrored from Gerrit need the pull-request rules off: add the
// repo name to `exclude_repo_names` of the base ruleset in the org file.
//
// Every repository must be declared in its organization file. The
// repository protections below (secret scanning, Dependabot) apply only
// to declared repos; a repo created by hand in the GitHub UI has none
// until it is added. `otterdog plan` lists such repos as extra and the
// webapp marks the organization out of sync, so the gap shows up fast,
// but closing it is a pull request to the org file.
//
// Reference for every key:
// https://otterdog.readthedocs.io/en/latest/reference/organization/

local upstream = import 'otterdog-defaults.libsonnet';

// The policy lives in topic files next to this one; this file wires them
// together. Otterdog vendors the whole templates/ folder, so the imports
// resolve beside each other.
local lfBaseRuleset = import 'lf-base-ruleset.libsonnet';
local lfOrgSettings = import 'lf-org-settings.libsonnet';
local lfNewRepo = import 'lf-repo-defaults.libsonnet';

// Organization defaults.
local newOrg(name, id=name) = upstream.newOrg(name, id) {
  settings+: lfOrgSettings,

  // 8. Base branch rules on every default branch.
  rulesets: [lfBaseRuleset],
};

// Repository defaults.
local newRepo = lfNewRepo;

// Re-export every upstream function, with the LF versions on top.
upstream {
  newOrg:: newOrg,
  newRepo:: newRepo,
  lfBaseRuleset:: lfBaseRuleset,
}
