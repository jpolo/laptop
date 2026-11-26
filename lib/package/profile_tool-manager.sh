#!/usr/bin/env bash

laptop_require "laptop_package_ensure"

laptop_package_ensure__profile:tool-manager() {
  for tool in "asdf" "mise"; do
    if [ "$LAPTOP_TOOL_MANAGER" = "$tool" ]; then
      laptop_package_ensure "$tool" --status present
    else
      laptop_package_ensure "$tool" --status absent
    fi
  done
}
