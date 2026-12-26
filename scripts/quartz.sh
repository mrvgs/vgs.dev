#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="${QUARTZ_VERSION:-5.6.0}"
VERSION="${VERSION#v}"
CACHE_BASE="${XDG_CACHE_HOME:-$HOME/.cache}/vgs.dev"
QUARTZ_DIR="${QUARTZ_DIR:-$CACHE_BASE/quartz-$VERSION}"

if [ ! -f "$QUARTZ_DIR/quartz/bootstrap-cli.mjs" ]; then
  mkdir -p "$(dirname "$QUARTZ_DIR")"
  rm -rf "$QUARTZ_DIR"
  echo "Fetching Quartz v$VERSION into $QUARTZ_DIR ..."
  git clone --depth 1 --branch "v$VERSION" https://github.com/jackyzha0/quartz.git "$QUARTZ_DIR"
fi

if [ ! -d "$QUARTZ_DIR/node_modules" ] || [ ! -f "$QUARTZ_DIR/node_modules/.package-lock.json" ]; then
  echo "Installing Quartz dependencies in $QUARTZ_DIR ..."
  (cd "$QUARTZ_DIR" && npm ci)
fi

# Avoid EMFILE in watch mode: Quartz's watcher globs **/*.ts across node_modules unless
# globby is told to respect .gitignore. Keep this as a patch so the external checkout stays
# at the pinned release.
WATCH_PATCH="$ROOT/scripts/patches/quartz-watch-gitignore.patch"
if [ -f "$WATCH_PATCH" ] && git -C "$QUARTZ_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if git -C "$QUARTZ_DIR" apply --reverse --check "$WATCH_PATCH" >/dev/null 2>&1; then
    :
  elif git -C "$QUARTZ_DIR" apply "$WATCH_PATCH"; then
    echo "Applied local Quartz watch-mode patch in $QUARTZ_DIR ..."
  else
    echo "Warning: could not apply Quartz watch-mode patch; dev watch mode may hit EMFILE." >&2
  fi
fi

# Apply optional site-owned Quartz overrides (supported by the Quartz GitHub Action too).
if [ -d "$ROOT/quartz/static" ]; then
  mkdir -p "$QUARTZ_DIR/quartz/static"
  cp -R "$ROOT/quartz/static/." "$QUARTZ_DIR/quartz/static/"
fi
if [ -f "$ROOT/quartz/styles/custom.scss" ]; then
  mkdir -p "$QUARTZ_DIR/quartz/styles"
  cp "$ROOT/quartz/styles/custom.scss" "$QUARTZ_DIR/quartz/styles/custom.scss"
fi

if [ "${1:-}" = "--setup" ]; then
  exit 0
fi

cd "$QUARTZ_DIR"

if [ "${1:-}" = "site-build" ]; then
  shift
  exec node ./quartz/bootstrap-cli.mjs build \
    --config "$ROOT/quartz.config.yaml" \
    -d "$ROOT/content" \
    -o "$ROOT/public" \
    "$@"
fi

exec node ./quartz/bootstrap-cli.mjs "$@"
