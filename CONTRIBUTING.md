# Contributing

Issues, documentation improvements, and pull requests are welcome. For user
installation and configuration, see the [README](./README.md).

## Getting started

Clone this repository or your fork:

```shell
git clone https://github.com/jpolo/laptop.git
cd laptop
```

For development and tests, install Bash, Zsh, Git, Make, Augeas (`augtool`),
`jq`, and Python 3 at `/usr/bin/python3`. ShellCheck and shfmt are used for
linting and formatting. The npm configuration tests run only when npm is
available.

On macOS, with Homebrew and the Xcode command-line tools installed:

```shell
brew install augeas coreutils jq shellcheck shfmt
```

On Debian-based systems, install the equivalent packages with your package
manager (`augeas-tools` provides `augtool`). For example:

```shell
sudo apt-get install bash zsh git make augeas-tools jq python3 shellcheck shfmt
```

The [dev container](./.devcontainer/devcontainer.json) provides an Ubuntu
environment, but does not install these project dependencies automatically.

Alternatively, `make setup` installs Augeas, ShellCheck, and shfmt via Homebrew;
it can also install the Dev Containers CLI globally via npm. Review the
[Makefile](./Makefile) and its [modules](./.make/makefile-ci/module.mk) before
running it.

Run the checkout's CLI with `./bin/laptop help`. It loads your normal laptop
configuration and profile. Commands such as `setup`, `upgrade`, and `cleanup`
can modify your workstation; use a disposable environment when testing them.

## Tests and checks

```shell
./test/suite.sh  # Run all tests (also available as make test)
make lint        # Run ShellCheck on shell files
make validate    # Run the project's build, lint, typecheck, and test targets
```

`make lint` and `make validate` may attempt to install missing shell tools with
Homebrew. `make format` runs shfmt and rewrites all `*.sh` and `*.bash` files.
See `make help` for other targets.

The suite sources every `test/*.test.sh`, uses the assertion helpers in
[`test/assert.sh`](./test/assert.sh), and creates a temporary HOME and fixtures
(or uses `TEST_TMP_DIR` for fixtures if set). It still inherits other
environment variables and is not a full sandbox. To run one test file from the
repository root:

```shell
bash -c 'source test/env.sh; source test/experimental.test.sh; assert_end'
```

Add focused tests for behavior changes; use temporary fixtures and mock
external operations where possible. Test shell changes in both Bash and Zsh
when they are used by both.

## Code layout

- [`bin/laptop`](./bin/laptop) is the CLI entry point;
  [`lib/command/`](./lib/command/) implements its subcommands.
- [`lib/function/`](./lib/function/) contains shared functions loaded with
  `laptop_require`; [`lib/package/`](./lib/package/) contains package recipes.
- [`profile/default/`](./profile/default/) contains the default profile and its
  setup steps. See its [README](./profile/default/README.md).
- [`test/`](./test/) contains tests and fixtures.

## Configuration and experimental features

Use `laptop_self_config_get <key> [--type=string|bool|int] [--default=<value>]`
to resolve configuration: an allowed nonempty environment override, then the
INI key, then the default. The [README](./README.md#configuration-overrides)
lists the allowed overrides. Other keys come from the INI file or default;
`tools.channel`, for example, addresses a section.

`LAPTOP_BOOTSTRAP` and `LAPTOP_DEVCONTAINER` are environment-only controls,
not self-configuration keys. See the [runtime environment](./README.md#runtime-environment).

The default type is `string`. Missing keys without a default return status 1;
invalid types or values return status 2 and report an error. Empty INI values are
preserved. Boolean values use Git conventions (`true`/`false`, `yes`/`no`,
`on`/`off`, and numbers) and are printed as `true` or `false`. Integers use
Git-style numeric syntax, including `k`, `m`, and `g` suffixes. A valid value
returns status 0, including `false`.

Guard experimental profile behavior explicitly and preserve the stable path
when the setting is disabled. Profile setup steps are sourced, so propagate
lookup errors with `return`. The same `return` in `profile.sh` aborts profile
loading:

```shell
laptop_require "laptop_self_config_get"

experimental="$(laptop_self_config_get experimental --type=bool --default=false)" || return $?
if [ "$experimental" = true ]; then
  # Experimental configuration
else
  # Stable configuration
fi
```

See the [user instructions](./README.md#experimental-configuration) for
enabling the setting.

## Sending changes

Open an issue for a bug or proposed change, or submit a pull request describing
the change and how you tested it. Update relevant documentation and include
tests when behavior changes.
