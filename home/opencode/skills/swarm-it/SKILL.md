---
name: swarm-it
description: Run independent development rounds in parallel on request and integrate reviewed work on a local branch.
metadata:
  opencode/autoinvoke: false
---

## Split the work

Use this workflow only when the user explicitly invokes `@swarm-it`. Use the built-in `general` subagent for workers. Assign one independently checkable outcome, exact writable paths, and one focused check per worker. Sequence work that shares writable paths, needs an unsettled contract, or mutates the same test resources. Show the assignments and any prerequisite in the main conversation. Independent read-only rounds can run in parallel in the current checkout; if implementation cannot be split, explain why and use the normal sequential workflow.

## Start workers in verified checkouts

Before a writing swarm, load `git-worktree` and `git-commit`. Propose a committed base and a fresh non-`main` integration branch if the user hasn't named them. Get explicit approval for scoped worker commits and local integration in the same checkpoint. Create a separate branch and worktree for each writing worker and for integration, all from the agreed SHA. Keep the original checkout untouched.

Launch the writing workers with a setup-only brief: acknowledge the assignment and return idle without edits, checks, staging, or commits. Refresh project worktrees with OpenCode's worktree list tool, then move each idle child with its session move tool. In Code Mode, look up the tools under `opencode` if needed. Resume that same child only after the move succeeds. The writing brief must name the expected absolute root, branch, and base SHA. Require the worker to verify those and a clean worktree before editing, to use that directory for file and shell tools, and to stop on a mismatch. Never fall back to writing in the coordinator's checkout. Use background reports to track each worker and keep independent work moving while other workers run.

Relay the approved write scope, focused check, and explicit commit permission. Apply `git-commit` to the worker's scoped commit; give the worker the relevant signing instructions in the brief, since child sessions start with fresh context. Require the worker to recheck its named non-`main` branch before committing and report the commit SHA, changed paths, and actual check result. If validation is still running, treat it as pending. Stale results, failed checks, and unapproved edits cannot enter integration.

## Integrate once

Review each commit against the original scope and its check. In each worker checkout, verify that `HEAD` on the assigned branch is the reported commit, has the recorded base as its only parent, includes only the approved paths, and leaves no unreviewed changes. Use `git show --no-ext-diff --no-textconv --format=raw HEAD` to inspect the commit. Resolve scope changes with the user before accepting them. If a required outcome is missing an accepted commit, report that integration is pending and preserve the worker branches.

From the clean integration worktree, verify the expected non-`main` branch and starting SHA. Cherry-pick the accepted commits one at a time with `git cherry-pick -x <sha>`. Stop on a conflict or failure; abort only an in-progress cherry-pick started by this run, and preserve the worker branches for inspection. Move an idle worker to the integration checkout for a bounded, read-only round: verify the checkout and integration tip, review the combined diff against the approved scope, and run the focused combined check. Do not report success until that check finishes and passes.

Report the integration branch and path, included commits, check results, and any remaining worktrees or blockers. Keep the work local: no pushes, production deployments, or updates to `main`.
