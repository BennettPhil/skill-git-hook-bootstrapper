# git-hook-bootstrapper

Install configurable git hooks (`pre-commit`, `pre-push`, `commit-msg`) for a project.

## Quick Start
```bash
./scripts/run.sh --project /path/to/repo \
  --lint-cmd "pnpm lint" \
  --test-cmd "pnpm test" \
  --msg-regex '^(feat|fix|docs|test|chore): .+' \
  --branch-regex '^(main|develop|feature/.+|bugfix/.+)$'
```

## Prerequisites
- A git repository with `.git/hooks`
- `bash`

## Notes
- Existing hooks are preserved unless you pass `--force`.
- Run `./scripts/run.sh --help` for full options.
