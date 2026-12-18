#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
sandboxctl="${script_dir}/../scripts/sandboxctl"
compose_file="${script_dir}/../compose.yaml"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

assert_eq() {
  local expected="$1"
  local actual="$2"
  local message="$3"
  [[ "$expected" == "$actual" ]] || fail "$message (expected '$expected', got '$actual')"
}

raw_id='Workspace_One'
digest="$(printf '%s' "$raw_id" | sha256sum | cut -c1-8)"
actual="$("$sandboxctl" project-name "$raw_id")"
assert_eq "sandbox-recetas-workspace-one-${digest}" "$actual" 'workspace ID normalization must be deterministic and append a stable hash'

actual="$("$sandboxctl" project-name 'A')"
digest="$(printf '%s' 'A' | sha256sum | cut -c1-8)"
assert_eq "sandbox-recetas-a-${digest}" "$actual" 'single-character workspace IDs must remain valid'

normalized_collision_a="$("$sandboxctl" project-name 'Workspace_One')"
normalized_collision_b="$("$sandboxctl" project-name 'workspace-one')"
[[ "$normalized_collision_a" != "$normalized_collision_b" ]] || fail 'distinct IDs with the same normalized slug must remain separate projects'

if "$sandboxctl" project-name '../other' >/dev/null 2>&1; then
  fail 'path separators must be rejected instead of escaping the workspace namespace'
fi

if "$sandboxctl" project-name '' >/dev/null 2>&1; then
  fail 'an empty workspace ID must be rejected'
fi

if env -u COMPOSE_PROJECT_NAME -u SANDBOX_WORKSPACE_ID docker compose --file "$compose_file" config --format json >/dev/null 2>&1; then
  fail 'direct Compose invocation must reject missing workspace identity instead of using shared defaults'
fi

if COMPOSE_PROJECT_NAME='Invalid/Project' SANDBOX_WORKSPACE_ID='valid-id' docker compose --file "$compose_file" config --format json >/dev/null 2>&1; then
  fail 'Compose must reject an invalid project name supplied outside sandboxctl'
fi

if "$sandboxctl" config '../invalid' >/dev/null 2>&1; then
  fail 'sandboxctl must reject an invalid workspace ID before rendering Compose configuration'
fi

if env -u COMPOSE_PROJECT_NAME -u SANDBOX_WORKSPACE_ID docker compose --file "$compose_file" config --format json >/dev/null 2>&1; then
  fail 'direct Compose invocation must reject missing workspace identity instead of using a shared default'
fi

config_json="$("$sandboxctl" config 'Workspace_One')"
printf '%s' "$config_json" | python3 -c '
import json
import sys

config = json.load(sys.stdin)
service = config["services"]["workspace"]
assert service["user"] == "10001:10001"
assert service["network_mode"] == "none"
assert service["read_only"] is True
assert service["init"] is True
assert service["cap_drop"] == ["ALL"]
assert "no-new-privileges:true" in service["security_opt"]
assert service.get("privileged", False) is False
assert "container_name" not in service
assert service.get("ports", []) == []
assert int(service["mem_limit"]) == 2 * 1024**3
assert int(service["memswap_limit"]) == 2 * 1024**3
assert int(service["pids_limit"]) == 512
assert float(service["cpus"]) == 2.0
assert service["logging"]["driver"] == "json-file"
assert service["logging"]["options"] == {"max-file": "3", "max-size": "10m"}
assert all(mount["type"] == "volume" for mount in service["volumes"])
assert all("docker.sock" not in mount["target"] for mount in service["volumes"])
assert config["name"].startswith("sandbox-recetas-")
'

printf 'PASS: workspace names are normalized, stable, and reject unsafe IDs\n'
