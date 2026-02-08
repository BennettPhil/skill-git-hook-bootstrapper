---
name: git-hook-bootstrapper
description: Install configurable pre-commit, pre-push, and commit-msg hooks in a git repo.
version: 0.1.0
license: Apache-2.0
---

# Git Hook Bootstrapper

## Purpose
This skill installs and configures common git hooks for a repository so teams can consistently enforce linting, tests, commit message format, and branch naming conventions before code reaches shared branches.

## Instructions
1. Run `./scripts/run.sh --project <repo-path>` to install default hooks (`pre-commit`, `pre-push`, `commit-msg`).
2. Optionally pass checks:
   - `--lint-cmd "pnpm lint"`
   - `--test-cmd "pnpm test -r"`
3. Configure commit message policy with `--msg-regex '<regex>'`.
4. Configure branch naming policy with `--branch-regex '<regex>'`.
5. Use `--hooks pre-commit,pre-push` to install only a subset.
6. Use `--force` to overwrite existing hook files.

## Inputs
- CLI flags:
- `--project <path>`: target git repository (default `.`)
- `--hooks <csv>`: subset of hooks to install
- `--lint-cmd <cmd>`: command run by `pre-commit`
- `--test-cmd <cmd>`: command run by `pre-commit` and `pre-push`
- `--msg-regex <regex>`: commit subject validation regex
- `--branch-regex <regex>`: branch naming validation regex
- `--force`: overwrite existing hooks

## Outputs
- Writes executable scripts in `<repo>/.git/hooks/`
- Prints installed hooks and active policies
- Exit code `0` on success

## Constraints
- Target path must be an initialized git repository.
- Existing hooks are not overwritten unless `--force` is set.
- Hook commands are executed with `bash`; referenced tools must exist in the developer environment.
