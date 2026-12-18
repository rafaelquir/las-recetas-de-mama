#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  printf 'Usage: %s <fresh-workspace-id>\n' "$0" >&2
  exit 2
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
sandbox_dir="$(cd -- "$script_dir/.." && pwd)"
repo_root="$(cd -- "$sandbox_dir/../.." && pwd)"
sandboxctl="$sandbox_dir/scripts/sandboxctl"
compose_file="$sandbox_dir/compose.yaml"
workspace_id="$1"
project_name="$("$sandboxctl" project-name "$workspace_id")"
volume_name="${project_name}_code"
source_branch="$(git -C "$repo_root" branch --show-current)"
source_commit="$(git -C "$repo_root" rev-parse --verify 'HEAD^{commit}')"
existing_volumes="$(docker volume ls --filter "label=com.docker.compose.project=$project_name" --format '{{.Name}}')"
existing_containers="$(docker ps -a --filter "label=com.docker.compose.project=$project_name" --format '{{.ID}}')"
[[ -n "$source_branch" ]] || { printf 'FAIL: source checkout is detached\n' >&2; exit 1; }
if [[ -n "$existing_volumes" || -n "$existing_containers" ]]; then
  printf 'FAIL: refusing to reuse existing Docker resources for the seed-recovery test ID\n' >&2
  exit 1
fi

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

if docker volume inspect "$volume_name" >/dev/null 2>&1; then
  fail "refusing to alter existing test volume $volume_name; supply a fresh workspace ID"
fi

export COMPOSE_PROJECT_NAME="$project_name"
export SANDBOX_WORKSPACE_ID="$workspace_id"

docker compose --project-name "$project_name" --file "$compose_file" run --rm --no-deps --entrypoint sh workspace -eu -c '
  stage=/workspace/.sandbox-seed.interrupted-test
  mkdir -p "$stage"
  printf "schema=1\nstate=initializing\nworkspace_id=%s\nproject_name=%s\nrepository=https://github.com/rafaelquir/las-recetas-de-mama.git\nsource_branch=%s\nsource_commit=%s\n" \
    "$SANDBOX_WORKSPACE_ID" "$SANDBOX_PROJECT_NAME" "$1" "$2" > "$stage/seed-manifest"
  printf "preserve-this-partial-state\n" > "$stage/partial-sentinel"
' sandbox-seed-interruption "$source_branch" "$source_commit"

if "$sandboxctl" up "$workspace_id" >/dev/null 2>&1; then
  fail 'ordinary up must refuse a partial seed and ask for explicit recovery'
fi

if docker volume inspect "$volume_name" >/dev/null 2>&1; then
  :
else
  fail 'the seed-recovery test volume must be preserved after refusal'
fi

if ! docker compose --project-name "$project_name" --file "$compose_file" run --rm --no-deps --entrypoint sh workspace -eu -c '
  test -f /workspace/.sandbox-seed.interrupted-test/partial-sentinel
  test "$(cat /workspace/.sandbox-seed.interrupted-test/partial-sentinel)" = preserve-this-partial-state
'; then
  fail 'partial seed contents were removed or changed'
fi

"$sandboxctl" recover-seed "$workspace_id"
"$script_dir/validate-runtime.sh" "$workspace_id"
container_id="$(docker compose --project-name "$project_name" --file "$compose_file" ps --quiet workspace)"
docker exec "$container_id" test -f /workspace/.sandbox-seed.interrupted-test/partial-sentinel
"$sandboxctl" stop "$workspace_id" >/dev/null
printf 'PASS: interrupted seed recovered into a new staging directory; old partial content and volumes were preserved\n'
