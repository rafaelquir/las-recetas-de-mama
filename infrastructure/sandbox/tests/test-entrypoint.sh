#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
sandbox_dir="$(cd -- "$script_dir/.." && pwd)"
sandboxctl="$sandbox_dir/scripts/sandboxctl"
entrypoint="$sandbox_dir/sandbox-entrypoint.py"
temp_dir="$(mktemp -d "${TMPDIR:-/tmp}/recetas-entrypoint-test.XXXXXX")"
trap 'rm -rf -- "$temp_dir"' EXIT

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

workspace_id='EntryPoint_Test'
project_name="$("$sandboxctl" project-name "$workspace_id")"
volume_root="$temp_dir/workspace-volume"
mkdir -p "$volume_root"

code_root="$(SANDBOX_WORKSPACE_ID="$workspace_id" SANDBOX_PROJECT_NAME="$project_name" SANDBOX_CODE_VOLUME="$volume_root" "$entrypoint" /bin/sh -c 'printf "%s" "$SANDBOX_CODE_ROOT"')"
[[ "$code_root" == "$volume_root/project" ]] || fail 'unseeded volumes must select the isolated project path'

mkdir -p "$volume_root/project/.git"
code_root="$(SANDBOX_WORKSPACE_ID="$workspace_id" SANDBOX_PROJECT_NAME="$project_name" SANDBOX_CODE_VOLUME="$volume_root" "$entrypoint" /bin/sh -c 'printf "%s" "$SANDBOX_CODE_ROOT"')"
[[ "$code_root" == "$volume_root/project" ]] || fail 'new project directory must be selected when a Git marker exists'

rm -rf -- "$volume_root/project"
mkdir -p "$volume_root/.git"
code_root="$(SANDBOX_WORKSPACE_ID="$workspace_id" SANDBOX_PROJECT_NAME="$project_name" SANDBOX_CODE_VOLUME="$volume_root" "$entrypoint" /bin/sh -c 'printf "%s" "$SANDBOX_CODE_ROOT"')"
[[ "$code_root" == "$volume_root" ]] || fail 'legacy .git marker must select the legacy checkout root for later validation'

if SANDBOX_WORKSPACE_ID='../unsafe' SANDBOX_PROJECT_NAME="$project_name" SANDBOX_CODE_VOLUME="$volume_root" "$entrypoint" /bin/true >/dev/null 2>&1; then
  fail 'entrypoint must reject path traversal workspace IDs'
fi

if SANDBOX_WORKSPACE_ID="$workspace_id" SANDBOX_PROJECT_NAME='sandbox-recetas-wrong' SANDBOX_CODE_VOLUME="$volume_root" "$entrypoint" /bin/true >/dev/null 2>&1; then
  fail 'entrypoint must reject a Compose project name that does not match the workspace ID'
fi

if env -u SANDBOX_WORKSPACE_ID SANDBOX_PROJECT_NAME="$project_name" SANDBOX_CODE_VOLUME="$volume_root" "$entrypoint" /bin/true >/dev/null 2>&1; then
  fail 'entrypoint must reject an incomplete workspace identity'
fi

printf 'PASS: entrypoint validates workspace identity and preserves legacy volume layout\n'
