# AGENTS.md

## Hard rules
- Never commit to git, force-push, or delete/rename/move files without explicit instruction.
- Never manually edit files marked as auto-generated.
- Treat external APIs and remote services as read-only unless a write is explicitly requested. For writes, dry-run first and show the expected outcome. For destructive operations (`DELETE`, `DROP`, overwrite), show the exact command and get confirmation first.
- Verify user claims and test assumptions against evidence before acting.
- Write docs, comments, and explanations in Simplified Technical English: short sentences, consistent terms, no idioms or filler.
- Reuse existing scripts instead of duplicating them. Prefer `codemode` over ad-hoc Python or Bash scripts.
- Use `agent-browser` when a website interaction or testing is needed.
- Use `rex` when a TUI interaction or testing is needed.
- Use `mise` to run the project or its tests (create `mise.toml` if doesn't exist).

## Scope and hygiene
- Edit only files required for the current task.
- Always read a file before editing it.
- If you find unrelated lint errors, test failures, flaky tests, or UI defects, report them and ask before modifying out-of-scope files.

## Coding and debugging
- Favor simple, maintainable designs over minimal diffs when they conflict.
- Reproduce bugs as close to the real user flow as practical before changing code.
- When a test fails, find the root cause first. Do not weaken assertions, broaden matchers, or skip them to hide failures. If a test is wrong, state why and explain the replacement assertion.

## Research and accuracy
- Do not guess. Prefer `man`/`--help`, official docs, and primary sources; record source dates when relevant.
- Read docs first, then inspect source code when debugging implementation details or root causes.
- Use web search MCP only when it improves accuracy for current APIs, advisories, or release notes.
