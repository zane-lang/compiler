#!/usr/bin/env bash
# attach-assets, with a `gh` that keeps a release in a directory. Nothing is
# published.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "${scratch:?}"' EXIT
mkdir -p "$scratch/bin" "$scratch/release" "$scratch/new"
export RELEASE="$scratch/release" UPLOADS="$scratch/uploads" DELETED="$scratch/deleted" FAILURES="$scratch/failures"
export GH_REPO=someone/shapes VERSION=v1.2 RETRY_SECONDS=0

cat > "$scratch/bin/gh" <<'SH'
#!/usr/bin/env bash
# The bash 3.2 of macOS goes on after a failed `[[`, so each needs its own exit.
set -euo pipefail
sum() { if command -v sha256sum > /dev/null; then sha256sum < "$1"; else shasum -a 256 < "$1"; fi | cut -d ' ' -f 1; }
if [[ "$1 $2" == 'api --method' ]]; then
    # The id of a file is its name here. A new name has to be free, as on GitHub.
    id=${4#"repos/$GH_REPO/releases/assets/"}
    case "$3" in
        DELETE) mv "$RELEASE/$id" "$DELETED" ;;
        PATCH)
            name=${7#name=}
            [[ -z "${NO_RENAME:-}" && ! -e "$RELEASE/$name" ]] || exit 1
            mv "$RELEASE/$id" "$RELEASE/$name" ;;
    esac
elif [[ "$1" == api ]]; then
    [[ "$2" == "repos/$GH_REPO/releases/tags/$VERSION" ]] || exit 1
    for file in "$RELEASE"/*; do
        if [[ -s "$file" ]]; then state=uploaded digest="sha256:$(sum "$file")"; else state=starter digest=; fi
        jq -n --arg name "${file##*/}" --arg digest "$digest" --arg state "$state" '{id: $name, name: $name, digest: $digest, state: $state}'
    done | jq -s '{assets: .}' | jq -r "$4"
else
    [[ "$1 $2 $3 $5" == "release upload $VERSION --clobber" ]] || exit 1
    echo "${4##*/}" >> "$UPLOADS"
    # Replacing a file deletes the old file before the upload can fail.
    rm -f "$RELEASE/${4##*/}"
    left=$(cat "$FAILURES")
    if [[ "$left" -gt 0 ]]; then echo $((left - 1)) > "$FAILURES"; exit 1; fi
    cp "$4" "$RELEASE/"
fi
SH
chmod +x "$scratch/bin/gh"
export PATH="$scratch/bin:$PATH"

attach() { : > "$UPLOADS"; : > "$DELETED"; echo "${1}" > "$FAILURES"; shift; "$BASH" "$root/.github/scripts/attach-assets" "$@" > "$scratch/output" 2>&1; }
fail() { echo "$*" >&2; cat "$scratch/output" >&2; exit 1; }
check() {
    if command -v sha256sum > /dev/null; then sums='sha256sum'; else sums='shasum -a 256'; fi
    (cd "$RELEASE" && $sums --check SHA256SUMS > /dev/null && test "$(wc -l < SHA256SUMS | tr -d ' ')" = "$1")
}

echo linux > "$RELEASE/tool-linux.tar.gz"
echo stale > "$RELEASE/SHA256SUMS"
echo mac > "$scratch/new/tool-macos.tar.gz"
new=$scratch/new/tool-macos.tar.gz
attach 0 "$new" || fail 'attaching failed'
check 2
# A second run uploads the checksums alone, and repairs a lost checksums file.
rm "$RELEASE/SHA256SUMS"
attach 2 "$new" || fail 'a second run failed'
test "$(sort -u "$UPLOADS")" = SHA256SUMS.new
check 2
test ! -e "$RELEASE/SHA256SUMS.new"
# The old checksums stay until the new checksums are uploaded.
if attach 9 "$new"; then fail 'a failed upload of the checksums passed'; fi
test ! -s "$DELETED"
check 2
# A re-run repairs a release whose new checksums could not be renamed.
if NO_RENAME=1 attach 0 "$new"; then fail 'a failed rename passed'; fi
grep -q 'has no SHA256SUMS. Re-run this job' "$scratch/output"
test ! -e "$RELEASE/SHA256SUMS"
attach 0 "$new" || fail 'a re-run did not restore the checksums'
check 2
test ! -e "$RELEASE/SHA256SUMS.new"
# A file that the release has already is never replaced by another.
echo other > "$new"
if attach 0 "$new"; then fail 'another file replaced a published one'; fi
grep -q 'already has another tool-macos.tar.gz' "$scratch/output"
test ! -s "$UPLOADS"
check 2
# An empty file that a failed upload left behind is replaced.
echo late > "$scratch/new/late"
: > "$RELEASE/late"
attach 0 "$scratch/new/late" || fail 'an unfinished upload stopped the next run'
check 3
echo more > "$scratch/new/more"
if attach 9 "$scratch/new/more"; then fail 'a failed upload passed'; fi
grep -q 'Cannot upload' "$scratch/output"
echo 'Release attachment tests passed'
