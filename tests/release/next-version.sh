#!/usr/bin/env bash
# The tag that next-version works out, on a real git repository, with a `gh`
# that answers from it.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "${scratch:?}"' EXIT
mkdir -p "$scratch/bin" "$scratch/repo"
export RELEASES="$scratch/releases" FAIL_AT='' GH_REPO=someone/shapes DEFAULT_BRANCH=main
cat > "$scratch/bin/gh" <<'GH'
#!/usr/bin/env bash
set -euo pipefail
[[ -z "$FAIL_AT" || "$*" != *"$FAIL_AT"* ]] || { echo 'HTTP 500' >&2; exit 1; }
case "$*" in
    "api --paginate repos/$GH_REPO/git/matching-refs/tags/v --jq .[].ref") git for-each-ref --format='%(refname)' refs/tags/v\* ;;
    "api --paginate repos/$GH_REPO/releases?per_page=100 --jq .[] | select(.draft | not).tag_name") cat "$RELEASES" ;;
    "api repos/$GH_REPO/compare/"*" --jq .status")
        range=${2##*/}
        base=$(git rev-parse "${range%...*}^{commit}") head=${range#*...}
        if [[ "$base" == "$head" ]]; then echo identical
        elif git merge-base --is-ancestor "$base" "$head"; then echo ahead
        elif git merge-base --is-ancestor "$head" "$base"; then echo behind
        else echo diverged; fi ;;
    *) echo "unexpected gh $*" >&2; exit 9 ;;
esac
GH
chmod +x "$scratch/bin/gh"
export PATH="$scratch/bin:$PATH" GIT_CONFIG_GLOBAL="$scratch/gitconfig" GIT_CONFIG_NOSYSTEM=1
git config --global user.name Test
git config --global user.email test@example.invalid
cd "$scratch/repo"
git init --quiet --initial-branch main
# Each message differs, since equal commits of one second are one commit.
count=0
commit() { count=$((count + 1)); git commit --quiet --allow-empty -m "source $count"; }
release() { git tag "$1"; echo "$1" >> "$RELEASES"; }
commit
: > "$RELEASES"

run() { # branch, bump, confirmation
    GITHUB_REF=refs/heads/$1 GITHUB_SHA=$(git rev-parse HEAD) BUMP=$2 CONFIRM=${3:-} \
        "$BASH" "$root/.github/scripts/next-version" > "$scratch/output" 2> "$scratch/errors"
}
gives() { # version, arguments of run
    local want=$1; shift
    run "$@" || { echo "$* failed" >&2; cat "$scratch/errors" >&2; exit 1; }
    [[ "$(cat "$scratch/output")" == "$want" ]] || { echo "$* gave $(cat "$scratch/output"), not $want" >&2; exit 1; }
}
refuses() { # message, arguments of run
    local message=$1; shift
    if run "$@"; then echo "$* passed, not refused with: $message" >&2; exit 1; fi
    grep -Fq -- "$message" "$scratch/errors" || { echo "$* did not say: $message" >&2; cat "$scratch/errors" >&2; exit 1; }
    [[ ! -s "$scratch/output" ]] || exit 1
}

# The first release.
gives v0.1 main minor
gives v1.0 main major v1.0

# Versions order as numbers, and tags of another shape do not count.
for tag in v0.8 v0.9 v0.10; do release "$tag"; done
for tag in 'v0.&' v0.99.1 v7 v08.1 v3.1-rc native-9; do git tag "$tag"; done
refuses 'main has no commit since v0.10' main minor
commit
gives v0.11 main minor
gives v0.11 main minor v5.0

# A new major takes the exact tag typed.
gives v1.0 main major v1.0
for typed in '' yes v2.0 1.0 v1 'v1.0 '; do refuses 'The next major release is v1.0.' main major "$typed"; done
refuses 'bump is either' main patch v1.0
refuses 'Run releases from main' topic minor
refuses 'Run releases from main' v1.0 minor
refuses 'v0 is the newest major, so release it from main' v0 minor
refuses 'v1 has no release to continue from' v1 minor

# A major may name the commit of the release before it.
release v0.11
gives v1.0 main major v1.0

# A run that failed after it made the tag is repeated with the same tag, and
# nothing else is released until that release is out.
commit
git tag v0.12
gives v0.12 main minor
unfinished='v0.12 has a tag but no published release'
REUSE_TAG=false refuses "$unfinished" main minor
refuses "$unfinished" main major v1.0
commit
refuses "$unfinished" main minor
echo v0.12 >> "$RELEASES"
gives v0.13 main minor
git tag v1.0
gives v1.0 main major v1.0
refuses 'v1.0 has a tag but no published release' main minor
echo v1.0 >> "$RELEASES"
refuses 'The next major release is v2.0.' main major v1.0
refuses 'no commit since v1.0' main minor

# A library's release commit may be on no branch, on top of the released commit.
commit
git checkout --quiet --detach
commit
release v1.1
git checkout --quiet main
refuses 'no commit since v1.1' main minor
refuses 'no commit since v1.1' main major v2.0
commit
gives v1.2 main minor

# An older major continues on its own branch, and is not the latest.
release v2.0
commit
gives v2.1 main minor
git checkout --quiet -b v1 v1.1
refuses 'v1 has no commit since v1.1' v1 minor
commit
gives v1.2 v1 minor
refuses 'Release a new major from main, not from v1' v1 major v3.0
refuses 'v2 is the newest major' v2 minor
for major in 10 11; do release "v$major.0"; done
gives v1.2 v1 minor

# Only the newest version is the latest release, even when a job is retried.
latest() { "$BASH" "$root/.github/scripts/next-version" latest "$1"; }
[[ "$(latest v11.0)" == true && "$(latest v11.1)" == true && "$(latest v12.0)" == true ]] || exit 1
[[ "$(latest v10.0)" == false && "$(latest v2.0)" == false && "$(latest v1.99)" == false ]] || exit 1
if FAIL_AT=matching-refs latest v11.0 2> /dev/null; then echo 'a failed request passed' >&2; exit 1; fi

# A failed request is never an absent tag.
FAIL_AT=matching-refs refuses 'HTTP 500' v1 minor
FAIL_AT=compare refuses 'HTTP 500' v1 minor
release v1.2
FAIL_AT=releases refuses 'HTTP 500' v1 minor
echo 'The next version comes out right.'
