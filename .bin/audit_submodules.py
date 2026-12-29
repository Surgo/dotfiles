"""Check changed Git submodule pins for source changes, ancestry and OSV advisories."""

import argparse
import json
import re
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


def sources(revision):
    """Read the path and URL from each submodule section."""
    if not git("ls-tree", revision, "--", ".gitmodules"):
        return {}
    fields = {}
    for entry in git("config", "--null", "--blob", f"{revision}:.gitmodules", "--list").split(b"\0")[:-1]:
        key, _, value = entry.decode(errors="surrogateescape").partition("\n")
        section, _, field = key.rpartition(".")
        if section.startswith("submodule.") and field in {"path", "url"}:
            values = fields.setdefault(section, {})
            if field in values:
                raise ValueError(f"Duplicate submodule field: {key!r}")
            values[field] = value
    result = {}
    for values in fields.values():
        path, url = values["path"], values["url"]
        if path in result:
            raise ValueError(f"Duplicate submodule path: {path!r}")
        result[path] = url
    return result


def upstream_repository(url):
    match = re.fullmatch(
        r"(?:git@github\.com:|https://github\.com/)([A-Za-z0-9_-]+/[A-Za-z0-9_.-]+)", url
    )
    if not match:
        raise ValueError("Unsupported upstream URL for ancestry verification")
    return match[1].removesuffix(".git")


def verify_ancestry(url, old_sha, new_sha):
    repo = upstream_repository(url)
    result = subprocess.check_output(
        ["gh", "api", f"repos/{repo}/compare/{old_sha}...{new_sha}",
         "--jq", "[.status, .merge_base_commit.sha] | @tsv"],
        timeout=30,
        text=True,
    ).strip()
    if result != f"ahead\t{old_sha}":
        raise ValueError("The previous pin is not an ancestor of the proposed pin")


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

    try:
        previous = sources(args.base)
        proposed = sources(args.head)
    except (KeyError, ValueError, subprocess.SubprocessError) as error:
        print(f"Unable to verify submodule sources: {error}", file=sys.stderr)
        return 1

    status = 0
    for path in sorted(previous.keys() & proposed.keys()):
        if previous[path] != proposed[path]:
            print(f"Submodule URL changed for {path!r}. Review the new source.")
            status = 1
    if status:
        return status

    changes = list(changed_gitlinks(args.base, args.head))
    if not changes:
        print("No new or updated submodule pins.")
        return 0

    for path, old_sha, new_sha in changes:
        print(f"{path!r}: {old_sha or 'new'} -> {new_sha}", flush=True)
        if old_sha:
            try:
                if previous[path] != proposed[path]:
                    raise ValueError("The previous and proposed sources differ")
                verify_ancestry(proposed[path], old_sha, new_sha)
            except (OSError, KeyError, ValueError, subprocess.SubprocessError) as error:
                print(f"Ancestry check failed: {error}", file=sys.stderr)
                status = 1
                continue
        try:
            advisories = sorted(set(advisory_ids(new_sha)))
        except (OSError, ValueError, KeyError) as error:
            print(f"OSV lookup failed: {error}", file=sys.stderr)
            continue
        if advisories:
            print(f"OSV advisories: {', '.join(advisories)}")
            status = 1
        else:
            print("No matching OSV advisories for this commit.")
    return status


if __name__ == "__main__":
    sys.exit(main())
