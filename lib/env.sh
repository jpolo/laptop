#!/usr/bin/env bash

# shellcheck disable=SC2155

laptop_require "laptop_xdg_dir"
laptop_require "laptop_self_config_get"
laptop_require "laptop_parse_value"

if [ -z "${LAPTOP_HOME}" ]; then
  echo "LAPTOP_HOME variable is required"
  exit 1
fi

export LAPTOP_APP_NAME="${LAPTOP_APP_NAME:-"laptop"}"

# Project directories
export LAPTOP_HOME="$LAPTOP_HOME"
export LAPTOP_LIB_DIR=${LAPTOP_LIB_DIR:-"$LAPTOP_HOME/lib"}
export LAPTOP_MAN_DIR=${LAPTOP_MAN_DIR:-"$LAPTOP_HOME/share/man/man1"}
export LAPTOP_TEST_DIR=${LAPTOP_TEST_DIR:-"$LAPTOP_HOME/test"}
export LAPTOP_PROFILE_DIR="${LAPTOP_PROFILE_DIR:-"$LAPTOP_HOME/profile"}"
export LAPTOP_PROFILE_DEFAULT="default"

# Set XDG directories
export LAPTOP_USER_CONFIG_DIR="$(laptop_xdg_dir config)/$LAPTOP_APP_NAME"
export LAPTOP_USER_DATA_DIR="$(laptop_xdg_dir data)/$LAPTOP_APP_NAME"
export LAPTOP_USER_CACHE_DIR="$(laptop_xdg_dir cache)/$LAPTOP_APP_NAME"
export LAPTOP_USER_STATE_DIR="$(laptop_xdg_dir state)/$LAPTOP_APP_NAME"

# Laptop configuration file
export LAPTOP_USER_CONFIG_FILE="$LAPTOP_USER_CONFIG_DIR/config.ini"

# Preserve shell-local overrides when the environment is sourced.
export LAPTOP_DEVCONTAINER LAPTOP_EXPERIMENTAL LAPTOP_PROFILE
export LAPTOP_SETUP_DELAY LAPTOP_UPGRADE_DELAY LAPTOP_CLEANUP_DELAY LAPTOP_UPTIME_DELAY

# Resolve devcontainer mode from the environment, or detect it when unset.
if [ -n "${LAPTOP_DEVCONTAINER:-}" ]; then
  LAPTOP_DEVCONTAINER="$(laptop_parse_value bool "$LAPTOP_DEVCONTAINER" "environment variable LAPTOP_DEVCONTAINER")" || return $?
else
  if [[ "$(whoami)" = "vscode" ]]; then
    LAPTOP_DEVCONTAINER="true"
  elif [ -f "/.dockerenv" ]; then
    LAPTOP_DEVCONTAINER="true"
  elif [ -f "/proc/self/cgroup" ]; then
    LAPTOP_DEVCONTAINER="true"
  else
    LAPTOP_DEVCONTAINER="false"
  fi
fi
export LAPTOP_DEVCONTAINER

# Detect sudo
export LAPTOP_SUDO=true
if [ "$(whoami)" = "root" ]; then
  export LAPTOP_SUDO=false
fi

# Detect package manager
export LAPTOP_PACKAGE_MANAGER=${LAPTOP_PACKAGE_MANAGER:-"unknown"}
if [ "$LAPTOP_PACKAGE_MANAGER" = "unknown" ]; then
  if [ -x "$(command -v brew)" ]; then
    export LAPTOP_PACKAGE_MANAGER="brew"
  elif [ -x "$(command -v apt-get)" ]; then
    export LAPTOP_PACKAGE_MANAGER="apt-get"
  fi
fi

# Laptop brew autoupdate
export LAPTOP_BREW_AUTOUPDATE=${LAPTOP_BREW_AUTOUPDATE:-"false"}

# Laptop shell used for running scripts
export LAPTOP_SHELL="${LAPTOP_SHELL:-"zsh"}"

# Use ANSI colors default value
export LAPTOP_COLOR_MODE=${LAPTOP_COLOR_MODE:-"auto"}
export LAPTOP_COLOR=${LAPTOP_COLOR:-false}

# Source all functions mode (set to false for performances)
export LAPTOP_SOURCE_ALL=${LAPTOP_SOURCE_ALL:-false}

# Opt in to experimental configuration
LAPTOP_EXPERIMENTAL="$(laptop_self_config_get experimental --type=bool --default=false)" || return $?
export LAPTOP_EXPERIMENTAL

# Initialize command completed default delays
LAPTOP_SETUP_DELAY="$(laptop_self_config_get setup_delay --default=2)" || return $?
LAPTOP_UPGRADE_DELAY="$(laptop_self_config_get upgrade_delay --default=7)" || return $?
LAPTOP_CLEANUP_DELAY="$(laptop_self_config_get cleanup_delay --default=30)" || return $?
LAPTOP_UPTIME_DELAY="$(laptop_self_config_get uptime_delay --default=30)" || return $?
export LAPTOP_SETUP_DELAY LAPTOP_UPGRADE_DELAY LAPTOP_CLEANUP_DELAY LAPTOP_UPTIME_DELAY

# Detect screen size
if [ -z "${COLUMNS}" ]; then
  COLUMNS=$(stty size 2>/dev/null | cut -d' ' -f2)
  # When using remote connections, such as a serial port, stty size returns 0
  if [ -z "$COLUMNS" ]; then
    COLUMNS=80
  fi
fi

_LAPTOP_STEP_STATUS_COLUMN=$((COLUMNS - 8))
# shellcheck disable=SC2034
_LAPTOP_SET_COL="\\033[${_LAPTOP_STEP_STATUS_COLUMN}G"

# Default environment variables
LAPTOP_PROFILE="$(laptop_self_config_get profile --default=)" || return $?
export LAPTOP_PROFILE

# Disable welcome message to avoid extra output during script execution
export ZSH_WELCOME_MESSAGE_ENABLED=false
