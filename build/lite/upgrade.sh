#!/usr/bin/env bash
# Moves the lite commits onto upstream's newest release (or the tag given),
# checks them and builds dist/magpie-lite-windows-x64.exe.
#
#   build/lite/upgrade.sh [tag]
#
# Upgrade only when build/lite/UPGRADING.md says the new release is worth
# it; with the current base's tag it builds on that base again.
#
# A conflict stops the rebase: resolve it, `git rebase --continue`, and run
# this again; it goes on from the checks. Push, then build/lite/release.sh
# publishes it as the fork's one release.
set -euo pipefail
export TZ=UTC # the rebased commits' dates
cd "$(dirname "$0")/../.."

git diff --quiet && git diff --cached --quiet || { echo "uncommitted changes" >&2; exit 1; }
git fetch upstream --tags
old=$(git describe --tags --abbrev=0 --match 'v[0-9]*' --exclude '*-*')
new=${1:-$(git tag -l 'v[0-9]*' --sort=-v:refname | grep -v -- - | head -1)}
if [ "$old" != "$new" ]; then
	echo "rebasing from $old onto $new"
	git rebase --onto "$new" "$old"
fi
# a commit made while resolving a conflict, outside this script, is put in
# UTC too
if git log --format='%ad%n%cd' --date=raw "$new..HEAD" | grep -qv ' +0000$'; then
	git rebase -q --force-rebase --exec 'git commit -q --amend --no-edit --date="$(git log -1 --format=%ad --date=format-local:%Y-%m-%dT%H:%M:%S+0000)"' "$new"
fi

go vet ./internal/claudetui ./internal/update ./internal/provider ./internal/library ./internal/gui ./internal/cli
GOOS=linux go vet ./internal/claudetui
go test ./internal/update ./internal/provider -run '^(TestOff|TestTrimmed)' -count=1
build/lite/package-windows.sh
