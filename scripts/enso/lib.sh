# shellcheck shell=bash disable=SC2034
# Shared by the scripts in scripts/enso/. Source it after setting ROOT.

GLIDE="$ROOT/vendor/glide"
ZEN_BRANCH="${ZEN_BRANCH:-dev}"

# Prints the Zen commit this tree is built from, as recorded in .zen-sync-base.
# During an uncommitted sync-zen.sh run, that is already the commit being
# synced to.
zen_ref() {
  local ref
  ref=$(cat "$ROOT/.zen-sync-base")
  git -C "$ROOT" cat-file -e "$ref^{commit}" 2>/dev/null || {
    echo "Zen commit $ref is missing; run 'git remote add zen https://github.com/zen-browser/desktop.git && git fetch zen'" >&2
    return 1
  }
  echo "$ref"
}

# Prints the Firefox version surfer.json pins.
firefox_version() {
  jq -r .version.version "$ROOT/surfer.json"
}

# Succeeds when engine/ was set up from the Firefox version surfer.json pins.
# Surfer names engine/'s pristine root branch after the version.
engine_is_current() {
  git -C "$ROOT/engine" rev-parse --verify --quiet "refs/heads/$(firefox_version)" >/dev/null 2>&1
}

# Replaces engine/ with a fresh download unless it is already current.
# `surfer download` does nothing when engine/ exists, whatever its version.
ensure_engine() {
  engine_is_current && return 0
  echo "engine/ is not Firefox $(firefox_version); replacing it, which discards the objdir too"
  rm -rf "$ROOT/engine"
  (cd "$ROOT" && npm run download)
}

# Prints each objdir that was configured for a different engine/ path. An
# objdir is full of absolute symlinks into the source tree, so moving the repo
# leaves all of them dangling, and mach neither notices nor repairs them.
moved_objdirs() {
  local engine objdir recorded
  [ -d "$ROOT/engine" ] || return 0
  engine=$(cd "$ROOT/engine" && pwd -P)
  for objdir in "$ROOT"/engine/obj-*; do
    [ -f "$objdir/mozinfo.json" ] || continue
    recorded=$(jq -r .topsrcdir "$objdir/mozinfo.json")
    [ "$recorded" = "$engine" ] || echo "$objdir"
  done
}
