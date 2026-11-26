#!/usr/bin/env bash

laptop_require "laptop_step_start_status"
laptop_require "laptop_step_exec"
laptop_require "laptop_step_status"
laptop_require "laptop_log"

# Ensure a globally selected mise tool version is present or absent.
#
# Usage:
#   laptop_mise_ensure_package <package> [version] [--status present|absent]
#
laptop_mise_ensure_package() {
  local package="$1"
  local version="${2:-latest}"
  shift
  if [[ "$version" == "-s" || "$version" == "--status" ]]; then
    version="latest"
  elif [[ $# -gt 0 ]]; then
    shift
  fi
  local resource_status="present"
  while [[ $# -gt 0 ]]; do
    case "$1" in
    -s | --status)
      if [[ $# -lt 2 ]]; then
        laptop_log error "Missing mise resource status"
        return 1
      fi
      resource_status="$2"
      shift 2
      ;;
    *) shift ;;
    esac
  done
  local message="mise '$package' '$version'"
  if [[ "$resource_status" != "present" && "$resource_status" != "absent" ]]; then
    laptop_log error "Invalid mise resource status '$resource_status'"
    return 1
  fi

  local versions
  # Ignore project configuration when checking the global selection.
  if ! versions=$(mise -C / ls --global --no-header "$package" 2>&1); then
    laptop_step_start_status "$resource_status" "unknown" "$message"
    laptop_step_status "fail"
    laptop_log error "Command failed \
      \\n|  > mise -C / ls --global --no-header $package \
      \\n|  $versions"
    return 1
  fi
  local current_resource_status="absent"
  if printf '%s\n' "$versions" | awk -v version="$version" 'NF && $NF == version { found = 1 } END { exit !found }'; then
    current_resource_status="present"
  fi

  laptop_step_start_status "$resource_status" "$current_resource_status" "$message"
  if [ "$resource_status" = "absent" ]; then
    if [ "$current_resource_status" = "present" ]; then
      laptop_step_exec --return-status mise unuse --global --no-prune "$package@$version"
    else
      laptop_step_status "ok"
    fi
  elif [ "$current_resource_status" = "present" ] &&
    ! printf '%s\n' "$versions" | awk -v version="$version" 'NF && $NF == version && /\((missing|lazy)\)/ { found = 1 } END { exit !found }'; then
    laptop_step_status "ok"
  else
    laptop_step_exec --return-status mise use --global "$package@$version"
  fi
}
