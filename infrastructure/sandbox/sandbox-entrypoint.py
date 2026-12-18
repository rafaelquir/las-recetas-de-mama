#!/usr/bin/env python3
"""Validate the Compose workspace identity and select its code directory."""

import hashlib
import os
import re
import sys
from pathlib import Path
from typing import NoReturn


def fail(message: str) -> NoReturn:
    print(f"sandbox-entrypoint: {message}", file=sys.stderr)
    raise SystemExit(64)


workspace_id = os.environ.get("SANDBOX_WORKSPACE_ID", "")
project_name = os.environ.get("SANDBOX_PROJECT_NAME", "")
code_volume = Path(os.environ.get("SANDBOX_CODE_VOLUME", "/workspace"))

if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]{0,63}", workspace_id):
    fail("SANDBOX_WORKSPACE_ID is missing or invalid")

slug = workspace_id.lower().replace(".", "-").replace("_", "-")
slug = re.sub(r"-+", "-", slug).rstrip("-")[:24]
identity_hash = hashlib.sha256(workspace_id.encode("ascii")).hexdigest()[:8]
expected_project = f"sandbox-recetas-{slug}-{identity_hash}"
if project_name != expected_project:
    fail("SANDBOX_PROJECT_NAME does not match the validated workspace ID")

if not code_volume.is_absolute() or not code_volume.is_dir():
    fail("SANDBOX_CODE_VOLUME must be an existing absolute directory")

legacy_git = code_volume / ".git"
current_git = code_volume / "project" / ".git"


if legacy_git.exists():
    code_root = code_volume
elif current_git.exists():
    code_root = code_volume / "project"
else:
    code_root = code_volume / "project"

os.environ["SANDBOX_CODE_ROOT"] = str(code_root)
if len(sys.argv) < 2:
    fail("no workspace process was provided")
os.execvp(sys.argv[1], sys.argv[1:])
