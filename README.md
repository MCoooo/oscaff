# oscaff

Scaffold a new Odin project from disk templates. Three entry points, same
result:

- **PowerShell module** (`oscaff.psd1` + `oscaff.psm1`, this folder): the `New-OdinProject` command,
  alias `oscaff`, with PowerShell-style parameters and tab completion.
- `oscaff.ps1`: GNU-style flags (`--type`), a thin wrapper that calls the module.
- `oscaff.sh`: POSIX sh, GNU-style flags.

## Setup (required)

### 1. Set `ODIN_OSCAFF` to the scaffolds folder

Every entry point finds the templates **only** through `ODIN_OSCAFF`. It must
hold the path to the scaffolds folder itself, the one containing `standard/`,
`raylib/`, `otui/`, `ogui/` and `shared/`. Where the scripts or module are
installed doesn't matter. There's no fallback: if the variable is unset or
wrong, oscaff stops with an error.

On Windows, one user variable covers PowerShell, cmd and Git Bash. Open a new
terminal afterwards:

```powershell
[Environment]::SetEnvironmentVariable('ODIN_OSCAFF', 'D:/all_dev/projects/odin/oscaff/scaffolds', 'User')
```

Elsewhere, add it to `~/.profile`:

```sh
export ODIN_OSCAFF=/path/to/oscaff/scaffolds
```

### 2. Load the PowerShell module

This folder is the module (`oscaff.psd1` is the manifest, `oscaff.psm1`
the code). Load it from `$PROFILE`, using either of these lines:

```powershell
# Load it at startup
Import-Module D:/all_dev/projects/odin/oscaff
# or let PowerShell find it and load it on first use of `oscaff`
$env:PSModulePath = "D:/all_dev/projects/odin;$env:PSModulePath"
```

### 3. Put `oscaff.sh` on your PATH (sh users)

Copy or link it, e.g. to `~/.local/bin/oscaff`, then `chmod +x`.

### Also needed

`git` initialises the repo and fetches the otui/ogui deps; without it the
project still scaffolds, minus git. `odin` builds the result. Projects are
always created in the current directory.

## Usage

PowerShell module:

```powershell
oscaff game -Type raylib          # game loop with init/update/draw
oscaff game -t raylib -Demo
oscaff app -t otui                # terminal UI (fetches deps/otui)
oscaff my-lib -Lib                # library + test file
Get-Help oscaff -Full
```

sh (and `oscaff.ps1`, same flags):

```sh
oscaff game --type raylib
oscaff game --type raylib --demo
oscaff app --type otui
oscaff my-lib --lib
```

## Options

| Module | Scripts | Meaning |
| ------ | ------- | ------- |
| `-Type <t>` | `-t, --type <t>` | `standard`, `raylib`, `otui`, `ogui` (default `standard`; scripts also accept `-type`) |
| `-Demo` | `--demo` | Fancier showcase variant of the type |
| `-Lib` | `--lib` | Library instead of executable (ignores the type) |
| `-Ref <ref>` | `--ref <ref>` | Git ref for the otui/ogui dependency (default: try `main`, `master`, `HEAD`) |

The scripts treat an unknown `-` option as an error rather than ignoring it.
The module's errors are terminating but don't close your session.

## Layout

```text
oscaff.psd1  oscaff.psm1        # PowerShell module (manifest + code)
oscaff.ps1  oscaff.sh           # script entry points (same UX)
scaffolds/
  standard/  raylib/  otui/  ogui/   # bin.odin + bin-demo.odin each
  standard/  lib.odin, lib-test.odin, lib-demo.odin, lib-demo-test.odin
  shared/    build-bin.*, build-lib.*, gitignore, ols.json, ols-deps.json
```

A new project gets `src/<name>.odin` (libs also `src/<name>_test.odin`),
`bin/`, `test/` (bins), `build.bat` + `build.sh`, `.gitignore`, `ols.json`
and a git repo. The `otui`/`ogui` types fetch their library into `deps/`
via `git subtree` (with `main`/`master`/`HEAD` fallback); offline, the
script prints the manual command and the project still scaffolds.

Placeholder substitution: `__PROJECT__` (name as given), `__PACKAGE__`
(name sanitized to an Odin identifier) and `__EXE__` (`_` becomes `-`).

Edit the files under the `ODIN_OSCAFF` folder and the next project picks
them up; no rebuild needed.

## Building a generated project

`build.bat [mode]` / `./build.sh [mode]`; `help` lists the modes.

| Mode | Odin flags | Use |
| ---- | ---------- | --- |
| `debug` (default) | `-debug -o:none` | Fastest compile, full debug info; for the debugger |
| `dev` | `-debug -o:minimal` | Runs faster than debug, still debuggable, compiles far faster than release |
| `release` | `-o:speed` | Full optimisation, no debug info; slowest compile |

Executables go to `bin/<exe>`. Libraries run `odin test src` in the chosen
mode. An unknown mode prints the help and exits 1.

## Notes

- Generated projects build with their own `build.bat`/`build.sh` and
  need no other tooling.
- The generated `build.bat` is always CRLF and `build.sh` always LF,
  whatever the template's line endings.
- The layout matches `opm` (`src/`, `bin/`, `test/`, `deps/`, `ols.json`),
  so `opm build`/`opm test` also work inside generated projects.
- `build.sh` needs `chmod +x` (the scripts do this); `build.bat` runs as is
  (from PowerShell: `.\build.bat`).
