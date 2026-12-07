// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 The Linux Foundation
//
// LF repository defaults. lf-defaults.libsonnet exports this function as
// `newRepo`, so every repo an organization declares starts from it.
//
// A repo created by hand in the GitHub UI gets none of these protections
// until it is declared in its organization file.

local upstream = import 'otterdog-defaults.libsonnet';
local actions = import 'lf-actions.libsonnet';

function(name) upstream.newRepo(name) {
  // 4. Web UI commits carry a DCO sign-off.
  web_commit_signoff_required: true,

  // 5. Dependabot alerts and automatic security update PRs.
  dependabot_alerts_enabled: true,
  dependabot_security_updates_enabled: true,

  // 6. Secret scanning, and block pushes that contain a secret.
  secret_scanning: 'enabled',
  secret_scanning_push_protection: 'enabled',

  // 7. Default branch.
  default_branch: 'main',

  // 3. Forking follows visibility. Public repos stay forkable; private
  // repos cannot be forked, matching the organization setting.
  // Jsonnet evaluates this against the repo's final `private` value, so
  // an org file only sets `private: true` and this follows.
  allow_forking: !self.private,

  // 9. Same GitHub Actions limits as the organization.
  workflows+: actions,
}
