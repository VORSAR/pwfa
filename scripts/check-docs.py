#!/usr/bin/env python3
"""Validate document links and stable filenames under the PWFA change policy.

The [requirements matrix](../docs/verification/requirements-matrix.md) uses relative
links to connect architecture choices to mathematical contracts and their evidence.
The [change policy](../CONTRIBUTING.md) keeps document names stable across revisions.
"""
from pathlib import Path
from subprocess import check_output
from urllib.parse import unquote
import os
import re
import sys

root = Path(__file__).resolve().parents[1]
errors = []
tracked_and_unignored = check_output(
    ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard", "--", "*.md"],
    cwd=root,
    text=True,
)
markdown_paths = (root / path for path in tracked_and_unignored.split("\0") if path)
md_files = sorted(path for path in markdown_paths if path.is_file())
# A link from a tracked document must lead to a tracked file. A target that exists only
# in the working tree passes on the author's machine and breaks for every other reader.
tracked = {path for path in check_output(
    ["git", "ls-files", "-z", "--cached"], cwd=root, text=True
).split("\0") if path}
tracked_dirs = {parent.as_posix() for path in tracked for parent in Path(path).parents}
# Reports received from outside reviewers stay out of the repository until the owner
# decides where they belong. The shared conversation cites them by filename.
held_outside = {"joint-effort/PWFA-Recall.pdf", "joint-effort/PWFA-Followup.pdf"}
versioned = re.compile(r"(?:^|[-_.])v\d+\.\d+(?:\.\d+)?(?=[-_.]|$)", re.I)
link_pattern = re.compile(r"(?<!!)\[[^\]]+\]\(([^)]+)\)")
for file in md_files:
    rel = file.relative_to(root)
    if versioned.search(rel.name):
        errors.append(f"{rel}: version number in document filename")
    text = file.read_text(encoding="utf-8")
    # Preserve the historical snapshot byte-for-byte; its missing newline predates this checker.
    if rel != Path("docs/history/recovery-original.md") and text and not text.endswith("\n"):
        errors.append(f"{rel}: missing final newline")
    for link in link_pattern.findall(text):
        target = link.strip().split(" ", 1)[0].strip("<>")
        if not target or target.startswith(("#", "http:", "https:", "mailto:")):
            continue
        target = unquote(target.split("#", 1)[0])
        if not target:
            continue
        key = Path(os.path.normpath(rel.parent / target)).as_posix()
        if key in held_outside:
            continue
        if not (file.parent / target).exists():
            errors.append(f"{rel}: broken relative link -> {target}")
        elif rel.as_posix() in tracked and key not in tracked and key not in tracked_dirs:
            errors.append(f"{rel}: link to a file that is not in the repository -> {target}")
if errors:
    for error in errors:
        print("ERROR:", error)
    sys.exit(1)
print(f"Documentation checks passed: {len(md_files)} Markdown files")
