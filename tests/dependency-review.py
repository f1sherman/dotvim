import runpy
import unittest
from datetime import datetime, timezone
from pathlib import Path
from unittest.mock import Mock, patch

script = Path(__file__).resolve().parents[1] / ".github/scripts/review-dependencies.py"
reviewer = runpy.run_path(str(script))
changed_pin, assess, process = (reviewer[name] for name in ("changed_pin", "assess", "process"))


class DependencyReview(unittest.TestCase):
    def setUp(self):
        self.repo = "f1sherman/dotvim"
        self.pr = {
            "state": "open", "draft": False, "labels": [],
            "user": {"login": "renovate-f1sherman[bot]", "id": 275366934},
            "base": {"ref": "main", "sha": "a" * 40},
            "head": {"ref": "renovate/plugin", "sha": "b" * 40, "repo": {"full_name": self.repo}},
        }

    def test_only_one_digest_can_change(self):
        old, new = "a" * 40, "b" * 40
        pin = f"  Plug 'owner/plugin', {{ 'commit': '{old}' }} \" main\n"
        update = pin.replace(old, new)
        self.assertEqual(changed_pin(pin, update), ("owner/plugin", "main", old, new))
        self.assertIsNone(changed_pin(pin, update.replace("owner/", "other/")))
        self.assertIsNone(changed_pin(pin, update.replace("main", "dev")))
        self.assertIsNone(changed_pin(pin, update + "set number\n"))
        self.assertIsNone(changed_pin(pin * 2, update * 2))

    def test_only_docs_only_forward_updates_are_low_risk(self):
        tip = {"commit": {"committer": {"date": "2026-01-01T00:00:00Z"}}}
        day_6 = datetime(2026, 1, 7, 23, 59, 59, tzinfo=timezone.utc)
        day_7 = datetime(2026, 1, 8, tzinfo=timezone.utc)
        change = {"filename": "README.md", "status": "modified", "patch": "+Example"}
        docs = {"status": "ahead", "files": [change]}
        self.assertFalse(assess("owner/plugin", tip, docs, day_6)[0])
        self.assertTrue(assess("owner/plugin", tip, docs, day_7)[0])
        self.assertTrue(assess("f1sherman/plugin", tip, docs, day_6)[0])
        self.assertFalse(assess("owner/plugin", tip, dict(docs, status="diverged"), day_7)[0])
        code = dict(docs, files=[change, dict(change, filename="plugin/load.vim")])
        self.assertFalse(assess("f1sherman/plugin", tip, code, day_6)[0])

    def test_manual_review_dismisses_previous_bot_approval(self):
        review = reviewer["review"]
        path, head = "repos/f1sherman/dotvim/pulls/1", "b" * 40
        approval = {
            "id": 42, "user": {"login": "github-actions[bot]"}, "commit_id": head,
            "state": "APPROVED", "body": "Dependency review: Low risk.",
        }
        api = Mock()
        with patch.dict(review.__globals__, {"pages": Mock(return_value=[approval]), "api": api}):
            review(path, head, False, "Security update. Review manually.")
        self.assertEqual(api.call_args_list[0].args[:2], (f"{path}/reviews/42/dismissals", "PUT"))
        self.assertEqual(api.call_args_list[1].args[2]["event"], "COMMENT")

    def test_ineligible_pull_requests_receive_no_review_or_merge(self):
        pr = self.pr
        rejected = {
            "public bot": dict(pr, user={"login": "renovate[bot]", "id": 29139614}),
            "spoofed login": dict(pr, user={"login": "renovate-f1sherman[bot]", "id": 123}),
            "fork": dict(pr, head=dict(pr["head"], repo={"full_name": "other/dotvim"})),
            "draft": dict(pr, draft=True),
            "wrong target": dict(pr, base=dict(pr["base"], ref="dev")),
        }
        for reason, rejected_pr in rejected.items():
            with self.subTest(reason=reason):
                api, review = Mock(return_value=rejected_pr), Mock()
                with patch.dict(process.__globals__, {"api": api, "review": review}):
                    process(self.repo, 1, None)
                api.assert_called_once_with(f"repos/{self.repo}/pulls/1")
                review.assert_not_called()

    def test_merge_uses_only_the_reviewed_head(self):
        repo, pr = self.repo, self.pr
        moved = dict(pr, head=dict(pr["head"], sha="c" * 40))
        path = f"repos/{repo}/pulls/1"
        inspect = Mock(return_value=(True, "Low risk."))
        review = Mock()
        with patch.dict(process.__globals__, {"inspect": inspect, "review": review}):
            api = Mock(side_effect=[pr, moved])
            with patch.dict(process.__globals__, {"api": api}):
                process(repo, 1, None)
                self.assertEqual(api.call_count, 2)
                review.assert_not_called()
            api = Mock(side_effect=[pr, pr, {"merged": True}])
            with patch.dict(process.__globals__, {"api": api}):
                process(repo, 1, None)
                review.assert_called_once_with(path, "b" * 40, True, "Low risk.")
                api.assert_called_with(f"{path}/merge", "PUT", {"sha": "b" * 40, "merge_method": "squash"})


if __name__ == "__main__":
    unittest.main()
