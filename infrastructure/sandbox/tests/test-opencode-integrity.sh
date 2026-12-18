#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
sandbox_dir="$(cd -- "$script_dir/.." && pwd)"
verifier="$sandbox_dir/verify-sri.py"
temp_dir="$(mktemp -d "${TMPDIR:-/tmp}/recetas-sri-test.XXXXXX")"
trap 'rm -rf -- "$temp_dir"' EXIT

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

printf 'locked npm artifact bytes\n' > "$temp_dir/artifact.tgz"
sri="$(python3 -c 'import base64,hashlib,sys; print("sha512-"+base64.b64encode(hashlib.sha512(open(sys.argv[1],"rb").read()).digest()).decode())' "$temp_dir/artifact.tgz")"
python3 "$verifier" "$sri" "$temp_dir/artifact.tgz"

if python3 "$verifier" 'sha512-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA==' "$temp_dir/artifact.tgz" >/dev/null 2>&1; then
  fail 'SRI verifier must reject a digest that does not match the artifact'
fi

if python3 "$verifier" 'md5-AAAA' "$temp_dir/artifact.tgz" >/dev/null 2>&1; then
  fail 'SRI verifier must reject unsupported integrity algorithms'
fi

printf 'PASS: OpenCode artifact SRI verification accepts valid digests and rejects invalid ones\n'
