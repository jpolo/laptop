#!/usr/bin/env bash

PACKAGE_TEST_CALLS="$TEST_TMP_DIR/package-ensure-calls"
PACKAGE_TEST_PLUGIN="$TEST_TMP_DIR/package-ensure-plugin"
PACKAGE_TEST_VERSION="$TEST_TMP_DIR/package-ensure-version"
PACKAGE_TEST_MANAGER="$LAPTOP_PACKAGE_MANAGER"
LAPTOP_PACKAGE_MANAGER="brew"
: >"$PACKAGE_TEST_CALLS"
rm -f "$PACKAGE_TEST_PLUGIN" "$PACKAGE_TEST_VERSION"

# shellcheck disable=SC2329 # called by the package and asdf recipes
brew() {
  printf 'brew %s\n' "$*" >>"$PACKAGE_TEST_CALLS"
}

# shellcheck disable=SC2329 # called by the asdf helpers
asdf() {
  printf 'asdf %s\n' "$*" >>"$PACKAGE_TEST_CALLS"
  case "$1 $2" in
  'plugin list')
    if [[ -f "$PACKAGE_TEST_PLUGIN" ]]; then
      printf 'nodejs\n'
    fi
    ;;
  'plugin add') : >"$PACKAGE_TEST_PLUGIN" ;;
  'where nodejs')
    if [[ -f "$PACKAGE_TEST_VERSION" ]]; then
      printf '/test/%s\n' "$(cat "$PACKAGE_TEST_VERSION")"
    else
      return 1
    fi
    ;;
  'set --home') printf '%s\n' "$4" >"$PACKAGE_TEST_VERSION" ;;
  esac
}

# shellcheck disable=SC2329 # called by the brew recipe
env() {
  if [[ "$*" == "-i zsh --login -c command -v brew" ]]; then
    return 0
  fi
  command env "$@"
}

assert_raises "laptop_package_ensure 'brew'" 0
assert_raises "laptop_package_ensure 'asdf'" 0
assert_raises "laptop_package_ensure 'asdf'" 0

assert_raises "laptop_asdf_ensure_plugin 'nodejs' 'https://github.com/asdf-vm/asdf-nodejs.git'" 0
assert_raises "laptop_asdf_ensure_plugin 'nodejs' 'https://github.com/asdf-vm/asdf-nodejs.git'" 0
assert "grep -c '^asdf plugin add ' '$PACKAGE_TEST_CALLS'" "1"

assert_raises "laptop_asdf_ensure_package 'nodejs' 'latest:20'" 0
assert_raises "laptop_asdf_ensure_package 'nodejs' 'latest:20'" 0
assert "grep -c '^asdf install nodejs latest:20$' '$PACKAGE_TEST_CALLS'" "1"

unset -f brew asdf env
LAPTOP_PACKAGE_MANAGER="$PACKAGE_TEST_MANAGER"
