#!/usr/bin/env bash

laptop_require "laptop_step_upgrade_start"
laptop_require "laptop_step_status"
laptop_require "laptop_step_exec"

laptop_mise_ensure_updated() {
  local message="mise updated"
  if [ "$LAPTOP_PACKAGE_MANAGER" = "brew" ]; then
    laptop_step_upgrade_start "$message"
    laptop_step_status "pass"
  else
    laptop_step_upgrade_start "$message"
    laptop_step_eval "mise self-update --yes"
  fi
}
