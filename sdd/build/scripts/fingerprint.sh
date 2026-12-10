#!/usr/bin/env bash
# Prints one hash for the state of the code: HEAD, every uncommitted change and
# every untracked file, leaving out the specs folder (ticking a box or writing
# a review must not change it). Same hash = same code.
#
# Usage: fingerprint.sh <specs-root>     run from anywhere inside the repo
set -euo pipefail

specs="${1:?usage: fingerprint.sh <specs-root, relative to the repo root>}"
cd "$(git rev-parse --show-toplevel)"
exclude=":(exclude)${specs%/}"

{
  git rev-parse HEAD
  git diff HEAD -- . "$exclude"
  git ls-files -z --others --exclude-standard -- . "$exclude" |
    while IFS= read -r -d '' f; do
      printf '%s\n' "$f"
      cat -- "$f"
    done
} | git hash-object --stdin
