#!/usr/bin/env python3
"""Verify one Subresource Integrity value against a downloaded artifact."""

import base64
import binascii
import hashlib
import sys
from pathlib import Path


def main() -> int:
    if len(sys.argv) != 3:
        print("Usage: verify-sri.py <integrity> <artifact>", file=sys.stderr)
        return 2

    integrity, artifact = sys.argv[1:]
    algorithm, separator, encoded_digest = integrity.partition("-")
    if not separator or algorithm not in {"sha256", "sha384", "sha512"}:
        print("Unsupported or malformed SRI value", file=sys.stderr)
        return 2

    try:
        expected_digest = base64.b64decode(encoded_digest, validate=True)
    except (binascii.Error, ValueError):
        print("Malformed SRI digest", file=sys.stderr)
        return 2

    digest = hashlib.new(algorithm)
    with Path(artifact).open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)

    if digest.digest() != expected_digest:
        print("Downloaded artifact does not match the configured SRI", file=sys.stderr)
        return 1

    print(f"SRI verified ({algorithm})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
