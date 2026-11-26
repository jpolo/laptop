#!/usr/bin/env bash
# shellcheck disable=SC1091

SCRIPT_DIR="$(dirname "${BASH_SOURCE[0]}")"
cd "$SCRIPT_DIR/.." || exit 1

# Temporary directory
if [ -z "$TEST_TMP_DIR" ]; then
  TEST_TMP_DIR=$(mktemp -d 2>/dev/null || mktemp -d -t 'laptop')
  export TEST_TMP_DIR
fi

# Use isolated HOME for tests to avoid sourcing user's shell config
_HOME_TMP=$(mktemp -d 2>/dev/null || mktemp -d -t 'laptop_home')
export HOME="$_HOME_TMP"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_BIN_HOME="$HOME/.local/bin"

# Disable colors
unset TERM
export NO_COLOR=1

# Variables
LAPTOP_HOME="$(pwd)"
export LAPTOP_HOME
export LAPTOP_PROFILE=default

# Source all functions for tests
export LAPTOP_SOURCE_ALL=true

# Source laptop environment
source "$LAPTOP_HOME/lib/init.sh"

# Source assert.sh
source "$LAPTOP_HOME/test/assert.sh"
source "$LAPTOP_HOME/test/assert_snapshot.sh"

# mock functions

_laptop_user_state_reset() {
  rm -f "${LAPTOP_USER_STATE_DIR:?}/state.vars"
}

_laptop_date_now_mock() {
  export LAPTOP_DATE_NOW="$1"
}
