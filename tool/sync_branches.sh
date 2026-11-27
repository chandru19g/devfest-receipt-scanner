#!/usr/bin/env bash
# Rebuilds the branch chain after you change an earlier branch.
#
#   start -> step-1 -> step-2 -> step-3 -> step-4 -> final
#
# Each branch is its own commit(s) on top of the previous branch. Commit your
# fix on the earliest branch it belongs to (often `start`, e.g. for docs), or
# amend that branch's commit, then run this script to replay every later
# branch on top of it.
#
#   tool/sync_branches.sh           # rebase the chain
#   tool/sync_branches.sh --check   # ...then analyze + test every branch,
#                                   # and check CODELAB.md matches them
#   tool/sync_branches.sh --push    # ...then force-push all branches
#
# If a rebase stops on a conflict: fix it, `git add` the files,
# `git rebase --continue`, then run this script again.
set -euo pipefail

# Bash reads a script while running it, and this one checks out other
# branches (which may have a different copy of this file). The { ... exit }
# block makes bash read everything first.
{

branches=(start step-1 step-2 step-3 step-4 final)
check=false
push=false
for arg in "$@"; do
  case "$arg" in
    --check) check=true ;;
    --push) push=true ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

cd "$(git rev-parse --show-toplevel)"
if [ -n "$(git status --porcelain)" ]; then
  echo "You have uncommitted changes. Commit or stash them first." >&2
  exit 1
fi
original=$(git rev-parse --abbrev-ref HEAD)

# Remember where every branch is now, before we move any of them.
# (Indexed array, so it works with the old bash that ships with macOS.)
before=()
for b in "${branches[@]}"; do
  before+=("$(git rev-parse "$b")")
done

for ((i = 1; i < ${#branches[@]}; i++)); do
  prev=${branches[i - 1]}
  cur=${branches[i]}
  if [ "$(git merge-base "$prev" "$cur")" = "$(git rev-parse "$prev")" ]; then
    echo "✓ $cur is already on top of $prev"
    continue
  fi
  echo "→ Replaying $cur on top of $prev"
  # Only this branch's own commits: the ones after the old $prev.
  old_prev=${before[i - 1]}
  if ! git merge-base --is-ancestor "$old_prev" "$cur"; then
    # $prev was amended before this script ran: ask its reflog where it was.
    old_prev=$(git merge-base --fork-point "$prev" "$cur")
  fi
  git rebase --onto "$prev" "$old_prev" "$cur"
done

if $check; then
  if [ ! -f lib/firebase_options.dart ]; then
    dart run tool/setup_demo.dart
  fi
  for b in "${branches[@]}"; do
    echo "── Checking $b"
    git checkout --quiet "$b"
    flutter analyze
    flutter test
  done
  echo "── Checking CODELAB.md against the step branches"
  dart run tool/check_codelab.dart
fi

git checkout --quiet "$original"

if $push; then
  git push --force-with-lease origin "${branches[@]}"
fi

echo "Done. Branch chain: ${branches[*]}"
exit
}
