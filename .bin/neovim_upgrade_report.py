"""Collect Neovim deprecation warnings and open issues for new findings."""

import argparse
import hashlib
import html
import json
import os
from pathlib import Path
import re
import subprocess


ANSI_SEQUENCE = re.compile(r"\x1b\[[0-?]*[ -/]*[@-~]")
DEPRECATION = re.compile(r"\bdeprecat(?:ed|ion|ions)\b", re.IGNORECASE)


def warning_lines(log):
    lines = ANSI_SEQUENCE.sub("", log).splitlines()
    return sorted({line.strip()[:600] for line in lines if DEPRECATION.search(line)})[:20]


def fingerprint(warning):
    for key in ("GITHUB_WORKSPACE", "RUNNER_TEMP", "HOME"):
        value = os.environ.get(key)
        if value:
            warning = warning.replace(value, f"<{key}>")
    return hashlib.sha256(warning.encode()).hexdigest()


def collect(path):
    version = subprocess.check_output(["nvim", "--version"], text=True).splitlines()[0]
    log = path.read_text(errors="replace")
    print(log, end="")
    warnings = warning_lines(log)
    with Path(os.environ["GITHUB_STEP_SUMMARY"]).open("a") as summary:
        summary.write(f"## Neovim upgrade watch\n\n{version}\n\n")
        if warnings:
            summary.write("<pre>" + html.escape("\n".join(warnings)) + "</pre>\n")
        else:
            summary.write("No deprecation lines were captured during startup.\n")
    if warnings:
        report = json.dumps({
            "version": version,
            "warnings": [{"text": warning, "fingerprint": fingerprint(warning)} for warning in warnings],
        }, ensure_ascii=True)
        with Path(os.environ["GITHUB_OUTPUT"]).open("a") as output:
            output.write(f"warnings={report}\n")


def notify():
    report = json.loads(os.environ["NEOVIM_WARNINGS"])
    repo = os.environ["GITHUB_REPOSITORY"]
    run_url = f"{os.environ['GITHUB_SERVER_URL']}/{repo}/actions/runs/{os.environ['GITHUB_RUN_ID']}"
    pages = json.loads(subprocess.check_output(
        ["gh", "api", "--paginate", "--slurp", f"repos/{repo}/issues?state=open&per_page=100"],
        text=True,
    ))
    bodies = [issue.get("body") or "" for page in pages for issue in page if "pull_request" not in issue]
    assignee = os.environ.get("NEOVIM_WARNING_ASSIGNEE")
    for warning in report["warnings"]:
        digest = warning["fingerprint"]
        if not re.fullmatch(r"[a-f0-9]{64}", digest):
            raise ValueError("Invalid warning fingerprint")
        marker = f"<!-- neovim-deprecation:{digest} -->"
        if any(marker in body for body in bodies):
            continue
        title = f"Neovim deprecation warning ({digest[:8]})"
        escaped = html.escape(warning["text"]).replace("@", "&#64;")
        version = html.escape(report["version"]).replace("@", "&#64;")
        body = (
            f"{marker}\n\n{version} emitted this warning during startup.\n\n"
            f"<pre>{escaped}</pre>\n\n[Actions run]({run_url})\n"
        )
        command = ["gh", "issue", "create", "--repo", repo, "--title", title, "--body-file", "-"]
        if assignee:
            command += ["--assignee", assignee]
        subprocess.run(command, input=body, text=True, check=True)
        bodies.append(body)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    subcommands = parser.add_subparsers(dest="command", required=True)
    subcommands.add_parser("collect").add_argument("log", type=Path)
    subcommands.add_parser("notify")
    args = parser.parse_args()
    if args.command == "collect":
        collect(args.log)
    else:
        notify()


if __name__ == "__main__":
    main()
