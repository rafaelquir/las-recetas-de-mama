#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  printf 'Usage: %s <workspace-id>\n' "$0" >&2
  exit 2
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
sandbox_dir="$(cd -- "$script_dir/.." && pwd)"
workspace_id="$1"
sandboxctl="$sandbox_dir/scripts/sandboxctl"
project_name="$("$sandboxctl" project-name "$workspace_id")"
compose_file="$sandbox_dir/compose.yaml"
export COMPOSE_PROJECT_NAME="$project_name"
export SANDBOX_WORKSPACE_ID="$workspace_id"
temp_dir="$(mktemp -d "${TMPDIR:-/tmp}/recetas-sandbox-test.XXXXXX")"
probe_path=/workspace/.sandbox-persistence-probe
probe_written=0
cleanup() {
  if (( probe_written )); then
    docker compose --project-name "$project_name" --file "$compose_file" run --rm --no-deps --entrypoint sh workspace -eu -c '
      path=$1
      if [ -f "$path" ] && [ "$(cat "$path")" = "phase-01c.2-persistence-probe" ]; then
        rm -f -- "$path"
      fi
    ' sandbox-persistence-cleanup "$probe_path" >/dev/null 2>&1 || true
  fi
  rm -rf -- "$temp_dir"
}
trap cleanup EXIT

container_id="$(docker compose --project-name "$project_name" --file "$compose_file" ps --quiet workspace)"
[[ -n "$container_id" ]] || { printf 'FAIL: run sandboxctl up %s first\n' "$workspace_id" >&2; exit 1; }
if docker exec "$container_id" test -e "$probe_path"; then
  printf 'FAIL: reserved persistence probe already exists; preserving it\n' >&2
  exit 1
fi

docker exec "$container_id" sh -eu -c 'printf "phase-01c.2-persistence-probe\n" > "$1"; sha256sum "$1"' sh "$probe_path" > "$temp_dir/before.sha256"
probe_written=1
before="$(awk '{print $1}' "$temp_dir/before.sha256")"
[[ "$before" =~ ^[0-9a-f]{64}$ ]] || { printf 'FAIL: could not calculate pre-recreation SHA-256\n' >&2; exit 1; }

"$sandboxctl" down "$workspace_id"
"$sandboxctl" up "$workspace_id"

container_id="$(docker compose --project-name "$project_name" --file "$compose_file" ps --quiet workspace)"
[[ -n "$container_id" ]] || { printf 'FAIL: workspace did not return after recreation\n' >&2; exit 1; }
after="$(docker exec "$container_id" sha256sum "$probe_path" | awk '{print $1}')"
[[ "$before" == "$after" ]] || { printf 'FAIL: persistent code volume changed (%s != %s)\n' "$before" "$after" >&2; exit 1; }

docker exec "$container_id" rm -f -- "$probe_path"
probe_written=0
"$script_dir/validate-runtime.sh" "$workspace_id"
printf 'PASS: workspace data survived container recreation (SHA-256 %s)\n' "$after"
printf 'The test workspace remains running; named volumes are preserved.\n'
