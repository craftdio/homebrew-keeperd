#!/bin/sh
set -eu

# This installs packages and is intended only for disposable GitHub runners.
if [ "${CI:-}" != true ] || [ "${GITHUB_ACTIONS:-}" != true ]; then
  echo 'Install the candidate Formula only on a disposable GitHub Actions runner.' >&2
  exit 1
fi

ROOT=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
brew tap craftdio/keeperd
TAP_DIR=$(brew --repository craftdio/keeperd)
case "$TAP_DIR" in
  /*) ;;
  *) echo 'Homebrew returned a non-absolute tap directory.' >&2; exit 1 ;;
esac
cp "$ROOT/Formula/keeperd.rb" "$TAP_DIR/Formula/keeperd.rb"
cmp "$ROOT/Formula/keeperd.rb" "$TAP_DIR/Formula/keeperd.rb"

# Keep the verified candidate in place while testing it by its registered name.
HOMEBREW_NO_AUTO_UPDATE=1 brew install --formula craftdio/keeperd/keeperd
HOMEBREW_NO_AUTO_UPDATE=1 brew test craftdio/keeperd/keeperd
