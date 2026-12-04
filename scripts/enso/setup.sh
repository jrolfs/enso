#!/usr/bin/env bash
# Prepare a fresh clone for its first build, or bring a checkout up to date
# after pulling. Leaves engine/ patched and ready for build.sh.
#
# Uses the patches committed in src/ as they are. Regenerating them from Zen
# and Glide is integrate.sh's job, and only needed after a sync.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

git submodule update --init
npm ci
bash scripts/enso/build-glide.sh
bash scripts/enso/sync-glide-overlay.sh
bash scripts/enso/prepare-engine.sh

echo
echo "next: enso-build"
