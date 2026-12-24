#!/usr/bin/env bash
# Work out the tag of the next release, vMAJOR.MINOR, from the tags that exist,
# so nobody types a version that skips one. Prints it.
#
# The default branch carries the newest major. An older major N is maintained on
# a branch named vN, which releases minors of N alone. A new major needs CONFIRM
# to hold the tag that comes out.
#
# Reads BUMP (minor or major), CONFIRM, DEFAULT_BRANCH, GH_REPO, GITHUB_REF and
# GITHUB_SHA. REUSE_TAG=false refuses a tag that a failed run left behind.
#
# With the arguments `latest TAG`, prints whether TAG is the newest version. A
# publishing job asks this last, since a retried job may be older than a release
# that came out meanwhile.
set -euo pipefail

fail() { echo "::error::$*" >&2; exit 1; }

refs=$(gh api --paginate "repos/$GH_REPO/git/matching-refs/tags/v" --jq '.[].ref')
versions=$(sed -nE 's#^refs/tags/v((0|[1-9][0-9]*)\.(0|[1-9][0-9]*))$#\1#p' <<< "$refs" | sort -t. -k1,1n -k2,2n)
newest=${versions##*$'\n'}

if [[ "${1:-}" == latest ]]; then
    highest=$(printf '%s\n' "$versions" "${2#v}" | sed '/^$/d' | sort -t. -k1,1n -k2,2n | tail -n 1)
    if [[ "v$highest" == "$2" ]]; then echo true; else echo false; fi
    exit
fi

case "$BUMP" in minor | major) ;; *) fail 'bump is either minor or major.' ;; esac

branch=${GITHUB_REF#refs/heads/}
if [[ "$GITHUB_REF" == "refs/heads/$DEFAULT_BRANCH" ]]; then
    base=$newest
elif [[ "$GITHUB_REF" =~ ^refs/heads/v(0|[1-9][0-9]*)$ ]]; then
    [[ "$BUMP" == minor ]] || fail "Release a new major from $DEFAULT_BRANCH, not from $branch."
    base=$(sed -n "/^${branch#v}\./p" <<< "$versions" | tail -n 1)
    [[ -n "$base" ]] || fail "$branch has no release to continue from."
    [[ "${base%.*}" != "${newest%.*}" ]] || fail "$branch is the newest major, so release it from $DEFAULT_BRANCH."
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
    releases=$(gh api --paginate "repos/$GH_REPO/releases?per_page=100" --jq '.[] | select(.draft | not).tag_name')
    kind=minor
    if [[ "$minor" == 0 ]]; then kind=major; fi
    if ! grep -Fxq -- "v$base" <<< "$releases"; then
        # A run failed after it made the tag. The next version would leave the
        # tag without a release for good.
        if [[ "$status" != identical || "$BUMP" != "$kind" || "${REUSE_TAG:-true}" != true ]]; then
            fail "v$base has a tag but no published release. Finish that release first: re-run the failed jobs of its run, or publish its draft."
        fi
        next=v$base
    elif [[ "$status" == behind || ("$status" == identical && "$BUMP" == minor) ]]; then
        fail "$branch has no commit since v$base, so there is nothing to release."
    fi
fi

if [[ "$BUMP" == major && "${CONFIRM:-}" != "$next" ]]; then
    fail "The next major release is $next. To create it, type exactly $next as the confirmation."
fi

echo "The release is $next${base:+; the one before it is v$base}." >&2
echo "$next"
