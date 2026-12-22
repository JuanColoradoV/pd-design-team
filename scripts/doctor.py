#!/usr/bin/env python3
"""Check that the agent runtimes on this machine load the current pd-* skills.

    python3 scripts/doctor.py

Run it after updating Claude Code, Codex, Antigravity, or this repo. It only reads: it installs nothing,
changes nothing, and makes no model calls. Exit code 1 means something needs fixing.

It looks for the failures that validate.py can't see because they live outside the repo: broken links,
old copies that load next to the current ones, missing skills, and a Codex that stopped listing them.
Standard library only.
"""
from __future__ import annotations

import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILLS = ROOT / "skills"
NAMES = sorted(p.name for p in SKILLS.iterdir() if (p / "SKILL.md").is_file())
HOME = Path.home()
PLACES = {  # where runtimes look, and whether a full set is expected there
    HOME / ".claude/skills": "Claude Code",
    HOME / ".agents/skills": "Codex, Antigravity, Gemini CLI, Cursor",
    HOME / ".gemini/config/skills": "Antigravity",
    HOME / ".codex/skills": "Codex, older location",
    HOME / ".gemini/skills": "Antigravity CLI and Gemini CLI, older location",
}
problems = 0
seen: list[Path] = []  # places that hold at least one skill


def report(ok: bool | None, text: str) -> None:
    """True = fine, False = problem, None = worth knowing."""
    global problems
    problems += ok is False
    print({True: "ok    ", False: "FIX   ", None: "note  "}[ok] + text)


def version_of(skill: Path) -> str:
    try:
        m = re.search(r'^\s+version:\s*["\']?([\w.-]+)', (skill / "SKILL.md").read_text(encoding="utf-8"), re.M)
    except OSError:
        return "unreadable"
    return m.group(1) if m else "no version"


def run(*cmd: str) -> tuple[int, str, str]:
    try:
        # An empty directory, so no project's own skills are counted.
        with tempfile.TemporaryDirectory() as cwd:
            p = subprocess.run(cmd, capture_output=True, encoding="utf-8", errors="replace", timeout=90, cwd=cwd,
                               stdin=subprocess.DEVNULL)
        return p.returncode, p.stdout, p.stderr
    except (OSError, subprocess.TimeoutExpired) as exc:
        return 1, "", str(exc)


def check_place(place: Path, label: str, current: str) -> None:
    found = {n: place / n for n in NAMES if (place / n).exists() or (place / n).is_symlink()}
    if not found:
        return
    seen.append(place)
    older = "older location" in label
    fix = ("Remove them by hand, or run scripts/install.sh" if older else
           "Run scripts/install.sh antigravity" if "config" in place.parts else "Run scripts/install.sh")
    broken = [n for n, p in found.items() if not (p / "SKILL.md").is_file()]
    old = {n: version_of(p) for n, p in found.items() if n not in broken and version_of(p) != current}
    missing = [n for n in NAMES if n not in found]
    where = f"{place} ({label})"
    if broken:
        report(False, f"{where}: broken: {', '.join(broken)}. {fix}")
    if old:
        report(False, f"{where}: not version {current}: " + ", ".join(f"{n} {v}" for n, v in old.items()) + f". {fix}")
    if missing and not older:
        report(False, f"{where}: missing {', '.join(missing)}. {fix}")
    if not (broken or old or (missing and not older)):
        report(True, f"{where}: {len(found)} skills, version {current}")
    if older:
        report(None, f"{place}: no longer needed. scripts/install.sh with no arguments cleans it up")


def check_claude(current: str) -> None:
    if not shutil.which("claude"):
        return
    # Skills uploaded to claude.ai are synced here and load next to the local ones.
    uploaded = {}
    for name in NAMES:
        for md in (HOME / ".claude/plugins/synced").glob(f"*/{name}*/**/SKILL.md"):
            if md.parent.name == name or md.parent.name.startswith(f"{name}~"):
                uploaded[name] = version_of(md.parent)
    old = {n: v for n, v in uploaded.items() if v != current}
    if old:
        report(False, f"claude.ai uploads: {len(old)} are not version {current} "
                      f"(found {', '.join(sorted(set(old.values())))}) and load next to the current ones. "
                      "Delete them in claude.ai, or run scripts/package.sh and upload the new zips")
    elif uploaded:
        report(True, f"claude.ai uploads: {len(uploaded)} skills, version {current}")
    code, out, err = run("claude", "plugin", "validate", str(ROOT))
    version = run("claude", "--version")[1].split()
    report(code == 0, f"Claude Code {version[0] if version else '?'}: plugin validate "
                      + ("passed" if code == 0 else "failed:\n" + (out + err).strip()))


def check_codex() -> None:
    if not shutil.which("codex"):
        return
    version = (run("codex", "--version")[1].split() or ["?"])[-1]
    # Prints what the model would see, without calling it. A debug command, so it may change.
    code, out, _ = run("codex", "debug", "prompt-input", "hello")
    try:
        text = json.dumps(json.loads(out)).replace("\\n", "\n")
    except json.JSONDecodeError:
        report(None, f"Codex {version}: could not list its skills (exit {code}). Check by hand with /skills")
        return
    lines = {n: re.findall(rf"^- (?:[\w-]+:)?{n}: (.*)$", text, re.M) for n in NAMES}
    missing = [n for n, hits in lines.items() if not hits]
    twice = [n for n, hits in lines.items() if len(hits) > 1]
    if missing:
        report(False, f"Codex {version}: does not list {', '.join(missing)}")
    if twice:
        report(False, f"Codex {version}: lists twice: {', '.join(twice)}. Remove the extra copy")
    if not (missing or twice):
        report(True, f"Codex {version}: lists {len(NAMES)} skills once each")
    if any(hit.startswith("(file:") for hits in lines.values() for hit in hits):
        report(None, f"Codex {version}: shows the model skill names without descriptions, so call skills by "
                     "name (\"use pd-design-lead\"), or set omit_skill_descriptions = false under [features] "
                     "in ~/.codex/config.toml")


def main() -> int:
    current = version_of(SKILLS / "pd-foundations")
    print(f"pd-design-team {current} at {ROOT}\n")
    for place, label in PLACES.items():
        check_place(place, label, current)
    if not seen:
        report(None, "no skills installed by scripts/install.sh. Fine if you use the Claude Code plugin")
    check_claude(current)
    check_codex()
    print(f"\n{problems} to fix" if problems else "\nnothing to fix")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.stdout.reconfigure(errors="replace")  # an ASCII terminal should not crash the report
    sys.exit(main())
