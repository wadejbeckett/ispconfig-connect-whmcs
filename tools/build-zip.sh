#!/usr/bin/env bash
# Build the installable module from one revision, including its licence.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
ref=$(git rev-parse --verify HEAD)
module=servers/ispconfigconnect
version=$(git show "$ref:modules/$module/whmcs.json" |
    php -r 'echo json_decode(stream_get_contents(STDIN), true, 512, JSON_THROW_ON_ERROR)["version"];')
[[ $version =~ ^[0-9]+[.][0-9]+[.][0-9]+$ ]] || exit 1
out=${1:-build}
mkdir -p "$out"
zip="$out/ispconfigconnect-$version.zip"
[[ ! -e $zip ]] || { echo "$zip already exists. Choose another output directory." >&2; exit 1; }
tmp=$(mktemp -d "$out/.package.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
git archive --format=zip -o "$tmp/module.zip" "$ref:modules" "$module"
unzip -tq "$tmp/module.zip" >/dev/null
git show "$ref:LICENSE" | cmp - <(unzip -p "$tmp/module.zip" "$module/LICENSE")
mv "$tmp/module.zip" "$zip"
echo "$zip"
