#!/usr/bin/env bash

laptop_require "laptop_package_ensure"

laptop_package_ensure__pack:container() {
  laptop_package_ensure "profile:container-runtime"
  laptop_package_ensure "container"
}
