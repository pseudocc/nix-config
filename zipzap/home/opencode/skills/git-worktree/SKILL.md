---
name: git-worktree
description: Create and verify separate Git checkouts for concurrent branches or isolated work without disturbing an existing checkout.
---

## Choose the branch and base

Use the target repository's checkout as the tool working directory. Find its root, inspect `git status --short --untracked-files=all`, and list checkouts with `git worktree list --porcelain`. Preserve staged, unstaged, and untracked work. A new worktree starts with committed files only. If the task depends on local changes, ask which committed revision to use rather than stashing, committing, or copying those changes.

For new branches, resolve the agreed starting revision to a full commit SHA before creating any worktrees (`git rev-parse --verify HEAD` for the current tip). Use the same SHA for worktrees that will be integrated together. Use fresh branch names and absolute paths; for a temporary swarm, group checkout directories under `/tmp/opencode/swarm-<run-id>/` and use branches under `swarm/<run-id>/`. Check for collisions before creation. For an existing branch, use `git worktree add <directory> <branch>` only if it is not already checked out; otherwise use the existing checkout with the user's authorization.

## Create and verify

For a new branch, run `git worktree add -b <branch> <directory> <base-sha>` from the source checkout. In the new directory, verify `git rev-parse --show-toplevel`, `git branch --show-current`, `git rev-parse --verify HEAD`, and `git status --short --untracked-files=all`. Expect the intended root, branch, starting commit, and a clean checkout before starting work. If creation or verification fails, report what exists and stop before edits. Never force checkout or reuse a dirty directory.

For OpenCode workers, refresh the project's worktree list so it recognizes Git-created checkouts. Move only the intended idle child session into its worktree. Confirm the move, then have the child verify the checkout again before any edit. A shell command's `workdir` alone does not move the session's file tools.

## Keep branches recoverable

Report branch names, absolute directories, and the starting SHA so someone can resume. Leave dirty, conflicted, or unintegrated worktrees intact. Remove a worktree only when asked and after verifying it is clean and its work is preserved; use ordinary `git worktree remove`. Never force removal, delete a branch, or push as part of setup or routine cleanup.
