#!/usr/bin/env python3
"""Static repository hygiene checks that require only Python's standard library.

This optional helper does not execute MATLAB. It checks project structure,
function/file naming, accidental absolute paths, common temporary artifacts,
and the required README provenance notes.
"""

from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]

REQUIRED = [
    "README.md",
    "README_zh-CN.md",
    "LICENSE",
    "CITATION.cff",
    "setup.m",
    "run_tests.m",
    "config/default_config.m",
    "src/cipher/encrypt_4d_ndtd.m",
    "src/cipher/decrypt_4d_ndtd.m",
    "docs/PROJECT_AUDIT.md",
    "docs/PAPER_TO_CODE.md",
    "docs/IMPLEMENTATION_NOTES.md",
    "docs/EXPERIMENTS.md",
]

FORBIDDEN_PATH_PATTERNS = [
    re.compile(r"[A-Za-z]:\\\\Users\\\\", re.I),
    re.compile(r"/Users/[^/]+/"),
    re.compile(r"/home/[^/]+/"),
]

TEMP_SUFFIXES = {".asv", ".swp", ".swo", ".tmp", ".bak", ".pyc"}

EN_NOTE = (
    "Due to various factors, including personnel changes, laboratory relocation, "
    "and equipment damage"
)
ZH_NOTE = "本开源代码受人员变动、实验室搬迁、设备损坏等多种因素影响"


def fail(messages: list[str], message: str) -> None:
    messages.append(message)


def main() -> int:
    errors: list[str] = []

    for rel in REQUIRED:
        if not (ROOT / rel).is_file():
            fail(errors, f"Missing required file: {rel}")

    for path in ROOT.rglob("*"):
        if not path.is_file():
            continue
        rel = path.relative_to(ROOT)
        if path.suffix.lower() in TEMP_SUFFIXES:
            fail(errors, f"Temporary file should not be committed: {rel}")

        if path.suffix.lower() in {".m", ".md", ".yml", ".yaml", ".cff"}:
            text = path.read_text(encoding="utf-8", errors="replace")
            for pattern in FORBIDDEN_PATH_PATTERNS:
                if pattern.search(text):
                    fail(errors, f"Possible machine-specific absolute path in {rel}")

        if path.suffix.lower() == ".m":
            text = path.read_text(encoding="utf-8", errors="replace")
            first = next((line.strip() for line in text.splitlines() if line.strip()), "")
            match = re.match(r"function(?:\s+\[[^\]]+\]|\s+\w+)?\s*=\s*(\w+)\s*\(|function\s+(\w+)\s*\(", first)
            if match:
                name = next(group for group in match.groups() if group)
                if name != path.stem:
                    fail(errors, f"Function/file mismatch: {rel} defines {name}")
            else:
                fail(errors, f"Could not recognize first function declaration in {rel}: {first}")

            lines = text.splitlines()
            if len(lines) < 2 or not lines[1].lstrip().startswith("%"):
                fail(errors, f"Missing leading MATLAB help comment in {rel}")

    readme = (ROOT / "README.md").read_text(encoding="utf-8", errors="replace")
    readme_zh = (ROOT / "README_zh-CN.md").read_text(encoding="utf-8", errors="replace")
    if EN_NOTE not in readme:
        fail(errors, "English README is missing the required provenance note.")
    if ZH_NOTE not in readme_zh:
        fail(errors, "Chinese README is missing the required provenance note.")

    if errors:
        print("Repository check FAILED:")
        for item in errors:
            print(f"  - {item}")
        return 1

    m_count = sum(1 for _ in ROOT.rglob("*.m"))
    print(f"Repository check passed: {m_count} MATLAB files inspected.")
    print("Note: this is a static hygiene check; it does not replace MATLAB run_tests.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
