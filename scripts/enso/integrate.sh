#!/usr/bin/env bash
# Regenerate the Zen and Glide integration and prepare engine/ for a build.
#
# Run after sync-zen.sh, after sync-glide.sh, or after changing the Glide patch
# groups. Re-downloads Firefox when surfer.json names a version engine/ was not
# set up from, rebuilds the vendor branches, exports the merged patches into
# src/, then hands off to prepare-engine.sh to import them.
#
# When vendor-branches.sh stops on a conflict, resolve it in engine/, commit
# there, and re-run this script. rerere records the resolution on that commit
# and replays it from then on.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT/scripts/enso/lib.sh"
cd "$ROOT"

ensure_engine

bash scripts/enso/vendor-branches.sh
bash scripts/enso/export-patches.sh
bash scripts/enso/prepare-engine.sh

echo
echo "next: enso-build"
