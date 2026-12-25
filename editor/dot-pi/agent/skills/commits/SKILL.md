---
name: commits
description: Read uncommitted git changes, group them into minimal commits, and write non-interactive git add/commit commands to commits.sh.
disable-model-invocation: true
---

Inspect all uncommitted changes in the current repository (`git status`, `git diff`, and `git diff --cached`).

Group the changes into logical, single-purpose commits in dependency order:
1. Separate unrelated fixes, refactors, features, docs, and formatting/lockfile updates.
2. Use as few commits as possible; merge related changes instead of over-splitting.
3. Keep each commit scoped to one concern so it can be reviewed or reverted cleanly.
4. For mixed changes inside one file, prefer whole-file grouping first; only split hunks non-interactively by generating a patch file and staging with `git apply --cached`.
5. Don't use `-C` or `cd` and add a `rm commits.sh` at the end of the file.

Output:
- A brief 1-line summary of each planned commit.
- Save the exact `git add` / `git apply --cached` and `git commit` commands in order, using Conventional Commits (`feat:`, `fix:`, `refactor:`, `chore:`, `docs:`), into a bash file called `commits.sh`.
- Ensure `commits.sh` is strictly non-interactive: start with `#!/usr/bin/env bash` and `set -euo pipefail`, avoid interactive commands in general, use explicit paths, and pass commit messages via `-m`.

Do not execute git commands or run `commits.sh` unless explicitly asked.
