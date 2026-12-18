#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  printf 'Usage: %s <workspace-id>\n' "$0" >&2
  exit 2
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
sandbox_dir="$(cd -- "$script_dir/.." && pwd)"
repo_root="$(cd -- "$sandbox_dir/../.." && pwd)"
sandboxctl="$sandbox_dir/scripts/sandboxctl"
workspace_id="$1"
project_name="$("$sandboxctl" project-name "$workspace_id")"
compose_file="$sandbox_dir/compose.yaml"
export COMPOSE_PROJECT_NAME="$project_name"
export SANDBOX_WORKSPACE_ID="$workspace_id"
container_id="$(docker compose --project-name "$project_name" --file "$compose_file" ps --quiet workspace)"

[[ -n "$container_id" ]] || { printf 'FAIL: workspace container is not running\n' >&2; exit 1; }
source_commit="$(git -C "$repo_root" rev-parse --verify 'HEAD^{commit}')"

for attempt in {1..30}; do
  health="$(docker inspect --format '{{.State.Health.Status}}' "$container_id")"
  [[ "$health" == healthy ]] && break
  [[ "$health" != unhealthy ]] || { printf 'FAIL: container healthcheck reports unhealthy\n' >&2; exit 1; }
  sleep 2
done
[[ "$health" == healthy ]] || { printf 'FAIL: container healthcheck did not become healthy (status: %s)\n' "$health" >&2; exit 1; }

docker inspect "$container_id" | python3 -c '
import json
import subprocess
import sys

c = json.load(sys.stdin)[0]
h = c["HostConfig"]
project = sys.argv[1]
workspace_id = sys.argv[2]
assert c["Config"]["User"] == "10001:10001", c["Config"]["User"]
assert h["Privileged"] is False
assert h["ReadonlyRootfs"] is True
assert h["CapDrop"] == ["ALL"], h["CapDrop"]
assert "no-new-privileges:true" in h["SecurityOpt"], h["SecurityOpt"]
assert h["Memory"] == 2 * 1024**3, h["Memory"]
assert h["MemorySwap"] == 2 * 1024**3, h["MemorySwap"]
assert h["PidsLimit"] == 512, h["PidsLimit"]
assert h["NanoCpus"] == 2_000_000_000, h["NanoCpus"]
assert h["Init"] is True
assert h["NetworkMode"] == "none", h["NetworkMode"]
assert h.get("PidMode", "") != "host", h.get("PidMode")
assert h.get("IpcMode", "") != "host", h.get("IpcMode")
assert not h.get("PortBindings"), h.get("PortBindings")
assert h["RestartPolicy"]["Name"] == "unless-stopped"
assert h["LogConfig"]["Type"] == "json-file"
assert h["LogConfig"]["Config"] == {"max-file": "3", "max-size": "10m"}
mounts = c["Mounts"]
assert mounts and all(m["Type"] == "volume" for m in mounts), mounts
assert all("docker.sock" not in m["Destination"] for m in mounts), mounts
labels = c["Config"]["Labels"]
assert labels["com.las-recetas-de-mama.sandbox"] == "true"
assert labels["com.las-recetas-de-mama.workspace-id"] == workspace_id
assert labels["com.docker.compose.project"] == project
for mount in mounts:
    volume = json.loads(subprocess.check_output(["docker", "volume", "inspect", mount["Name"]], text=True))[0]
    volume_labels = volume["Labels"]
    assert volume_labels["com.las-recetas-de-mama.sandbox"] == "true", volume_labels
    assert volume_labels["com.las-recetas-de-mama.workspace-id"] == workspace_id, volume_labels
    assert volume_labels["com.docker.compose.project"] == project, volume_labels
image = json.loads(subprocess.check_output(["docker", "image", "inspect", c["Image"]], text=True))[0]
for key, value in (("org.opencontainers.image.title", "Las Recetas de Mamá development sandbox"),
                   ("org.opencontainers.image.description", "Isolated development toolchain; no application or credentials included"),
                   ("com.las-recetas-de-mama.sandbox", "true"),
                   ("com.las-recetas-de-mama.component", "development-sandbox")):
    assert image["Config"]["Labels"][key] == value
for env_var in ("GH_TOKEN", "GITHUB_TOKEN", "OPENAI_API_KEY", "ANTHROPIC_API_KEY"):
    assert not any(item.startswith(env_var + "=") for item in image["Config"]["Env"]), env_var
print("PASS: Docker runtime security and resource configuration")
' "$project_name" "$workspace_id"

docker exec "$container_id" sh -eu -c '
  expected_commit=$1
  test "$(id -u)" = 10001
  test "$(id -g)" = 10001
  test "$HOME" = /home/agent
  ! command -v sudo >/dev/null 2>&1
  test ! -S /var/run/docker.sock
  test -z "${GH_TOKEN+x}"
  test -z "${GITHUB_TOKEN+x}"
  test -z "${OPENAI_API_KEY+x}"
  test -z "${ANTHROPIC_API_KEY+x}"
  if touch /etc/sandbox-write-probe 2>/dev/null; then
    rm -f /etc/sandbox-write-probe
    exit 1
  fi
  if [ -e "$SANDBOX_CODE_VOLUME/.git" ]; then
    code_root="$SANDBOX_CODE_VOLUME"
  else
    code_root="$SANDBOX_CODE_VOLUME/project"
  fi
  test -d "$code_root/.git"
  test -w "$code_root"
  test -w /home/agent/.npm
  test -w /home/agent/.nuget/packages
  test -s /etc/ssl/certs/ca-certificates.crt
  test "$(git -C "$code_root" rev-parse HEAD)" = "$expected_commit"
  test "$(git -C "$code_root" remote get-url origin)" = https://github.com/rafaelquir/las-recetas-de-mama.git
  test -z "$(git -C "$code_root" status --porcelain)"
  printf "node="; node --version
  printf "npm="; npm --version
  printf "dotnet="; dotnet --version
  runtimes="$(dotnet --list-runtimes)"
  case "$runtimes" in
    *"Microsoft.AspNetCore.App 10."*) ;;
    *) printf "ASP.NET Core 10 runtime missing: %s\n" "$runtimes" >&2; exit 1 ;;
  esac
  printf "aspnet-runtimes=%s\n" "$runtimes"
  printf "git="; git --version
  printf "python="; python3 --version
  printf "curl="; curl --version | head -n1
  opencode_version="$(opencode --version 2>&1)"
  case "$opencode_version" in
    *PermissionDenied*|*Error*) printf "OpenCode failed: %s\n" "$opencode_version" >&2; exit 1 ;;
  esac
  case "$opencode_version" in
    *2.6.3*) ;;
    *) printf "Unexpected OpenCode version: %s\n" "$opencode_version" >&2; exit 1 ;;
  esac
  printf "opencode=%s\n" "$opencode_version"
' sandbox-runtime "$source_commit"

printf 'PASS: non-root identity, isolated filesystems, copied repository, and toolchain execution\n'
