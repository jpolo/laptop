#!/usr/bin/env bash

# Profile privacy settings
LAPTOP_PROFILE_PRIVACY="${LAPTOP_PROFILE_PRIVACY:-strict}"
# Tool manager settings
LAPTOP_TOOL_MANAGER="${LAPTOP_TOOL_MANAGER:-mise}"
# shellcheck disable=SC2034
LAPTOP_INSTALL_BREW_PACKAGE="w5s/tap/laptop"
# shellcheck disable=SC2034
LAPTOP_BREW_AUTOUPDATE="false"
# Container runtime (docker-desktop, kiri, or orbstack)
LAPTOP_CONTAINER_RUNTIME="${LAPTOP_CONTAINER_RUNTIME:-orbstack}"

# Handlers
# Uncomment to override the default handler

# laptop_handler__logo() {
#   echo "👋 Hello, world!"
# }

# laptop_handler__welcome-logo() {
#   echo "👋 Hello, world!"
# }


# laptop_handler__setup_bootstrap() {
#   laptop_setup_bootstrap
# }

# laptop_handler__setup_shell() {
#   laptop_setup_default_shell
# }

# laptop_handler__login() {
#   LAPTOP_SOURCE_ALL=true laptop_shell_exec_dir_d zsh "$(laptop_profile_dir)/login.d"
# }
