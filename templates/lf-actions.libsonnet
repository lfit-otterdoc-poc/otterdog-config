// SPDX-License-Identifier: Apache-2.0
// SPDX-FileCopyrightText: 2026 The Linux Foundation
//
// GitHub Actions limits shared by the organization and by every repo.
// Workflow tokens get read access and can never approve a pull request;
// otherwise a compromised workflow could satisfy the one-review rule in
// lf-base-ruleset.libsonnet on its own.

{
  default_workflow_permissions: 'read',
  actions_can_approve_pull_request_reviews: false,
}
