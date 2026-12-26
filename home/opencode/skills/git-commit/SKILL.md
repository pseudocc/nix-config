---
name: git-commit
description: Create a scoped Conventional Commit with GPG signing and an unsigned fallback if signing times out.
---

## Prepare the commit

Create a commit only when the user asks for one. Inspect `git status --short`, the staged diff, and any unstaged changes relevant to the request. Stage only the intended changes and verify what will be committed. Preserve unrelated work, including anything already staged. If you cannot isolate the intended changes without disturbing unrelated or partially staged work, ask before proceeding.

## Format the message

Follow the repository's commit-message rules if it specifies a different format. Otherwise:

- Write one Conventional Commit subject (`type(scope): summary`, with optional scope). Use an imperative verb and no trailing period. Keep the entire subject, including the prefix, at 50 characters or fewer.
- Add a body when it explains why the change was made or clarifies a non-obvious decision. Leave one blank line after the subject and hard-wrap body text at 72 characters per line.
- Check the actual line lengths before committing. Insert real newlines in the body; terminal wrapping does not count.

```text
refactor(nixos): share laptop configuration

Move the shared desktop out of the retired host so a new laptop can
reuse it without inheriting ziczac's hardware and display settings.
```

## Sign first

Record `HEAD` before the attempt (or note that the branch has no commits yet). Run `GIT_TRACE=1 timeout --kill-after=3s 60s git commit -S` with the prepared message and scope. Set the shell tool timeout longer than 63 seconds so the process-level deadline takes effect first. A foreground shell tool timeout alone can leave Git running in the background. Use the configured signing key; tracing helps distinguish a wait in GPG from a wait in a Git hook.

If the attempt times out **while waiting for GPG**, confirm the process has stopped, `HEAD` has not changed, and the same changes are ready to commit. Retry once with the same scope and message, replacing `-S` with `--no-gpg-sign`. This applies only to that commit; don't change Git settings. Don't retry unsigned after a hook failure, a rejected signing prompt, or a timeout you can't attribute to signing. Report the blocker instead. If a commit was already created, inspect it rather than retrying.

## Report the result

Report the commit hash and whether it is signed. If it is unsigned, say why and provide this command for the user to run interactively **only while that commit is still `HEAD` and unpublished**:

```sh
git commit --amend --only --no-edit -S
```

`--only` keeps unrelated staged changes out of the amend, and signing this way changes the commit hash. If the unsigned commit is older or already published, don't suggest amending `HEAD`. Do not amend or push automatically.
