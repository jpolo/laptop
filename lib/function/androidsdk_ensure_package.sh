#!/usr/bin/env bash

laptop_require "laptop_step_start_status"
laptop_require "laptop_step_exec"
laptop_require "laptop_step_status"
laptop_require "laptop_log"

# Ensure androidsdk package is installed
#
# Usage:
#   laptop_androidsdk_ensure_package <package> [--status present|absent]
#
# Options:
#   --status present|absent
#
laptop_androidsdk_ensure_package() {
  local package="$1"
  local android_package
  android_package=$(printf '%s' "$package" | tr ';' '/')
  local resource_status="present"
  while [[ $# -gt 0 ]]; do
    case "$1" in
    -s | --status)
      resource_status="$2"
      shift 2
      ;;
    *) shift ;;
    esac
  done

  local message="android sdk '$package'"
  local packages
  if ! packages=$(android sdk list "$android_package" 2>&1); then
    laptop_step_start_status "$resource_status" "unknown" "$message"
    laptop_step_status "fail"
    laptop_log error "Command failed \
      \\n|  > android sdk list $android_package \
      \\n|  $packages"
    return 1
  fi

  local current_resource_status="absent"
  if printf '%s\n' "$packages" | awk -v package="$android_package" '$1 == package { found = 1 } END { exit !found }'; then
    current_resource_status="present"
  fi

  laptop_step_start_status "$resource_status" "$current_resource_status" "$message"

  if [ "$current_resource_status" = "$resource_status" ]; then
    laptop_step_status "ok"
  else
    if [ "$resource_status" = "present" ]; then
      laptop_step_exec android sdk install "$android_package"
    else
      laptop_step_exec android sdk remove "$android_package"
    fi
  fi
}
