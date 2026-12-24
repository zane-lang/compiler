#!/usr/bin/env bash
# Work out the tag of the next release, vMAJOR.MINOR, from the tags that exist,
# so nobody types a version that skips one. Prints `version=` and `latest=`, the
# latter saying whether the release is of the newest major.
#
# The default branch carries the newest major. An older major N is maintained on
# a branch named vN, which releases minors of N alone. A new major needs CONFIRM
# to hold the tag that comes out.
#
# Reads BUMP (minor or major), CONFIRM, DEFAULT_BRANCH, GH_REPO, GITHUB_REF and
# GITHUB_SHA. REUSE_TAG=false refuses a tag that a failed run left behind.
set -euo pipefail

fail() { echo "::error::$*" >&2; exit 1; }

case "$BUMP" in minor | major) ;; *) fail 'bump is either minor or major.' ;; esac

refs=$(gh api --paginate "repos/$GH_REPO/git/matching-refs/tags/v" --jq '.[].ref')
versions=$(sed -nE 's#^refs/tags/v((0|[1-9][0-9]*)\.(0|[1-9][0-9]*))$#\1#p' <<< "$refs" | sort -t. -k1,1n -k2,2n)
newest=${versions##*$'\n'}

branch=${GITHUB_REF#refs/heads/}
if [[ "$GITHUB_REF" == "refs/heads/$DEFAULT_BRANCH" ]]; then
    base=$newest
    latest=true
elif [[ "$GITHUB_REF" =~ ^refs/heads/v(0|[1-9][0-9]*)$ ]]; then
    [[ "$BUMP" == minor ]] || fail "Release a new major from $DEFAULT_BRANCH, not from $branch."
    base=$(sed -n "/^${branch#v}\./p" <<< "$versions" | tail -n 1)
    [[ -n "$base" ]] || fail "$branch has no release to continue from."
    [[ "${base%.*}" != "${newest%.*}" ]] || fail "$branch is the newest major, so release it from $DEFAULT_BRANCH."
    latest=false
else
    fail "Run releases from $DEFAULT_BRANCH, or from a branch such as v1 for an older major."
fi

major=${base%.*} minor=${base#*.}
if [[ "$BUMP" == major ]]; then
    next=v$((${major:-0} + 1)).0
else
    next=v${major:-0}.$((${minor:-0} + 1))
fi

if [[ -n "$base" ]]; then
    status=$(gh api "repos/$GH_REPO/compare/v$base...$GITHUB_SHA" --jq .status)
    kind=minor
    if [[ "$minor" == 0 ]]; then kind=major; fi
    if [[ "$status" == identical && "$BUMP" == "$kind" && "${REUSE_TAG:-true}" == true ]]; then
        # A run that failed after it made the tag left it without a release.
        releases=$(gh api --paginate "repos/$GH_REPO/releases?per_page=100" --jq '.[].tag_name')
        if ! grep -Fxq -- "v$base" <<< "$releases"; then next=v$base; fi
    fi
    if [[ "$BUMP" == minor && "$next" != "v$base" && ("$status" == identical || "$status" == behind) ]]; then
        fail "$branch has no commit since v$base, so there is nothing to release."
    fi
fi

if [[ "$BUMP" == major && "${CONFIRM:-}" != "$next" ]]; then
    fail "The next major release is $next. To create it, type exactly $next as the confirmation."
fi

echo "The release is $next${base:+; the one before it is v$base}." >&2
echo "version=$next"
echo "latest=$latest"
