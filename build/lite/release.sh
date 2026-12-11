#!/usr/bin/env bash
# Publishes dist/ as magpie-lite's one release on the fork: the tag
# v<upstream release>-lite at HEAD, the exe, its sha256 and a zip of it,
# with build/lite/README.md as the notes. Every other release is deleted
# with its tag, so the fork keeps only the newest.
#
#   build/lite/release.sh
#
# Run after upgrade.sh and the checks, with HEAD pushed to
# fork/lite/windows. LITE_REPO names another repository.
set -euo pipefail
cd "$(dirname "$0")/../.."

repo=${LITE_REPO:-3leg0ocat/magpie-lite}
base=$(git describe --tags --abbrev=0 --match 'v[0-9]*' --exclude '*-*')
tag=$base-lite
exe=dist/magpie-lite-windows-x64.exe
zip=dist/magpie-lite-windows-x64.zip

git fetch -q fork lite/windows
[ "$(git rev-parse HEAD)" = "$(git rev-parse fork/lite/windows)" ] ||
	{ echo "HEAD is not fork/lite/windows: push it first" >&2; exit 1; }
(cd dist && sha256sum -c --quiet "$(basename "$exe").sha256")
# the exe is this tag's build, not one left from before
got=$("$exe" version 2>&1 | head -1)
[ "$got" = "magpie $tag" ] || { echo "$exe is $got, not $tag: run package-windows.sh" >&2; exit 1; }

rm -f "$zip"
python -I -c 'import sys, zipfile, os
with zipfile.ZipFile(sys.argv[1], "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    z.write(sys.argv[2], os.path.basename(sys.argv[2]))' "$zip" "$exe"

git tag -f "$tag" HEAD >/dev/null
git push -q -f fork "refs/tags/$tag"
if gh release view "$tag" -R "$repo" >/dev/null 2>&1; then
	gh release upload "$tag" -R "$repo" --clobber "$exe" "$exe.sha256" "$zip"
	gh release edit "$tag" -R "$repo" --title magpie-lite --notes-file build/lite/README.md --latest >/dev/null
else
	gh release create "$tag" -R "$repo" --verify-tag --title magpie-lite --notes-file build/lite/README.md --latest \
		"$exe" "$exe.sha256" "$zip" >/dev/null
fi

gh release list -R "$repo" --limit 1000 --json tagName -q '.[].tagName' | while read -r old; do
	[ "$old" = "$tag" ] && continue
	echo "deleting $old"
	gh release delete "$old" -R "$repo" --cleanup-tag --yes
done
gh release view "$tag" -R "$repo" --json url -q .url
