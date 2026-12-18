#!/usr/bin/env bash
set -euo pipefail

verify_unreachable_commit_rejected() {
  local repo_root="$1" sandboxctl="$2" workspace_id="$3" scratch_dir="$4"
  local scratch_repo="$scratch_dir/dangling-host" scratch_ctl parent tree dangling_commit refs output status
  local host_status_before host_status_after

  host_status_before="$(git -C "$repo_root" status --porcelain=v1 --untracked-files=all)"
  git clone --shared --quiet "$repo_root" "$scratch_repo"
  git -C "$scratch_repo" config user.name 'Sandbox Sync Test'
  git -C "$scratch_repo" config user.email 'sandbox-sync-test@example.invalid'
  parent="$(git -C "$scratch_repo" rev-parse --verify 'HEAD^{commit}')"
  tree="$(git -C "$scratch_repo" rev-parse --verify 'HEAD^{tree}')"
  dangling_commit="$(printf 'unreferenced sync candidate\n' | git -C "$scratch_repo" commit-tree "$tree" -p "$parent")"
  git -C "$scratch_repo" cat-file -e "${dangling_commit}^{commit}"
  refs="$(git -C "$scratch_repo" for-each-ref --contains="$dangling_commit" --format='%(refname)' refs/heads refs/tags)"
  [[ -z "$refs" ]] || { printf 'FAIL: test fixture unexpectedly has a branch or tag reaching the dangling commit\n' >&2; return 1; }
  mkdir -p "$scratch_repo/infrastructure/sandbox/scripts"
  scratch_ctl="$scratch_repo/infrastructure/sandbox/scripts/sandboxctl"
  ln -s "$sandboxctl" "$scratch_ctl"

  if output="$("$scratch_ctl" sync-in "$workspace_id" "$dangling_commit" 2>&1)"; then
    printf 'FAIL: sync-in accepted a commit unreachable from every local branch and tag\n' >&2
    return 1
  else
    status=$?
  fi
  [[ "$status" -eq 2 && "$output" == *'not reachable from a local branch or tag'* ]] || {
    printf 'FAIL: dangling commit was rejected for an unexpected reason (exit %s)\n' "$status" >&2
    return 1
  }
  host_status_after="$(git -C "$repo_root" status --porcelain=v1 --untracked-files=all)"
  [[ "$host_status_after" == "$host_status_before" ]] || { printf 'FAIL: dangling-commit check changed the host checkout\n' >&2; return 1; }
  printf 'PASS: sync-in rejects dangling commits in an isolated scratch repository\n'
}

if [[ $# -eq 2 && "$1" == --unreachable-commit-only ]]; then
  script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
  sandbox_dir="$(cd -- "$script_dir/.." && pwd)"
  repo_root="$(cd -- "$sandbox_dir/../.." && pwd)"
  sandboxctl="$sandbox_dir/scripts/sandboxctl"
  workspace_id="$2"
  temp_dir="$(mktemp -d "${TMPDIR:-/tmp}/recetas-dangling-test.XXXXXX")"
  trap 'rm -rf -- "$temp_dir"' EXIT
  verify_unreachable_commit_rejected "$repo_root" "$sandboxctl" "$workspace_id" "$temp_dir"
  exit 0
fi

if [[ $# -ne 2 ]]; then
  printf 'Usage: %s <existing-workspace-id> <secondary-workspace-id>\n' "$0" >&2
  exit 2
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
sandbox_dir="$(cd -- "$script_dir/.." && pwd)"
repo_root="$(cd -- "$sandbox_dir/../.." && pwd)"
sandboxctl="$sandbox_dir/scripts/sandboxctl"
primary_id="$1"
secondary_id="$2"
[[ "$("$sandboxctl" project-name "$primary_id")" != "$("$sandboxctl" project-name "$secondary_id")" ]] || {
  printf 'FAIL: workspace IDs must select distinct Compose projects\n' >&2
  exit 1
}

temp_dir="$(mktemp -d "${TMPDIR:-/tmp}/recetas-sync-test.XXXXXX")"
primary_marker='.sandbox-sync-primary-probe'
secondary_marker='.sandbox-sync-secondary-probe'
primary_dirty_marker='.sandbox-sync-dirty-probe'
primary_marked=0
secondary_marked=0
primary_dirty_marked=0
secondary_started=0

cleanup() {
  if (( primary_marked )); then
    "$sandboxctl" exec "$primary_id" -- rm -f "$primary_marker" >/dev/null 2>&1 || true
  fi
  if (( primary_dirty_marked )); then
    "$sandboxctl" exec "$primary_id" -- rm -f "$primary_dirty_marker" >/dev/null 2>&1 || true
  fi
  if (( secondary_marked )); then
    "$sandboxctl" exec "$secondary_id" -- rm -f "$secondary_marker" >/dev/null 2>&1 || true
  fi
  if (( secondary_started )); then
    "$sandboxctl" stop "$secondary_id" >/dev/null 2>&1 || true
  fi
  rm -rf -- "$temp_dir"
}
trap cleanup EXIT

verify_unreachable_commit_rejected "$repo_root" "$sandboxctl" "$primary_id" "$temp_dir"

verify_bundle_fast_forward_semantics() {
  local source_repo="$temp_dir/ff-source" target_repo="$temp_dir/ff-target"
  local bundle_ref base_commit next_commit third_commit bundle_head diverged_commit

  git -c init.defaultBranch=main init --quiet "$source_repo"
  git -C "$source_repo" config user.name 'Sandbox Test'
  git -C "$source_repo" config user.email 'sandbox-test@example.invalid'
  printf 'base\n' > "$source_repo/probe.txt"
  git -C "$source_repo" add -- probe.txt
  git -C "$source_repo" -c core.hooksPath=/dev/null commit --quiet -m 'base'
  base_commit="$(git -C "$source_repo" rev-parse HEAD)"
  git clone --quiet --no-hardlinks --branch main "$source_repo" "$target_repo"

  printf 'forward\n' > "$source_repo/probe.txt"
  git -C "$source_repo" add -- probe.txt
  git -C "$source_repo" -c core.hooksPath=/dev/null commit --quiet -m 'forward'
  next_commit="$(git -C "$source_repo" rev-parse HEAD)"
  bundle_ref="refs/sandboxctl/test-sync/$$"
  git -C "$source_repo" update-ref "$bundle_ref" "$next_commit" ""
  git -C "$source_repo" bundle create --quiet "$temp_dir/forward.bundle" "$bundle_ref"
  git -C "$target_repo" fetch --no-tags "$temp_dir/forward.bundle" "$bundle_ref" >/dev/null
  bundle_head="$(git -C "$target_repo" rev-parse --verify 'FETCH_HEAD^{commit}')"
  [[ "$bundle_head" == "$next_commit" ]] || { printf 'FAIL: bundle fetch did not resolve the requested forward commit\n' >&2; exit 1; }
  git -C "$target_repo" merge-base --is-ancestor "$base_commit" "$bundle_head" || { printf 'FAIL: expected a fast-forward ancestor relationship\n' >&2; exit 1; }
  git -C "$target_repo" -c core.hooksPath=/dev/null merge --ff-only --no-edit "$bundle_head" >/dev/null
  [[ "$(git -C "$target_repo" rev-parse HEAD)" == "$next_commit" ]] || { printf 'FAIL: fast-forward did not update the scratch target commit\n' >&2; exit 1; }

  printf 'divergent\n' > "$target_repo/probe.txt"
  git -C "$target_repo" add -- probe.txt
  git -C "$target_repo" -c core.hooksPath=/dev/null commit --quiet -m 'divergent'
  diverged_commit="$(git -C "$target_repo" rev-parse HEAD)"
  printf 'host-next\n' > "$source_repo/probe.txt"
  git -C "$source_repo" add -- probe.txt
  git -C "$source_repo" -c core.hooksPath=/dev/null commit --quiet -m 'host-next'
  third_commit="$(git -C "$source_repo" rev-parse HEAD)"
  git -C "$source_repo" update-ref "$bundle_ref" "$third_commit" "$next_commit"
  git -C "$source_repo" bundle create --quiet "$temp_dir/divergent.bundle" "$bundle_ref"
  git -C "$target_repo" fetch --no-tags "$temp_dir/divergent.bundle" "$bundle_ref" >/dev/null
  bundle_head="$(git -C "$target_repo" rev-parse --verify 'FETCH_HEAD^{commit}')"
  [[ "$bundle_head" == "$third_commit" ]] || { printf 'FAIL: bundle fetch did not resolve the requested divergent commit\n' >&2; exit 1; }
  if git -C "$target_repo" merge-base --is-ancestor HEAD "$bundle_head"; then
    printf 'FAIL: divergent scratch history was incorrectly classified as fast-forwardable\n' >&2
    exit 1
  fi
  [[ "$(git -C "$target_repo" rev-parse HEAD)" == "$diverged_commit" ]] || { printf 'FAIL: divergence check changed the scratch target commit\n' >&2; exit 1; }
  git -C "$source_repo" update-ref -d "$bundle_ref" "$third_commit"
  printf 'PASS: fast-forward and divergent bundle semantics in isolated scratch repositories\n'
}

host_status_before="$(git -C "$repo_root" status --porcelain=v1 --untracked-files=all)"
host_commit="$(git -C "$repo_root" rev-parse --verify 'HEAD^{commit}')"
host_branch="$(git -C "$repo_root" branch --show-current)"
[[ -n "$host_branch" ]] || { printf 'FAIL: source checkout is detached\n' >&2; exit 1; }
secondary_project="$("$sandboxctl" project-name "$secondary_id")"
existing_secondary_volumes="$(docker volume ls --filter "label=com.docker.compose.project=$secondary_project" --format '{{.Name}}')"
existing_secondary_containers="$(docker ps -a --filter "label=com.docker.compose.project=$secondary_project" --format '{{.ID}}')"
[[ -z "$existing_secondary_volumes" && -z "$existing_secondary_containers" ]] || {
  printf 'FAIL: secondary workspace identity already has Docker resources; refusing to reuse or alter them\n' >&2
  exit 1
}

"$sandboxctl" sync-status "$primary_id"
primary_code_root="$("$sandboxctl" code-root "$primary_id")"
if "$sandboxctl" exec "$primary_id" -- test -e "$primary_code_root/$primary_dirty_marker" >/dev/null 2>&1; then
  printf 'FAIL: primary workspace already contains the reserved dirty-state marker; preserving it\n' >&2
  exit 1
fi
"$sandboxctl" exec "$primary_id" -- sh -eu -c 'printf "dirty-probe\n" > "$1/$2"' sh "$primary_code_root" "$primary_dirty_marker"
primary_dirty_marked=1
if "$sandboxctl" sync-in "$primary_id" "$host_branch" >/dev/null 2>&1; then
  printf 'FAIL: sync-in must reject a dirty sandbox checkout\n' >&2
  exit 1
fi
[[ "$("$sandboxctl" exec "$primary_id" -- cat "$primary_code_root/$primary_dirty_marker")" == dirty-probe ]] || {
  printf 'FAIL: rejected sync-in changed the dirty workspace marker\n' >&2
  exit 1
}
"$sandboxctl" exec "$primary_id" -- rm -f "$primary_dirty_marker"
primary_dirty_marked=0
"$sandboxctl" sync-in "$primary_id" "$host_branch"
primary_commit="$("$sandboxctl" exec "$primary_id" -- git rev-parse HEAD)"
[[ "$primary_commit" == "$host_commit" ]] || { printf 'FAIL: host-to-sandbox ref differs (%s != %s)\n' "$primary_commit" "$host_commit" >&2; exit 1; }

if "$sandboxctl" exec "$primary_id" -- test -e "$primary_marker" >/dev/null 2>&1; then
  printf 'FAIL: primary workspace already contains the reserved test marker; preserving it\n' >&2
  exit 1
fi
if "$sandboxctl" exec "$secondary_id" -- test -e "$secondary_marker" >/dev/null 2>&1; then
  printf 'FAIL: secondary workspace already contains the reserved test marker; preserving it\n' >&2
  exit 1
fi

"$sandboxctl" up "$secondary_id"
secondary_started=1
secondary_code_root="$("$sandboxctl" code-root "$secondary_id")"
[[ "$primary_code_root" != "$secondary_code_root" ]] || { printf 'FAIL: workspace code roots are not independent\n' >&2; exit 1; }
"$sandboxctl" sync-in "$secondary_id" "$host_branch"
secondary_commit="$("$sandboxctl" exec "$secondary_id" -- git rev-parse HEAD)"
[[ "$secondary_commit" == "$host_commit" ]] || { printf 'FAIL: new-layout workspace differs from the authorized host ref\n' >&2; exit 1; }

primary_project="$("$sandboxctl" project-name "$primary_id")"
primary_volumes="$(docker volume ls --filter "label=com.docker.compose.project=$primary_project" --format '{{.Name}}' | sort)"
secondary_volumes="$(docker volume ls --filter "label=com.docker.compose.project=$secondary_project" --format '{{.Name}}' | sort)"
[[ -n "$primary_volumes" && -n "$secondary_volumes" && "$primary_volumes" != "$secondary_volumes" ]] || {
  printf 'FAIL: project volumes are missing or shared\n' >&2
  exit 1
}

"$sandboxctl" exec "$primary_id" -- sh -eu -c 'printf "primary-only\n" > "$1/$2"' sh "$primary_code_root" "$primary_marker"
primary_marked=1
"$sandboxctl" exec "$secondary_id" -- sh -eu -c 'printf "secondary-only\n" > "$1/$2"' sh "$secondary_code_root" "$secondary_marker"
secondary_marked=1

if "$sandboxctl" exec "$secondary_id" -- test -e "$secondary_code_root/$primary_marker" >/dev/null 2>&1; then
  printf 'FAIL: secondary workspace can see primary workspace data\n' >&2
  exit 1
fi
if "$sandboxctl" exec "$primary_id" -- test -e "$primary_code_root/$secondary_marker" >/dev/null 2>&1; then
  printf 'FAIL: primary workspace can see secondary workspace data\n' >&2
  exit 1
fi

"$sandboxctl" export-patch "$secondary_id" > "$temp_dir/sandbox.patch"
[[ -s "$temp_dir/sandbox.patch" ]] || { printf 'FAIL: sandbox export patch is empty\n' >&2; exit 1; }
git clone --quiet --no-hardlinks --branch "$host_branch" "$repo_root" "$temp_dir/host-review"
git -C "$temp_dir/host-review" apply --check "$temp_dir/sandbox.patch"
git -C "$temp_dir/host-review" apply "$temp_dir/sandbox.patch"
test "$(<"$temp_dir/host-review/$secondary_marker")" = secondary-only
verify_bundle_fast_forward_semantics
[[ "$(git -C "$repo_root" status --porcelain=v1 --untracked-files=all)" == "$host_status_before" ]] || {
  printf 'FAIL: exporting the sandbox changed the host checkout\n' >&2
  exit 1
}

printf 'PASS: source bundle sync, independent workspace volumes, and review-only patch export\n'
