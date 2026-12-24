# oscaff — where we are (2026-12-24)

Script-based Odin project scaffolder. Lives here, next to `opm`
(`D:/all_dev/projects/odin/oscaff`). `opm` itself was not changed.

## Decisions (user's calls)

- Separate `oscaff` scripts instead of extending `opm`.
- `--type standard|raylib|otui|ogui` plus `--demo` for showcase variants.
- Entry file is `<name>.odin` for executables and libraries alike.
- `-type` (single dash) accepted as an alias; unknown flags are errors.
- `ODIN_OSCAFF` is **required** and points at the scaffolds folder itself.
  No fallback (not the script dir, not the repo root). Scripts/module can
  live anywhere.
- PowerShell side is a **module**; the repo root is the module folder
  (`oscaff.psd1` + `oscaff.psm1`, moved there by the user). No junction:
  load via `Import-Module D:/all_dev/projects/odin/oscaff` or by adding
  `D:/all_dev/projects/odin` to `PSModulePath`.
- Generated build scripts have modes `debug` (default), `dev`, `release`,
  plus `help`.

## Layout

- `oscaff.psd1` (manifest) + `oscaff.psm1` (code) — PowerShell module:
  `New-OdinProject`, alias `oscaff` (PS-style params, ValidateSet on -Type).
  Holds all the PowerShell logic; errors throw without ending the session.
- `oscaff.ps1` — thin wrapper: GNU-style flags, imports `oscaff.psd1` next
  to it, calls the module; errors -> stderr + exit 1.
- `oscaff.sh` — standalone POSIX sh version, same UX as `oscaff.ps1`.
- `scaffolds/<type>/bin.odin`, `bin-demo.odin` for all four types.
- `scaffolds/standard/` also holds `lib.odin`, `lib-test.odin`,
  `lib-demo.odin`, `lib-demo-test.odin` (`--lib` ignores `--type`).
- `scaffolds/shared/` — `build-bin.*`, `build-lib.*`, `gitignore`,
  `ols.json`, `ols-deps.json`. Shared by every type.
- Placeholders: `__PROJECT__`, `__PACKAGE__`, `__EXE__`.

## Build modes (scaffolds/shared/build-*)

| Mode | Flags |
| ---- | ----- |
| `debug` (default) | `-debug -o:none` |
| `dev` | `-debug -o:minimal` |
| `release` | `-o:speed` |

`help`/`-h`/`--help`/`/?` print the table; unknown mode -> help + exit 1.
Libs apply the mode to `odin test src`. Generated `build.bat` is forced to
CRLF and `build.sh` to LF by both oscaff.sh (awk) and the module, because
Git Bash sed dropped the CRs and cmd misparses labels in LF batch files.

## Verification

2026-12-23: every type/variant scaffolded and built via `build.bat`;
otui/ogui deps fetched from GitHub; error cases exit 1.

2026-12-24: module runs in pwsh 7.6 and Windows PowerShell 5.1 from outside
the repo, autoloads via PSModulePath. All four build modes + help + bad
mode tested in `.bat` (PowerShell/cmd) and `.sh` (Git Bash) for an exe
and a lib; a broken source exits 1. otui via `oscaff.ps1` builds in dev.

Gotcha: with `NoDefaultCurrentDirectoryInExePath=1` (set inside Claude Code)
cmd's bare `build.bat` resolves to `C:\dev\tools\ols\build.bat` on PATH;
use `.\build.bat`. The end-of-run hint says so.

## Known finding

Local `otui` checkout is ahead of GitHub `main` (mouse kinds/buttons,
`Faint`, `cursor_show`, paste/diagnostics). The otui demo targets the
published API so fresh scaffolds build; revisit after a push.

## Open / next

- User's machine setup not done yet: set `ODIN_OSCAFF` (user env var) and
  add the module line to `$PROFILE`; put `oscaff.sh` on PATH if wanted.
- Push `otui`, then upgrade the otui demo to the new API.
- Decide `opm --type`'s future (keep vs. trim to plain projects).
