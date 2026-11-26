#!/usr/bin/env bash

laptop_require "laptop_package_ensure"
laptop_require "laptop_step_resource_start_status"
laptop_require "laptop_step_status"
laptop_require "laptop_log"

# Ensure the runtime selected by LAPTOP_CONTAINER_RUNTIME.
#
# Usage:
#   laptop_package_ensure profile:container-runtime [--status present|absent]
#
laptop_package_ensure__profile:container-runtime() {
  for tool in "docker-desktop" "kiri" "orbstack"; do
    if [ "$LAPTOP_CONTAINER_RUNTIME" = "$tool" ]; then
      laptop_package_ensure "$tool" --status present
    else
      laptop_package_ensure "$tool" --status absent
    fi
  done
}
