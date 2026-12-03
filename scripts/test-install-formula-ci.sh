#!/bin/sh
set -eu

ROOT=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
FIXTURE=$(mktemp -d "${TMPDIR:-/tmp}/keeperd-install-test.XXXXXX")
trap 'rm -rf "$FIXTURE"' EXIT HUP INT TERM
mkdir -p "$FIXTURE/repo with spaces/scripts" "$FIXTURE/repo with spaces/Formula" "$FIXTURE/bin" "$FIXTURE/tap with spaces/Formula"
cp "$ROOT/scripts/install-formula-ci.sh" "$FIXTURE/repo with spaces/scripts/"
printf 'verified candidate bytes\n' > "$FIXTURE/repo with spaces/Formula/keeperd.rb"
printf 'old release\n' > "$FIXTURE/tap with spaces/Formula/keeperd.rb"
cat > "$FIXTURE/bin/brew" <<'BREW'
#!/bin/sh
set -eu
printf '%s\n' "$*" >> "$KEEPERD_INSTALL_TEST_LOG"
case "$*" in
  'tap craftdio/keeperd') ;;
  '--repository craftdio/keeperd') printf '%s\n' "$KEEPERD_INSTALL_TEST_TAP" ;;
  'help trust')
    test "$HOMEBREW_NO_AUTO_UPDATE" = 1
    if [ "${KEEPERD_INSTALL_TEST_NO_TRUST:-}" = 1 ]; then exit 1; fi
    ;;
  'trust --formula craftdio/keeperd/keeperd')
    test "$HOMEBREW_NO_AUTO_UPDATE" = 1
    cmp "$KEEPERD_INSTALL_TEST_CANDIDATE" "$KEEPERD_INSTALL_TEST_TAP/Formula/keeperd.rb"
    if [ "${KEEPERD_INSTALL_TEST_TRUST_FAIL:-}" = 1 ]; then echo 'Formula trust denied for test.' >&2; exit 45; fi
    ;;
  'deps --direct --formula craftdio/keeperd/keeperd')
    test "$HOMEBREW_NO_AUTO_UPDATE" = 1
    cmp "$KEEPERD_INSTALL_TEST_CANDIDATE" "$KEEPERD_INSTALL_TEST_TAP/Formula/keeperd.rb"
    printf 'gh\n'
    if [ "${KEEPERD_INSTALL_TEST_MAC_GIT:-}" = 1 ]; then printf 'git\n'; fi
    ;;
  'deps --direct --formula --os=linux craftdio/keeperd/keeperd')
    test "$HOMEBREW_NO_AUTO_UPDATE" = 1
    cmp "$KEEPERD_INSTALL_TEST_CANDIDATE" "$KEEPERD_INSTALL_TEST_TAP/Formula/keeperd.rb"
    printf 'gh\n'
    if [ "${KEEPERD_INSTALL_TEST_NO_LINUX_GIT:-}" != 1 ]; then printf 'git\n'; fi
    ;;
  'install --formula craftdio/keeperd/keeperd'|'test craftdio/keeperd/keeperd')
    test "$HOMEBREW_NO_AUTO_UPDATE" = 1
    cmp "$KEEPERD_INSTALL_TEST_CANDIDATE" "$KEEPERD_INSTALL_TEST_TAP/Formula/keeperd.rb"
    ;;
  *) echo 'Unexpected Homebrew operation or filesystem install path.' >&2; exit 99 ;;
esac
BREW
chmod +x "$FIXTURE/bin/brew"
export PATH="$FIXTURE/bin:$PATH"
export KEEPERD_INSTALL_TEST_LOG="$FIXTURE/brew.log"
export KEEPERD_INSTALL_TEST_TAP="$FIXTURE/tap with spaces"
export KEEPERD_INSTALL_TEST_CANDIDATE="$FIXTURE/repo with spaces/Formula/keeperd.rb"

if CI= GITHUB_ACTIONS= sh "$FIXTURE/repo with spaces/scripts/install-formula-ci.sh" > "$FIXTURE/rejected.log" 2>&1; then
  echo 'Installer accepted a non-CI environment.' >&2; exit 1
fi
test ! -e "$FIXTURE/brew.log"
CI=true GITHUB_ACTIONS=true sh "$FIXTURE/repo with spaces/scripts/install-formula-ci.sh"
cat > "$FIXTURE/expected.log" <<'LOG'
tap craftdio/keeperd
--repository craftdio/keeperd
help trust
trust --formula craftdio/keeperd/keeperd
deps --direct --formula craftdio/keeperd/keeperd
deps --direct --formula --os=linux craftdio/keeperd/keeperd
install --formula craftdio/keeperd/keeperd
test craftdio/keeperd/keeperd
LOG
cmp "$FIXTURE/expected.log" "$FIXTURE/brew.log"
for SCENARIO in MAC_GIT NO_LINUX_GIT TRUST_FAIL; do
  : > "$FIXTURE/brew.log"
  if env "KEEPERD_INSTALL_TEST_$SCENARIO=1" CI=true GITHUB_ACTIONS=true sh "$FIXTURE/repo with spaces/scripts/install-formula-ci.sh" > "$FIXTURE/rejected-$SCENARIO.log" 2>&1; then
    echo "Installer accepted invalid dependency policy $SCENARIO." >&2; exit 1
  fi
  if grep -Eq '^(install|test) ' "$FIXTURE/brew.log"; then
    echo 'Package operation ran after a dependency policy failure.' >&2; exit 1
  fi
  case "$SCENARIO" in
    MAC_GIT) grep -Fq 'macOS formula must not depend on Homebrew Git.' "$FIXTURE/rejected-$SCENARIO.log" ;;
    NO_LINUX_GIT) grep -Fq 'Linux formula must retain git.' "$FIXTURE/rejected-$SCENARIO.log" ;;
    TRUST_FAIL)
      grep -Fq 'Formula trust denied for test.' "$FIXTURE/rejected-$SCENARIO.log"
      if grep -Eq '^deps ' "$FIXTURE/brew.log"; then
        echo 'Dependency inspection ran after trust was rejected.' >&2; exit 1
      fi
      ;;
  esac
done
: > "$FIXTURE/brew.log"
KEEPERD_INSTALL_TEST_NO_TRUST=1 CI=true GITHUB_ACTIONS=true sh "$FIXTURE/repo with spaces/scripts/install-formula-ci.sh"
if grep -Eq '^trust ' "$FIXTURE/brew.log"; then
  echo 'Installer invoked unavailable trust support.' >&2; exit 1
fi
grep -Fxq 'install --formula craftdio/keeperd/keeperd' "$FIXTURE/brew.log"
echo 'Formula CI installer: verified bytes, qualified tap name, paths with spaces, and non-CI guard passed.'
