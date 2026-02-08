#!/usr/bin/env bash
set -euo pipefail

project="."
hooks_csv="pre-commit,pre-push,commit-msg"
lint_cmd=""
test_cmd=""
msg_regex='^(feat|fix|docs|style|refactor|test|chore)(\([a-z0-9._-]+\))?: .+'
branch_regex='^(main|master|develop|feature/[a-z0-9._-]+|bugfix/[a-z0-9._-]+|hotfix/[a-z0-9._-]+)$'
force=0

usage() {
  cat <<'EOF'
Usage: run.sh [options]

Install git hooks in a target repository.

Options:
  --project PATH         Target repository path (default: .)
  --hooks CSV            Hooks to install (default: pre-commit,pre-push,commit-msg)
  --lint-cmd CMD         Lint command for pre-commit
  --test-cmd CMD         Test command for pre-commit and pre-push
  --msg-regex REGEX      Commit message regex
  --branch-regex REGEX   Branch naming regex checked in pre-push
  --force                Overwrite existing hooks
  --help                 Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project) project="$2"; shift 2 ;;
    --hooks) hooks_csv="$2"; shift 2 ;;
    --lint-cmd) lint_cmd="$2"; shift 2 ;;
    --test-cmd) test_cmd="$2"; shift 2 ;;
    --msg-regex) msg_regex="$2"; shift 2 ;;
    --branch-regex) branch_regex="$2"; shift 2 ;;
    --force) force=1; shift ;;
    --help) usage; exit 0 ;;
    *) echo "run.sh: unknown option: $1" >&2; usage >&2; exit 1 ;;
  esac
done

git_dir="$project/.git"
hooks_dir="$git_dir/hooks"

if [[ ! -d "$git_dir" ]]; then
  echo "run.sh: not a git repository: $project" >&2
  exit 1
fi

mkdir -p "$hooks_dir"
installed=()

escape_for_single_quotes() {
  printf "%s" "$1" | sed "s/'/'\"'\"'/g"
}

write_hook() {
  local hook_name="$1"
  local path="$hooks_dir/$hook_name"
  local body="$2"
  if [[ -f "$path" && "$force" -ne 1 ]]; then
    echo "run.sh: hook exists, skipping (use --force): $path"
    return 0
  fi
  printf '%s\n' "$body" > "$path"
  chmod +x "$path"
  installed+=("$hook_name")
}

lint_cmd_esc="$(escape_for_single_quotes "$lint_cmd")"
test_cmd_esc="$(escape_for_single_quotes "$test_cmd")"
msg_regex_esc="$(escape_for_single_quotes "$msg_regex")"
branch_regex_esc="$(escape_for_single_quotes "$branch_regex")"

for hook in ${hooks_csv//,/ }; do
  case "$hook" in
    pre-commit)
      write_hook "pre-commit" "#!/usr/bin/env bash
set -euo pipefail
LINT_CMD='$lint_cmd_esc'
TEST_CMD='$test_cmd_esc'

if [[ -n \"\$LINT_CMD\" ]]; then
  echo \"[pre-commit] running lint: \$LINT_CMD\"
  eval \"\$LINT_CMD\"
fi

if [[ -n \"\$TEST_CMD\" ]]; then
  echo \"[pre-commit] running tests: \$TEST_CMD\"
  eval \"\$TEST_CMD\"
fi
"
      ;;
    pre-push)
      write_hook "pre-push" "#!/usr/bin/env bash
set -euo pipefail
TEST_CMD='$test_cmd_esc'
BRANCH_REGEX='$branch_regex_esc'

branch=\$(git rev-parse --abbrev-ref HEAD)
if [[ \"\$branch\" != \"HEAD\" ]] && [[ ! \"\$branch\" =~ \$BRANCH_REGEX ]]; then
  echo \"[pre-push] branch '\$branch' does not match required pattern: \$BRANCH_REGEX\" >&2
  exit 1
fi

if [[ -n \"\$TEST_CMD\" ]]; then
  echo \"[pre-push] running tests: \$TEST_CMD\"
  eval \"\$TEST_CMD\"
fi
"
      ;;
    commit-msg)
      write_hook "commit-msg" "#!/usr/bin/env bash
set -euo pipefail
MSG_REGEX='$msg_regex_esc'
msg_file=\"\${1:-}\"

if [[ -z \"\$msg_file\" || ! -f \"\$msg_file\" ]]; then
  echo \"[commit-msg] missing commit message file argument\" >&2
  exit 1
fi

subject=\$(head -n 1 \"\$msg_file\")
if [[ ! \"\$subject\" =~ \$MSG_REGEX ]]; then
  echo \"[commit-msg] commit message failed policy: \$MSG_REGEX\" >&2
  echo \"[commit-msg] got: \$subject\" >&2
  exit 1
fi
"
      ;;
    "")
      ;;
    *)
      echo "run.sh: unsupported hook name: $hook" >&2
      exit 1
      ;;
  esac
done

echo "Installed hooks: ${installed[*]:-(none)}"
echo "Project: $project"
echo "Commit message regex: $msg_regex"
echo "Branch naming regex: $branch_regex"
