#!/usr/bin/env bash
# The CI scripts that choose what runs, against real Git repositories and
# offline GitHub responses: `ci-suites` reading a queued commit's diff,
# `tested-tree` reusing a pull request run, and `retry-unstarted` re-running
# jobs that never got a runner.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
mkdir -p "$scratch/bin" "$scratch/api"

# `gh api PATH [--jq FILTER]` answers from $scratch/api, where each response
# file is named after its path with every `/`, `?`, `&` and `=` made `_`.
# `gh api PATH --method POST` only notes PATH in $scratch/api/posted.
cat >"$scratch/bin/gh" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
[[ "$1" == api ]] || { echo "unexpected gh arguments: $*" >&2; exit 1; }
if [[ "${3:-}" == --method ]]; then echo "$4 $2" >>"$ZANE_TEST_API/posted"; exit 0; fi
file="$ZANE_TEST_API/$(tr '/?&=' '____' <<<"$2")"
[[ -f "$file" ]] || { echo "no offline response for $2" >&2; exit 1; }
if [[ "${3:-}" == --jq ]]; then jq -r "$4" "$file"; else cat "$file"; fi
SH
chmod +x "$scratch/bin/gh"
export PATH="$scratch/bin:$PATH" ZANE_TEST_API="$scratch/api"

fail() {
	echo "FAIL: $*" >&2
	exit 1
}

# A repository whose main holds one commit, and a clone to run the scripts in.
git init --quiet "$scratch/origin"
git -C "$scratch/origin" config user.name Test
git -C "$scratch/origin" config user.email test@example.invalid
mkdir -p "$scratch/origin/lib/cst" "$scratch/origin/docs"
echo grammar >"$scratch/origin/lib/cst/parser.mly"
echo notes >"$scratch/origin/docs/notes.md"
git -C "$scratch/origin" add .
git -C "$scratch/origin" commit --quiet -m base
base=$(git -C "$scratch/origin" rev-parse HEAD)

# Commit a change to FILE on top of the base, or move FILE to the second
# argument, and check it out in a shallow clone, as actions/checkout leaves a
# queued commit.
queue_commit() {
	git -C "$scratch/origin" checkout --quiet "$base"
	if [[ $# -eq 2 ]]; then
		git -C "$scratch/origin" mv "$1" "$2"
		git -C "$scratch/origin" commit --quiet -m "move $1"
	else
		echo changed >>"$scratch/origin/$1"
		git -C "$scratch/origin" commit --quiet -am "change $1"
	fi
	rm -rf "$scratch/work"
	git clone --quiet --depth=1 "file://$scratch/origin" "$scratch/work" 2>/dev/null
	git -C "$scratch/work" checkout --quiet "$(git -C "$scratch/origin" rev-parse HEAD)"
}

suites() {
	out="$scratch/out"
	: >"$out"
	(cd "$scratch/work" && GITHUB_OUTPUT="$out" EVENT_NAME="$1" BASE_SHA="${BASE:-$base}" \
		"$root/.github/scripts/ci-suites" >/dev/null 2>&1)
	grep -x "$2" "$out" >/dev/null || fail "ci-suites on $1: expected $2, got $(tr '\n' ' ' <"$out")"
}

# --- ci-suites in the merge queue -------------------------------------------

queue_commit docs/notes.md
suites merge_group grammar=false
suites merge_group formal=false
suites merge_group highlighting=false
suites merge_group ambiguity-tools=false
# A push to main has no single diff, so every suite runs.
suites push grammar=true
suites push formal=true

queue_commit lib/cst/parser.mly
suites merge_group grammar=true
suites merge_group formal=true
suites merge_group highlighting=true
suites merge_group ambiguity-tools=true

# Moving the grammar out of the grammar suite's paths still selects it.
queue_commit lib/cst/parser.mly docs/parser.mly
suites merge_group grammar=true
suites merge_group formal=true

# A base commit the queue cannot fetch leaves no diff, so every suite runs.
queue_commit docs/notes.md
BASE=3333333333333333333333333333333333333333 suites merge_group grammar=true

# --- tested-tree --------------------------------------------------------------

tree=$(git -C "$scratch/work" rev-parse 'HEAD^{tree}')
head=1111111111111111111111111111111111111111
other=2222222222222222222222222222222222222222

tested_tree() {
	out="$scratch/out"
	: >"$out"
	(cd "$scratch/work" && GITHUB_OUTPUT="$out" REPOSITORY=zane-lang/compiler \
		HEAD_REF="gh-readonly-queue/main/pr-7-$base" \
		"$root/.github/scripts/tested-tree" "$@" >/dev/null)
	cat "$out"
}

# Offline responses: pull request 7 at $head, artifacts named after the tree
# from runs 100 (on $head) and 200 (on another commit), and the runs.
respond() {
	printf '%s\n' "$2" >"$scratch/api/$(tr '/?&=' '____' <<<"$1")"
}
respond repos/zane-lang/compiler/pulls/7 "{\"head\": {\"sha\": \"$head\"}}"
artifacts() {
	respond "repos/zane-lang/compiler/actions/artifacts?name=tested-tree-ci-$tree-true-false-true&per_page=100" \
		"{\"artifacts\": [$1]}"
}
run() {
	respond "repos/zane-lang/compiler/actions/runs/$1" \
		"{\"event\": \"$2\", \"conclusion\": \"$3\", \"path\": \"$4\"}"
}
marker_on() {
	echo "{\"workflow_run\": {\"id\": $1, \"head_sha\": \"$2\"}}"
}

[[ "$(tested_tree record ci true-false-true)" == "artifact=tested-tree-ci-$tree-true-false-true" ]] ||
	fail "record names the marker after the tree and the suites"

artifacts "$(marker_on 100 "$head")"
run 100 pull_request success .github/workflows/ci.yml
[[ "$(tested_tree check ci true-false-true)" == tested=true ]] ||
	fail "a green pull request run on the head commit is reused"

# The queue selected other suites than the run did, so no marker matches.
respond "repos/zane-lang/compiler/actions/artifacts?name=tested-tree-ci-$tree-true-true-true&per_page=100" \
	'{"artifacts": []}'
[[ "$(tested_tree check ci true-true-true)" == tested=false ]] ||
	fail "a run that selected other suites is not reused"

run 100 pull_request failure .github/workflows/ci.yml
[[ "$(tested_tree check ci true-false-true)" == tested=false ]] || fail "a failed run is not reused"

run 100 pull_request null .github/workflows/ci.yml
[[ "$(tested_tree check ci true-false-true)" == tested=false ]] || fail "a run in progress is not reused"

run 100 pull_request success .github/workflows/perf.yml
[[ "$(tested_tree check ci true-false-true)" == tested=false ]] || fail "another workflow's run is not reused"

run 100 merge_group success .github/workflows/ci.yml
[[ "$(tested_tree check ci true-false-true)" == tested=false ]] || fail "a merge queue run is not reused"

artifacts "$(marker_on 200 "$other")"
run 200 pull_request success .github/workflows/ci.yml
[[ "$(tested_tree check ci true-false-true)" == tested=false ]] ||
	fail "a run on another pull request's commit is not reused"

artifacts ""
[[ "$(tested_tree check ci true-false-true)" == tested=false ]] || fail "without a marker, tested-tree reuses no run"

# tested-tree reads a failed lookup as finding no run to reuse, and the job
# still passes.
rm "$scratch/api/$(tr '/?&=' '____' <<<"repos/zane-lang/compiler/actions/artifacts?name=tested-tree-ci-$tree-true-false-true&per_page=100")"
[[ "$(tested_tree check ci true-false-true 2>/dev/null)" == tested=false ]] || fail "after a failed artifact lookup, tested-tree reuses no run"
rm "$scratch/api/repos_zane-lang_compiler_pulls_7"
[[ "$(tested_tree check ci true-false-true 2>/dev/null)" == tested=false ]] || fail "after a failed pull request lookup, tested-tree reuses no run"

# --- retry-unstarted ----------------------------------------------------------

# Whether the script re-runs run 300, on $head, at the given attempt. LATEST
# holds the run's latest attempt, by default the given one.
expect_retry() {
	: >"$scratch/api/posted"
	respond repos/zane-lang/compiler/actions/runs/300 "{\"run_attempt\": ${LATEST:-$2}}"
	RUN_ATTEMPT="$2" REPOSITORY=zane-lang/compiler RUN_ID=300 HEAD_SHA="$head" \
		"$root/.github/scripts/retry-unstarted" >/dev/null || fail "retry-unstarted failed: $3"
	expected=
	[[ "$1" == no ]] || expected="POST repos/zane-lang/compiler/actions/runs/300/rerun-failed-jobs"
	[[ "$(cat "$scratch/api/posted")" == "$expected" ]] || fail "$3"
}
jobs() {
	respond "repos/zane-lang/compiler/actions/runs/300/jobs?per_page=100" "{\"jobs\": [$1]}"
}
job() {
	echo "{\"id\": $1, \"name\": \"$2\", \"conclusion\": \"$3\", \"steps\": $4}"
}
main_at() {
	respond repos/zane-lang/compiler/commits/main "{\"sha\": \"$1\"}"
}
annotated() {
	respond repos/zane-lang/compiler/check-runs/1/annotations "[{\"message\": \"$1\"}]"
}
unacquired="The job was not acquired by Runner of type hosted even after multiple attempts"
passed=$(job 2 linux-native success '[{}]')
unstarted=$(job 1 macos-native cancelled '[]')
gate=$(job 3 macos-checks failure '[{}]')

main_at "$head"
annotated "$unacquired"
jobs "$passed, $unstarted, $gate"
expect_retry yes 1 "a run whose only failure never got a runner is retried"
expect_retry yes 4 "a run is retried up to its last attempt"
expect_retry no 5 "a run is not retried past its last attempt"

LATEST=5 expect_retry no 4 "a run already on a later attempt is not retried"

main_at "$other"
expect_retry no 1 "a run on a commit main has moved past is not retried"
main_at "$head"

jobs "$(job 2 linux-native failure '[{}]'), $unstarted, $gate"
expect_retry no 1 "a run with a job that ran and failed is not retried"
jobs "$(job 2 linux-native cancelled '[{}]'), $unstarted, $gate"
expect_retry no 1 "a run with a job cancelled while running is not retried"
jobs "$passed, $gate"
expect_retry no 1 "a run whose jobs all got a runner is not retried"

jobs "$passed, $unstarted, $gate"
annotated "The run was canceled by @someone."
expect_retry no 1 "a run cancelled by hand is not retried"
respond repos/zane-lang/compiler/check-runs/1/annotations '[{"message": null}]'
expect_retry no 1 "a run cancelled with an empty annotation is not retried"

echo "CI script tests passed"
