#!/usr/bin/env bash

assert "env -u LAPTOP_EXPERIMENTAL bash -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; echo \"\$LAPTOP_EXPERIMENTAL\"'" "false"
assert "LAPTOP_EXPERIMENTAL=yes bash -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; bash -c '\\''echo \"\$LAPTOP_EXPERIMENTAL\"'\\'''" "true"
assert "LAPTOP_EXPERIMENTAL=off bash -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; echo \"\$LAPTOP_EXPERIMENTAL\"'" "false"
assert "env -u LAPTOP_EXPERIMENTAL zsh -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; echo \"\$LAPTOP_EXPERIMENTAL\"'" "false"
assert "LAPTOP_EXPERIMENTAL=1 zsh -c 'source \"\$LAPTOP_HOME/lib/init.sh\"; echo \"\$LAPTOP_EXPERIMENTAL\"'" "true"
assert "env -u LAPTOP_EXPERIMENTAL bash -c 'LAPTOP_EXPERIMENTAL=yes; source \"\$LAPTOP_HOME/lib/init.sh\"; echo \"\$LAPTOP_EXPERIMENTAL\"'" "true"
assert_raises "LAPTOP_EXPERIMENTAL=maybe bash -c 'source \"\$LAPTOP_HOME/lib/init.sh\"'" 2

# shellcheck disable=SC2016
printf 'laptop_require "laptop_self_config_get"\nvalue="$(laptop_self_config_get experimental --type=bool --default=false)" || return $?\nif [ "$value" = true ]; then echo enabled; else echo disabled; fi\n' >"$TEST_TMP_DIR/experimental-step.zsh"
assert "LAPTOP_SOURCE_ALL=false LAPTOP_EXPERIMENTAL=on laptop_shell_exec zsh '$TEST_TMP_DIR/experimental-step.zsh'" "enabled"
assert "LAPTOP_SOURCE_ALL=false LAPTOP_EXPERIMENTAL=no laptop_shell_exec zsh '$TEST_TMP_DIR/experimental-step.zsh'" "disabled"

# A non-zero return from profile.sh aborts initialization in bash and zsh.
_experimental_broken_dir="$TEST_TMP_DIR/experimental-broken-profile"
mkdir -p "$_experimental_broken_dir/broken"
printf 'return 42\n' >"$_experimental_broken_dir/broken/profile.sh"
# shellcheck disable=SC2016
_experimental_broken_probe='source "$LAPTOP_HOME/lib/init.sh"'
for _experimental_broken_shell in bash zsh; do
  assert_raises "LAPTOP_PROFILE_DIR='$_experimental_broken_dir' LAPTOP_PROFILE=broken LAPTOP_SOURCE_ALL=false '$_experimental_broken_shell' -c '$_experimental_broken_probe'" 42
done
unset _experimental_broken_dir _experimental_broken_probe _experimental_broken_shell
