#!/usr/bin/env bash
# Put engine/ in the state the build expects: pristine Firefox at the version
# surfer.json pins, with src/ imported over it and the overlay materialized.
#
# engine/ is reset to pristine before importing because surfer's import fails
# over an already-patched tree. Re-running is therefore safe, but the next
# build recompiles every file the reset touched.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT/scripts/enso/lib.sh"
ENGINE="$ROOT/engine"
cd "$ROOT"

ensure_engine

# Surfer applies patches as uncommitted changes on a branch named after
# surfer.json's "name". --discard-changes drops a previous import's changes.
git -C "$ENGINE" switch --quiet --discard-changes --force-create zen_browser "refs/heads/$(firefox_version)"
git -C "$ENGINE" clean -fdq

npm run import
bash scripts/enso/materialize-overlay.sh
