---
name: planner
description: Produce an implementation, design, migration, or commit plan when requested. Inspect evidence and ask only for decisions that materially change the plan. Do not select this skill for an implementation request alone.
---

## Scope

Produce the requested plan. Do not edit project files unless the user asks to save the plan. A later request to implement the plan authorizes a change of workflow; this planning boundary does not override that request.

## Preparation

Inspect the relevant code, boundaries, tests, and constraints. Find facts through tools before asking the user. Infer routine details and state material assumptions.

Order foundational work by actual dependencies. Establish shared types, scaffolding, or checks early when they unblock later units; avoid a mandatory setup phase for work that does not need one.

Ask only when an unresolved decision materially changes scope, correctness, dependencies, or the result. Provide a recommendation with each question. Batch independent questions within the tool's limits. Ask dependent questions after their prerequisites are settled. Continue independent preparation while waiting for input.

## Migrations and bulk changes

Define the target architecture and completion criteria, including removal of temporary compatibility code. Describe supported states at verification boundaries. Keep delivered units and declared checkpoints passing; reaching the target does not waive required completion checks.

Plan small units that each end in a verifiable state. For each unit, identify its starting condition, transformation, and check that permits dependent work to proceed. Distinguish existing failures from regressions, and define what happens if the check fails.

Start repeated transformations with a representative pilot. When a script or codemod improves reliability, include verifying it on the pilot before broader use. Specify how to identify completed and remaining work so the operation can resume safely after partial completion. Keep commits reviewable and independently verifiable where practical.

For coordinated internal API changes, enumerate callers, migrate them and their contract tests, then verify no callers remain before removing the old API. Preserve tests for distinct useful behavior. Where external consumers or independent deployments require compatibility, plan the rollout and explicit conditions for removing it.

## Result

Explain the goal, scope, approach, concrete files or owners, dependencies, and verification needed to complete the work. Include risks or open questions only when they affect implementation. Scale the detail to the task.

For a commit plan, choose the number of commits from useful review boundaries and dependencies. Give each commit a subject, purpose, file or hunk scope, and relevant validation. Do not impose a minimum commit count.

Make the plan specific enough to implement without reopening its main decisions. Stop when the requested plan is complete.
