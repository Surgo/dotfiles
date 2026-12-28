"""Render the Codex footer using the Claude Code dotfiles layout."""

import json
import subprocess
import sys
from functools import lru_cache
from pathlib import Path
from time import monotonic


URI = "ui://dotfiles-statusline/footer"
TOOL = {
    "name": "statusline",
    "title": "Dotfiles status line",
    "inputSchema": {"type": "object"},
    "_meta": {"openai/ui": {"entrypoints": [{"type": "statusline", "resourceUri": URI}]}},
}
RESOURCE = {"name": "footer", "uri": URI, "mimeType": "application/json"}
INK = "#1e1e2e"
PEACH = "#fab387"
BLUE = "#89b4fa"
GREEN = "#a6e3a1"
YELLOW = "#f9e2af"
PINK = "#f5c2e7"
LAVENDER = "#b4befe"


@lru_cache(maxsize=32)
def git_branch(cwd, refresh_interval):
    # Refresh periodically so branch changes are reflected without spawning Git on every read.
    try:
        result = subprocess.run(
            ["git", "branch", "--show-current"], cwd=cwd, capture_output=True,
            text=True, check=True, timeout=1,
        )
        return result.stdout.strip()
    except (OSError, subprocess.SubprocessError):
        return ""


def segment(label, background):
    return {
        "type": "row", "props": {"gap": 0, "background": background},
        "children": [{
            "type": "text", "props": {"color": INK, "preserveWhitespace": True},
            "children": [f" {label} "],
        }],
    }


def compact_tokens(count):
    if count >= 1_000_000:
        return f"{count / 1_000_000:.2g}M"
    if count >= 1_000:
        return f"{count / 1_000:.3g}k"
    return str(count)


def rate_segments(account):
    limits = [limit for limit in account.get("rate_limits", [])
              if limit.get("primary_limit") or limit.get("secondary_limit")]
    if not limits:
        return []
    limit = next((item for item in limits if item.get("limit_id") == "codex"), limits[0])
    segments = []
    for key, label, color in (("primary_limit", "5h", YELLOW), ("secondary_limit", "7d", LAVENDER)):
        window = limit.get(key) or {}
        used = window.get("used_percent")
        if used is None:
            continue
        minutes = window.get("window_minutes")
        if minutes:
            if minutes % 1440 == 0:
                label = f"{minutes // 1440}d"
            elif minutes % 60 == 0:
                label = f"{minutes // 60}h"
            else:
                label = f"{minutes}m"
        segments.append(segment(f"{label} {used:g}% used", color))
    return segments


def render(state):
    thread = state.get("thread", {})
    cwd = thread.get("workspace", {}).get("cwd")
    model = thread.get("model", {}).get("display_name") or "Codex"
    left = [segment(f"󰧑 {model}", PEACH)]
    if cwd:
        left.append(segment(f" {Path(cwd).name or cwd}", BLUE))
        branch = git_branch(cwd, int(monotonic() // 3))
        if branch:
            left.append(segment(f" {branch}", GREEN))

    usage = thread.get("usage", {})
    context = usage.get("context", {})
    right = []
    if (used_percent := context.get("used_percentage")) is not None:
        right.append(segment(f"{used_percent:g}% 󰎞", BLUE))
    tokens = (usage.get("total") or {}).get("total_input_tokens", context.get("used_tokens"))
    if tokens is not None and (size := context.get("context_window_size")):
        right.append(segment(f"{compact_tokens(tokens)}/{compact_tokens(size)} ", GREEN))
    right.extend(rate_segments(state.get("account", {})))
    if (cost := (usage.get("cost") or {}).get("total_cost_usd")) is not None:
        right.append(segment(f"${cost:.2f} ", PINK))

    children = left + ([{"type": "spacer"}] + right if right else [])
    return {"type": "row", "props": {"gap": 0, "wrap": "wrap"}, "children": children}


def respond(method, params):
    if method == "initialize":
        return {"protocolVersion": "2025-06-18", "capabilities": {"tools": {}, "resources": {}},
                "serverInfo": {"name": "dotfiles-statusline", "version": "1.0"}}
    if method == "ping":
        return {}
    if method == "tools/list":
        return {"tools": [TOOL]}
    if method == "tools/call" and params.get("name") == TOOL["name"]:
        return {"content": [{"type": "text", "text": "Displays the Dotfiles status line."}]}
    if method == "resources/list":
        return {"resources": [RESOURCE]}
    if method == "resources/templates/list":
        return {"resourceTemplates": []}
    if method == "resources/read" and params.get("uri") == URI:
        state = params.get("_meta", {}).get("com.openai/codex-statusline-state", {})
        footer = render(state)
        return {"contents": [{"uri": URI, "mimeType": "application/json",
                              "text": json.dumps(footer, ensure_ascii=False)}]}
    raise KeyError(method)


def main():
    for line in sys.stdin:
        reply = {"jsonrpc": "2.0", "id": None}
        try:
            request = json.loads(line)
            if not isinstance(request, dict) or not isinstance(request.get("method"), str):
                reply["error"] = {"code": -32600, "message": "Invalid request"}
            elif "id" not in request:
                continue
            else:
                reply["id"] = request["id"]
                reply["result"] = respond(request["method"], request.get("params", {}))
        except json.JSONDecodeError:
            reply["error"] = {"code": -32700, "message": "Parse error"}
        except KeyError:
            reply["error"] = {"code": -32601, "message": "Method not found"}
        except (AttributeError, TypeError, ValueError):
            reply["error"] = {"code": -32602, "message": "Invalid parameters"}
        print(json.dumps(reply, ensure_ascii=False), flush=True)


if __name__ == "__main__":
    main()
