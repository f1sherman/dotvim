import base64
import json
import os
import re
from datetime import datetime, timedelta, timezone
from urllib.error import HTTPError
from urllib.parse import quote
from urllib.request import Request, urlopen

BOT_ID = 29139614  # renovate[bot]
SHA = r"[0-9a-f]{40}"
PINS = re.compile(
    rf"(?:[ \t]*Plug '(?P<plugin>[\w.-]+/[\w.-]+)', "
    rf"\{{ 'commit': '(?P<plugin_sha>{SHA})' \}} \" "
    rf"|let s:plug_commit = '(?P<manager_sha>{SHA})' \" (?P<manager>junegunn/vim-plug) )"
    r"(?P<branch>[\w./-]+)",
    re.ASCII,
)
SAFE_DOCS = {"README.md", "CHANGELOG.md", "CHANGES.md", "CONTRIBUTING.md"}


def api(path, method="GET", payload=None):
    request = Request(
        f"https://api.github.com/{path}",
        data=None if payload is None else json.dumps(payload).encode(),
        method=method,
        headers={
            "Authorization": f"Bearer {os.environ['GH_TOKEN']}",
            "Accept": "application/vnd.github+json",
            "Content-Type": "application/json",
        },
    )
    with urlopen(request, timeout=20) as response:
        return json.load(response)


def pages(path):
    separator = "&" if "?" in path else "?"
    page = 1
    while True:
        entries = api(f"{path}{separator}per_page=100&page={page}")
        yield from entries
        if len(entries) < 100:
            return
        page += 1


def candidate(pr, repo):
    return (
        pr["state"] == "open"
        and not pr["draft"]
        and pr["user"]["id"] == BOT_ID
        and pr["base"]["ref"] == "main"
        and pr["head"]["ref"].startswith("renovate/")
        and (pr["head"]["repo"] or {}).get("full_name") == repo
    )


def changed_pin(before, after):
    old_lines = before.splitlines(keepends=True)
    new_lines = after.splitlines(keepends=True)
    if len(old_lines) != len(new_lines):
        return None
    changes = [(old, new) for old, new in zip(old_lines, new_lines) if old != new]
    if len(changes) != 1:
        return None
    old, new = changes[0]
    match = PINS.fullmatch(old.removesuffix("\n"))
    if not match:
        return None
    field = "plugin_sha" if match["plugin"] else "manager_sha"
    start, end = match.span(field)
    digest = new[start:end]
    if not re.fullmatch(SHA, digest) or new != old[:start] + digest + old[end:]:
        return None
    return match["plugin"] or match["manager"], match["branch"], match[field], digest


def assess(upstream, tip, comparison, now):
    files = comparison.get("files", [])
    if comparison["status"] != "ahead" or not files or len(files) >= 300:
        return False, "Manual review. The upstream change could not be verified as a forward update."
    docs_only = all(
        file["filename"] in SAFE_DOCS
        and file["status"] == "modified"
        and file.get("patch")
        and "Subproject commit" not in file["patch"]
        for file in files
    )
    if upstream.split("/")[0].lower() != "f1sherman":
        committed = datetime.fromisoformat(tip["commit"]["committer"]["date"].replace("Z", "+00:00"))
        ready = committed + timedelta(days=7)
        if now < ready:
            risk = "Only upstream documentation changed." if docs_only else "Manual review required."
            return False, f"Cooldown until {ready:%Y-%m-%d %H:%M UTC}. {risk}"
    if not docs_only:
        return False, "Manual review. The upstream change is not limited to existing Markdown docs."
    return True, "Low risk. One pin changed and the upstream diff only modifies existing Markdown docs."


def review(path, head, approved, message):
    event = "APPROVE" if approved else "COMMENT"
    body = f"Dependency review: {message}"
    previous = [
        item for item in pages(f"{path}/reviews")
        if item["user"]["login"] == "github-actions[bot]"
        and item["commit_id"] == head
        and (item["body"] or "").startswith("Dependency review: ")
    ]
    if not approved:
        for item in previous:
            if item["state"] == "APPROVED":
                api(f"{path}/reviews/{item['id']}/dismissals", "PUT", {"message": message})
    state = "APPROVED" if approved else "COMMENTED"
    if not any(item["state"] == state and item["body"] == body for item in previous):
        api(f"{path}/reviews", "POST", {"commit_id": head, "event": event, "body": body})


def vimrc(repo, sha):
    payload = api(f"repos/{repo}/contents/vimrc?ref={sha}")
    return base64.b64decode(payload["content"]).decode()


def inspect(repo, path, pr, now):
    base, head = pr["base"]["sha"], pr["head"]["sha"]
    if any(label["name"] == "security" for label in pr["labels"]):
        return False, "Security update. No cooldown. Review and merge it manually."
    if pr["changed_files"] != 1:
        return False, "Manual review. This is not a single Vim dependency pin update."
    file, = api(f"{path}/files")
    if file["filename"] != "vimrc" or file["status"] != "modified":
        return False, "Manual review. This is not a single Vim dependency pin update."
    pin = changed_pin(vimrc(repo, base), vimrc(repo, head))
    if not pin:
        return False, "Manual review. The change is not an isolated pin update."
    upstream, branch, old, new = pin
    try:
        tip = api(f"repos/{upstream}/commits/{quote(branch, safe='')}")
        if tip["sha"] != new:
            return False, "Manual review. The new pin is not the upstream branch tip."
        comparison = api(f"repos/{upstream}/compare/{old}...{new}?per_page=1")
    except HTTPError as error:
        if error.code not in {404, 409}:
            raise
        return False, "Manual review. GitHub could not compare the upstream pins."
    approved, message = assess(upstream, tip, comparison, now)
    if not approved:
        return approved, message
    commit = api(f"repos/{repo}/git/commits/{head}")
    if [parent["sha"] for parent in commit["parents"]] != [base]:
        return False, "Waiting for Renovate to rebase a single commit onto the current base."
    tree = api(f"repos/{repo}/git/trees/{commit['tree']['sha']}")
    if not any(entry["path"] == "vimrc" and entry["mode"] == "100644" for entry in tree["tree"]):
        return False, "Manual review. The vimrc is not a regular, non-executable file."
    return approved, message


def process(repo, number, now):
    path = f"repos/{repo}/pulls/{number}"
    pr = api(path)
    if not candidate(pr, repo):
        return
    head = pr["head"]["sha"]
    approved, message = inspect(repo, path, pr, now)
    print(f"#{number}: {message}", flush=True)
    current = api(path)
    if not candidate(current, repo) or any(current[ref]["sha"] != pr[ref]["sha"] for ref in ("base", "head")):
        return
    if current["labels"] != pr["labels"]:
        return
    review(path, head, approved, message)
    if not approved:
        return
    try:
        result = api(f"{path}/merge", "PUT", {"sha": head, "merge_method": "squash"})
    except HTTPError as error:
        if error.code not in {405, 409}:
            raise
        print(f"#{number}: GitHub has not allowed the merge. Existing branch rules still apply.")
        return
    if not result.get("merged"):
        raise RuntimeError(f"GitHub did not merge #{number} after reporting success")
    print(f"#{number}: GitHub merged the reviewed head.")


def main():
    repo = os.environ["GITHUB_REPOSITORY"]
    now = datetime.now(timezone.utc)
    for pr in pages(f"repos/{repo}/pulls?state=open&base=main"):
        if candidate(pr, repo):
            process(repo, pr["number"], now)


if __name__ == "__main__":
    main()
