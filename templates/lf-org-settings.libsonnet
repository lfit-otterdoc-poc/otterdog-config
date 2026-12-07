// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 The Linux Foundation
//
// LF organization settings. lf-defaults.libsonnet merges this object into
// the settings of every organization.

local actions = import 'lf-actions.libsonnet';

{
  // All LF organizations sit in the LF enterprise account.
  plan: 'enterprise',

  // 1. Every member must have two-factor auth.
  two_factor_requirement: true,

  // 2. Members can read every repo unless given more.
  default_repository_permission: 'read',

  // 3. Only org owners create repos. Members cannot fork private ones.
  members_can_create_public_repositories: false,
  members_can_create_private_repositories: false,
  members_can_fork_private_repositories: false,

  // 4. Commits made in the GitHub web UI carry a DCO sign-off.
  web_commit_signoff_required: true,

  // 7. New repos start on `main`.
  default_branch_name: 'main',

  // 9. GitHub Actions limits.
  workflows+: actions,
}
