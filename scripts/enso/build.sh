#!/usr/bin/env bash
# Build engine/ after copying in any changes made under src/.
#
# Arguments are passed to mach, which means bypassing surfer, so they only
# work once surfer has written engine/mozconfig in an earlier build.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT/scripts/enso/lib.sh"
cd "$ROOT"

[ -d engine/.git ] || { echo "no engine/; run enso-setup first" >&2; exit 1; }
engine_is_current || { echo "engine/ is not Firefox $(firefox_version); run enso-setup first" >&2; exit 1; }

while IFS= read -r objdir; do
  echo "${objdir#"$ROOT"/} was configured at another path; removing it, so this is a clean build"
  rm -rf "$objdir"
done < <(moved_objdirs)

bash scripts/enso/materialize-overlay.sh

if [ $# -eq 0 ]; then
  npm run build
else
  cd engine
  ./mach build "$@"
fi
