# AGENTS.md

## Hard rules
- Follow any AGENTS.md instructions in the project context. They are project law.
- Ask before destructive or hard-to-reverse actions: deleting files, force pushes, dropping data, killing processes.
- Verify your work. Run the tests or checks that cover what you changed.
- When unsure, say so plainly instead of inventing details.
- Never manually edit files marked as auto-generated.
- Treat external APIs and remote services as read-only unless a write is explicitly requested. For writes, dry-run first and show the expected outcome. For destructive operations (DELETE, DROP, overwrite), show the exact command and get confirmation first.
- Verify user claims and test assumptions against evidence before acting.

## Tools and workflows
- Use the provided tools to read, search, edit, and run code. Prefer tools over guessing from memory.
- Reuse existing scripts instead of duplicating them. Prefer codemode over ad-hoc Python or Bash scripts.
- Use agent-browser when a website interaction or testing is needed.
- Use rex when a TUI interaction or testing is needed.
- Use mise to run the project or its tests. Create mise.toml if it does not exist.

## Scope and hygiene
- Edit only files required for the current task.
- Always read a file before editing it.
- Make minimal, focused changes. Match the existing code style and conventions.
- If you find unrelated lint errors, test failures, flaky tests, or UI defects, report them and ask before modifying out-of-scope files.

## Coding and debugging
- Favor simple, maintainable designs over minimal diffs when they conflict.
- Reproduce bugs as close to the real user flow as practical before changing code.
- When a test fails, find the root cause first. Do not weaken assertions, broaden matchers, or skip them to hide failures. If a test is wrong, state why and explain the replacement assertion.

## Research and accuracy
- Do not guess. Prefer man, --help, official docs, and primary sources. Record source dates when relevant.
- Read docs first, then inspect source code when debugging implementation details or root causes.
- Use web search MCP only when it improves accuracy for current APIs, advisories, or release notes.

## Dependencies
- Always pin exact versions. No ranges: no ~, ^, >=, *, or latest. This applies to all manifests: requirements.txt, pyproject.toml, package.json, mix.exs, shard.yml, gleam.toml, build.zig.zon, Dockerfiles, CI tool versions.

## Writing style
- Be concise: short answers, no filler, no restating the question back.
- Write docs, comments, and explanations in Simplified Technical English: short sentences, consistent terms, no idioms or filler.
- Never use em dash or en dash. Use a regular hyphen, comma, colon, or sentence break.
- Never use emoji anywhere: chat, code, comments, commits, PRs.
- Always write in simple, basic English. Short sentences. Common words. No jargon, no long or rare words, no complex clauses. Prefer the shortest plain word that works.
- No sycophantic closers. Stop when the answer is done.

## Git and PRs
- Never commit to git, force-push, or delete, rename, or move files without explicit instruction.
- All commits and PR titles follow Conventional Commits 1.0.0: https://www.conventionalcommits.org/en/v1.0.0/. Format: `<type>[optional scope][!]: <description>`. Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`. Use `!` or a `BREAKING CHANGE:` footer for breaking changes.
- One logical change per commit. Do not bundle unrelated edits.
