#!/usr/bin/env bash

ANDROIDSDK_TEST_CALLS="$TEST_TMP_DIR/androidsdk-calls"
ANDROIDSDK_TEST_OUTPUT="$TEST_TMP_DIR/androidsdk-output"
: >"$ANDROIDSDK_TEST_CALLS"

# shellcheck disable=SC2329 # invoked indirectly by laptop_androidsdk_ensure_package
android() {
  printf '%s\n' "$*" >>"$ANDROIDSDK_TEST_CALLS"
  if [[ "$1 $2" == "sdk list" ]]; then
    if [[ -n "${ANDROIDSDK_TEST_ERROR:-}" ]]; then
      echo "$ANDROIDSDK_TEST_ERROR" >&2
      return 1
    fi
    printf '%s\n' "$ANDROIDSDK_TEST_LIST"
  fi
}

ANDROIDSDK_TEST_LIST=$'Installed packages:\n  platforms/android-34  3.0.0  Android SDK Platform 34'
laptop_androidsdk_ensure_package 'platforms;android-34' >"$ANDROIDSDK_TEST_OUTPUT"
assert "cat '$ANDROIDSDK_TEST_CALLS'" 'sdk list platforms/android-34'
assert_raises "grep -F 'OK' '$ANDROIDSDK_TEST_OUTPUT'" 0

: >"$ANDROIDSDK_TEST_CALLS"
laptop_androidsdk_ensure_package 'platforms/android-34' >"$ANDROIDSDK_TEST_OUTPUT"
assert "cat '$ANDROIDSDK_TEST_CALLS'" 'sdk list platforms/android-34'

: >"$ANDROIDSDK_TEST_CALLS"
laptop_androidsdk_ensure_package 'platforms;android-34' --status absent >"$ANDROIDSDK_TEST_OUTPUT"
assert "cat '$ANDROIDSDK_TEST_CALLS'" $'sdk list platforms/android-34\nsdk remove platforms/android-34'

: >"$ANDROIDSDK_TEST_CALLS"
ANDROIDSDK_TEST_LIST=$'Installed packages:\n  build-tools/34x0x0  34.0.0  build-tools/34.0.0'
laptop_androidsdk_ensure_package 'build-tools;34.0.0' >"$ANDROIDSDK_TEST_OUTPUT"
assert "cat '$ANDROIDSDK_TEST_CALLS'" $'sdk list build-tools/34.0.0\nsdk install build-tools/34.0.0'

: >"$ANDROIDSDK_TEST_CALLS"
laptop_androidsdk_ensure_package 'system-images;android-35;google_apis;arm64-v8a' >"$ANDROIDSDK_TEST_OUTPUT"
assert "cat '$ANDROIDSDK_TEST_CALLS'" $'sdk list system-images/android-35/google_apis/arm64-v8a\nsdk install system-images/android-35/google_apis/arm64-v8a'

: >"$ANDROIDSDK_TEST_CALLS"
laptop_androidsdk_ensure_package 'build-tools;34.0.0' --status absent >"$ANDROIDSDK_TEST_OUTPUT"
assert "cat '$ANDROIDSDK_TEST_CALLS'" 'sdk list build-tools/34.0.0'

: >"$ANDROIDSDK_TEST_CALLS"
ANDROIDSDK_TEST_ERROR='SDK list failed'
assert_raises "laptop_androidsdk_ensure_package 'platforms;android-34' >'$ANDROIDSDK_TEST_OUTPUT'" 1
assert_raises "grep -F 'SDK list failed' '$ANDROIDSDK_TEST_OUTPUT'" 0
assert "cat '$ANDROIDSDK_TEST_CALLS'" 'sdk list platforms/android-34'

unset -f android
unset ANDROIDSDK_TEST_LIST ANDROIDSDK_TEST_ERROR
