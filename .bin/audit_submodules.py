"""Check changed Git submodule pins against the OSV database."""

import argparse
import json
import subprocess
import sys
import urllib.error
import urllib.request


def git(*args):
    return subprocess.check_output(["git", *args])


def changed_gitlinks(base, head):
    """Yield path, previous pin and new pin. Removed submodules have no new pin."""
    entries = iter(
        git("diff", "--raw", "-z", "--no-renames", "--no-abbrev", base, head, "--")
        .decode(errors="surrogateescape")
        .split("\0")[:-1]
    )
    for metadata, path in zip(entries, entries):
        old_mode, new_mode, old_sha, new_sha, _ = metadata[1:].split()
        if new_mode == "160000":
            yield path, old_sha if old_mode == "160000" else None, new_sha


def advisory_ids(commit):
    """Look up a pinned commit, following any continuation tokens."""
    query = {"commit": commit}
    while True:
        request = urllib.request.Request(
            "https://api.osv.dev/v1/query",
            data=json.dumps(query).encode(),
            headers={"Content-Type": "application/json"},
        )
        with urllib.request.urlopen(request, timeout=15) as response:
            result = json.load(response)
        yield from (entry["id"] for entry in result.get("vulns", []))
        if not result.get("next_page_token"):
            return
        query["page_token"] = result["next_page_token"]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("base")
    parser.add_argument("head")
    args = parser.parse_args()

    # URL and update-policy edits require human review, even without gitlink changes.
    if git("diff", "--name-only", args.base, args.head, "--", ".gitmodules"):
        print("Review .gitmodules changes for source and update policy.")
    changes = list(changed_gitlinks(args.base, args.head))
    if not changes:
        print("No new or updated submodule pins.")
        return 0

    status = 0
    for path, old_sha, new_sha in changes:
        # repr escapes control characters in untrusted Git paths.
        print(f"{path!r}: {old_sha or 'new'} -> {new_sha}", flush=True)
        try:
            advisories = sorted(set(advisory_ids(new_sha)))
        except (OSError, ValueError, KeyError) as error:
            print(f"OSV lookup failed: {error}", file=sys.stderr)
            status = 1
            continue
        if advisories:
            print(f"OSV advisories: {', '.join(advisories)}")
            status = 1
        else:
            print("No matching OSV advisories for this commit.")
    return status


if __name__ == "__main__":
    sys.exit(main())
