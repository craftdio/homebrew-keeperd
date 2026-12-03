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

# Dependency inspection loads Ruby before installation can establish trust.
# Authorize only these verified candidate bytes, never the whole tap.
if HOMEBREW_NO_AUTO_UPDATE=1 brew help trust >/dev/null 2>&1; then
  HOMEBREW_NO_AUTO_UPDATE=1 brew trust --formula craftdio/keeperd/keeperd
fi

# Inspect this exact registered candidate on both macOS runner architectures.
# Simulate Linux resolution without installing Linux packages on the Mac.
MAC_DEPS=$(HOMEBREW_NO_AUTO_UPDATE=1 brew deps --direct --formula craftdio/keeperd/keeperd)
if printf '%s\n' "$MAC_DEPS" | grep -Eq '(^|/)git$'; then
  echo 'macOS formula must not depend on Homebrew Git.' >&2
  exit 1
fi
if ! printf '%s\n' "$MAC_DEPS" | grep -Eq '(^|/)gh$'; then
  echo 'macOS formula must retain GitHub CLI.' >&2
  exit 1
fi
LINUX_DEPS=$(HOMEBREW_NO_AUTO_UPDATE=1 brew deps --direct --formula --os=linux craftdio/keeperd/keeperd)
for DEPENDENCY in git gh; do
  if ! printf '%s\n' "$LINUX_DEPS" | grep -Eq "(^|/)$DEPENDENCY\$"; then
    echo "Linux formula must retain $DEPENDENCY." >&2
    exit 1
  fi
done
/usr/bin/git --version

# Keep the verified candidate in place while testing it by its registered name.
HOMEBREW_NO_AUTO_UPDATE=1 brew install --formula craftdio/keeperd/keeperd
HOMEBREW_NO_AUTO_UPDATE=1 brew test craftdio/keeperd/keeperd
