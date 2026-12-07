// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 The Linux Foundation
//
// LF branch rules applied to the default branch of every repo in an org.
// Mirrors the "Base Protections" org ruleset of lfreleng-actions.
//
// lf-defaults.libsonnet puts this ruleset on every organization.

local upstream = import 'otterdog-defaults.libsonnet';

upstream.newOrgRuleset('LF Base Protections') {
  include_repo_names: ['~ALL'],
  exclude_repo_names: [],
  include_refs: ['~DEFAULT_BRANCH'],

  // Nobody deletes or force-pushes the default branch. Creating it is
  // allowed, or the first push to a new repo would be blocked: with no
  // bypass actors, GitHub lets nobody create a restricted branch.
  allows_creations: true,
  allows_deletions: false,
  allows_force_pushes: false,
  requires_commit_signatures: true,

  // Changes land through a pull request.
  required_pull_request: upstream.newPullRequest() {
    required_approving_review_count: 1,
    // A new push after approval needs a fresh approval.
    dismisses_stale_reviews: true,
    requires_last_push_approval: true,
    // Every review comment thread must be resolved before merge.
    requires_review_thread_resolution: true,
  },

  // The DCO sign-off check (GitHub App "dco") must pass.
  required_status_checks: upstream.newStatusChecks() {
    // Let repos and branches be created even though no check ran yet.
    do_not_enforce_on_create: true,
    status_checks: ['dco:DCO'],
  },
}
