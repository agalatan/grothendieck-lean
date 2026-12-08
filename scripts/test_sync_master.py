"""Exercise the branch audit with recorded-shape GitHub responses and no network."""
import json
import os
from datetime import datetime, timedelta, timezone
from pathlib import Path
import subprocess
import tempfile
import unittest


SCRIPT = Path(__file__).with_name("sync_master.sh")
BRANCH = "codex-abcd/example"
TIP = "a" * 40
OLD = "b" * 40
APPROVED = {"context": "Independent review", "state": "success",
            "description": "[claude-1234] approve: verified"}
JANSON_RUN = {"headBranch": BRANCH, "headSha": TIP, "status": "completed",
              "conclusion": "success", "databaseId": 456}

# Run the real report and its jq filters. Repository state and API reads are local fixtures.
MOCKS = r"""
# Keep a trace of Janson queries even when the script silences gh's stderr.
exec 3>&2
git() {
    if [[ "$1 $2" == 'rev-parse --show-toplevel' && -n "${PACKAGES_TOP:-}" ]]; then echo "$PACKAGES_TOP"; return 0; fi
    if [[ "$1" == -C ]]; then shift 2; fi
    case "$1" in
        fetch|config|worktree) return 0 ;;
        -c) if [[ "$CONFLICT" == 1 ]]; then
                printf 'tree\nfile.lean\n\n'
                return 1
            fi ;;
        show-ref) [[ "$FROZEN" == 1 ]] ;;
        merge-base) return 1 ;;
        rev-parse) echo "$TIP" ;;
        rev-list) echo 0 ;;
        branch) echo "origin/$BRANCH" ;;
        diff)
            local base=master
            [[ "$FROZEN" == 1 ]] && base=staging
            [[ "$2 $3 $4" == "--quiet origin/$base...$TIP --" ]] || return 98
            shift 4
            case "$*" in
                'janson-chaos/ .github/workflows/janson-chaos.yml :(exclude,glob)janson-chaos/**/*.md')
                    return "$JANSON_DIFF" ;;
                '.github/workflows/') return "$WORKFLOW_DIFF" ;;
                *) return 98 ;;
            esac ;;
        *) echo "Unexpected Git command $*" >&2; return 98 ;;
    esac
}
gh() {
    local data
    case "$1 $2" in
        'run list')
            case "$4" in
                lean.yml) data=$RUNS ;;
                janson-chaos.yml)
                    echo janson-query >&3
                    [[ " $* " == *" --branch $BRANCH "* && " $* " == *" --commit $TIP "* &&
                       " $* " == *" --limit 1 "* ]] || return 98
                    [[ "$JANSON_RUNS" != unavailable ]] || return 1
                    data=$JANSON_RUNS ;;
                *) return 98 ;;
            esac ;;
        'pr list') data=$PRS ;;
        'api '*) [[ "$2" == */commits/"$PR_TIP"/statuses* ]] || return 97
                 [[ "$REVIEWS" != unavailable ]] || return 1
                 if [[ " $* " == *" --paginate "* ]]; then
                     jq -r "${!#}" <<< "$(jq '.[:100]' <<< "$REVIEWS")"
                     [[ "$PAGE_FAILURE" == 0 ]] || return 1
                     data=$(jq '.[100:]' <<< "$REVIEWS")
                 else
                     data=$(jq '.[:100]' <<< "$REVIEWS")
                 fi ;;
        *) return 98 ;;
    esac
    jq -r "${!#}" <<< "$data"
}
source "$1"
"""


def audit(*, status="completed", conclusion="success", run_tip=TIP, pr_tip=TIP,
          review=APPROVED, labels=(), draft=False, hours=0, frozen=False, conflict=False,
          page_failure=False, packages_top="", janson_diff=0, workflow_diff=0, janson_runs=()):
    created = datetime.now(timezone.utc) - timedelta(hours=hours)
    run = {"headBranch": BRANCH, "headSha": run_tip, "status": status, "conclusion": conclusion,
           "databaseId": 123, "createdAt": created.strftime("%Y-%m-%dT%H:%M:%SZ")}
    pr = {"headRefName": BRANCH, "headRefOid": pr_tip, "number": 99, "isDraft": draft,
          "labels": [{"name": name} for name in labels]}
    reviews = review if isinstance(review, list) else [review] if review else []
    reviews = "unavailable" if review == "unavailable" else json.dumps(reviews)
    result = subprocess.run(
        ["bash", "-c", MOCKS, "bash", str(SCRIPT)],
        env={**os.environ, "AGENT_ID": "codex-abcd", "TIP": TIP, "PR_TIP": pr_tip, "BRANCH": BRANCH,
             "PACKAGES_TOP": str(packages_top), "CONFLICT": str(int(conflict)), "PAGE_FAILURE": str(int(page_failure)),
             "JANSON_DIFF": str(janson_diff), "WORKFLOW_DIFF": str(workflow_diff),
             "JANSON_RUNS": "unavailable" if janson_runs is None else json.dumps(janson_runs),
             "RUNS": json.dumps([run] if run_tip else []), "PRS": json.dumps([pr]), "REVIEWS": reviews, "FROZEN": "1" if frozen else "0"},
        capture_output=True, text=True, timeout=10, check=True,
    )
    if janson_diff == 0 and "janson-query" in result.stderr:
        raise AssertionError("an unrelated branch queried the Janson workflow")
    return result.stdout


class BranchAuditTests(unittest.TestCase):
    def test_sync_warns_when_a_secondary_pin_is_missing(self):
        with tempfile.TemporaryDirectory() as directory:
            top = Path(directory)
            mathlib = top / ".lake/packages/mathlib"
            mathlib.mkdir(parents=True)
            subprocess.run(["git", "init", "-q", str(mathlib)], check=True)
            subprocess.run(["git", "-C", str(mathlib), "-c", "user.name=test", "-c", "user.email=test@localhost",
                            "commit", "-qm", "fixture", "--allow-empty"], check=True)
            rev = subprocess.check_output(["git", "-C", str(mathlib), "rev-parse", "HEAD"], text=True).strip()
            manifest = {"packages": [{"type": "git", "name": name, "rev": rev}
                                     for name in ("mathlib", "plausible")]}
            (top / "lake-manifest.json").write_text(json.dumps(manifest))
            output = audit(packages_top=top)
            self.assertIn("plausible is missing", output)
            self.assertIn("package_store.sh --if-needed", output)
            self.assertFalse((top / ".lake/packages/plausible").exists())
            subprocess.run(["git", "clone", "-q", str(mathlib), str(mathlib.parent / "plausible")], check=True)
            self.assertNotIn("package_store.sh --if-needed", audit(packages_top=top))

    def test_only_green_current_head_with_independent_review_can_land(self):
        self.assertIn("/land codex-abcd", audit(labels=["has spaces"]))
        for changes, expected in [
            ({"run_tip": OLD}, "no reported check for its current head"),
            ({"run_tip": None}, "no reported check for its current head"),
            ({"pr_tip": OLD}, "moved after the fetch"),
            ({"conclusion": "failure"}, "--log-failed"),
            ({"review": None}, "review: none"),
            ({"review": "unavailable"}, "could not be read"),
            ({"review": dict(APPROVED, description="[codex-1234] approve")}, "waits for a review"),
            ({"review": dict(APPROVED, state="failure")}, "blocked by review"),
            ({"labels": ["has spaces", "WIP"]}, "remove its RFC/WIP labels"),
        ]:
            with self.subTest(changes=changes):
                result = audit(**changes)
                self.assertIn(expected, result)
                self.assertNotIn("/land codex-abcd", result)

    def test_draft_and_feedback_labels_require_separate_actions(self):
        for draft in (False, True):
            for labels in ([], ["RFC"], ["WIP"], ["RFC", "WIP"]):
                with self.subTest(draft=draft, labels=labels):
                    result = audit(draft=draft, labels=labels)
                    self.assertEqual("gh pr ready 99" in result, draft)
                    self.assertEqual("remove its RFC/WIP labels" in result, bool(labels))
                    self.assertEqual("/land codex-abcd" in result, not (draft or labels))

    def test_conflicting_reviews_are_visible_in_either_order(self):
        blocked = dict(APPROVED, state="failure", description="[gemini-8888] block: check the data")
        for history in ([blocked, APPROVED], [APPROVED, blocked]):
            for frozen in (False, True):
                with self.subTest(history=history, frozen=frozen):
                    result = audit(review=history, frozen=frozen)
                    self.assertIn("failure [gemini-8888]", result)
                    self.assertIn("success [claude-1234]", result)
                    self.assertIn("conflicting independent reviews", result)
                    self.assertNotIn("/land codex-abcd", result)
                    self.assertNotIn("green and approved", result)

    def test_older_pages_and_partial_api_failures(self):
        blocked = dict(APPROVED, state="failure", description="[gemini-8888] block: check")
        history = [APPROVED] + [dict(APPROVED, context="other check")] * 99 + [blocked]
        self.assertIn("conflicting independent reviews", audit(review=history))
        failed = audit(review=history, page_failure=True)
        self.assertIn("review status could not be read", failed)
        self.assertNotIn("/land codex-abcd", failed)

    def test_conflict_and_hold_actions_preserve_both_visible_verdicts(self):
        blocked = dict(APPROVED, state="failure", description="[gemini-8888] block: check")
        for changes, expected in [({"conflict": True}, "CONFLICT with master"),
                                  ({"labels": ["HOLD:gemini-8888"]}, "is on HOLD")]:
            result = audit(review=[APPROVED, blocked], **changes)
            self.assertIn("success [claude-1234], failure [gemini-8888]", result)
            self.assertIn(expected, result)
            self.assertNotIn("/land codex-abcd", result)

    def test_each_reviewer_can_revise_their_own_verdict(self):
        older_block = dict(APPROVED, state="failure", description="[claude-1234] block: earlier")
        other = dict(APPROVED, description="[gemini-8888] approve: replayed")
        result = audit(review=[other, APPROVED, older_block])
        self.assertIn("success [gemini-8888], success [claude-1234]", result)
        self.assertNotIn("failure [claude-1234]", result)
        self.assertIn("/land codex-abcd", result)
        result = audit(review=[older_block, other, APPROVED])
        self.assertIn("conflicting independent reviews", result)
        self.assertNotIn("/land codex-abcd", result)

    def test_only_independent_review_statuses_count_toward_a_split(self):
        blocked = dict(APPROVED, state="failure", description="[gemini-8888] block: earlier")
        for older in (dict(blocked, context="other check"),
                      dict(blocked, description="[codex-0123] block: same family"),
                      dict(blocked, description="unsigned")):
            with self.subTest(older=older):
                self.assertIn("/land codex-abcd", audit(review=[APPROVED, older]))

    def test_approved_pending_check_reports_only_a_real_stall(self):
        for status in ("in_progress", "queued"):
            with self.subTest(status=status):
                result = audit(status=status, conclusion="")
                self.assertIn("review: success [claude-1234]", result)
                self.assertNotIn("-> ACTION:", result)
        self.assertIn("running or queued for 3h", audit(status="queued", conclusion="", hours=3))


class JansonAuditTests(unittest.TestCase):
    """The package has its own check even when the root check is green. #1154, codex-8dc2."""

    def test_unrelated_branch_skips_package_api(self):
        self.assertIn("/land codex-abcd", audit(janson_runs=None))

    def test_only_a_successful_run_on_this_branch_and_head_allows_landing(self):
        for runs in (None, [], [dict(JANSON_RUN, headSha=OLD)],
                     [dict(JANSON_RUN, headBranch="codex-abcd/other")],
                     [dict(JANSON_RUN, status="queued", conclusion="")],
                     [dict(JANSON_RUN, status="in_progress", conclusion="")],
                     [dict(JANSON_RUN, conclusion="failure")],
                     [dict(JANSON_RUN, conclusion="cancelled")]):
            with self.subTest(runs=runs):
                result = audit(janson_diff=1, janson_runs=runs)
                self.assertIn("Janson", result)
                self.assertNotIn("/land codex-abcd", result)
        result = audit(janson_diff=1, janson_runs=[JANSON_RUN])
        self.assertIn("Janson", result)
        self.assertIn("/land codex-abcd", result)

    def test_both_path_comparisons_fail_closed(self):
        for changes in ({"janson_diff": 128}, {"workflow_diff": 128}):
            with self.subTest(changes=changes):
                result = audit(janson_runs=[JANSON_RUN], **changes)
                self.assertNotIn("/land codex-abcd", result)
                self.assertNotIn("user merges", result)

    def test_workflow_edits_require_user_merge(self):
        for janson_diff in (0, 1):
            with self.subTest(janson_diff=janson_diff):
                result = audit(workflow_diff=1, janson_diff=janson_diff, janson_runs=[JANSON_RUN])
                self.assertIn("user", result.lower())
                self.assertNotIn("/land codex-abcd", result)

    def test_staging_waits_for_package_check(self):
        failed = audit(frozen=True, janson_diff=1, janson_runs=[dict(JANSON_RUN, conclusion="failure")])
        self.assertIn("Janson", failed)
        self.assertNotIn("gh pr edit 99 --base staging", failed)
        self.assertNotIn("/land codex-abcd", failed)
        for workflow_diff in (0, 1):
            green = audit(frozen=True, janson_diff=1, workflow_diff=workflow_diff, janson_runs=[JANSON_RUN])
            self.assertIn("gh pr edit 99 --base staging", green)
            self.assertNotIn("/land codex-abcd", green)
            self.assertNotIn("user merges", green)

    def test_package_success_preserves_root_and_review_gates(self):
        for changes in ({"conclusion": "failure"}, {"review": None}, {"labels": ["HOLD:claude-1234"]}):
            with self.subTest(changes=changes):
                result = audit(janson_diff=1, janson_runs=[JANSON_RUN], **changes)
                self.assertNotIn("/land codex-abcd", result)


class FreezeTests(unittest.TestCase):
    def test_without_staging_the_base_is_master(self):
        result = audit()
        self.assertNotIn("MASTER IS FROZEN", result)
        self.assertIn("behind master", result)
        self.assertIn("/land codex-abcd", result)

    def test_with_staging_the_base_is_staging_and_land_is_not_advised(self):
        result = audit(frozen=True)
        self.assertIn("MASTER IS FROZEN", result)
        self.assertIn("behind staging", result)
        self.assertIn("gh pr edit 99 --base staging", result)
        self.assertNotIn("/land codex-abcd", result)


if __name__ == "__main__":
    unittest.main()
