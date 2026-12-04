#!/usr/bin/env bash
# Run the built browser. Arguments are passed to `mach run`.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT/scripts/enso/lib.sh"

[ -z "$(moved_objdirs)" ] || { echo "the objdir was built at another checkout path; run enso-build" >&2; exit 1; }

cd "$ROOT/engine"
exec ./mach run "$@"
