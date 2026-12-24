#!/usr/bin/env pwsh
# oscaff - scaffold a new Odin project from disk templates.
# Usage: oscaff.ps1 <name> [--type <t>] [--demo] [--lib] [--ref <ref>]
# Thin wrapper: parses GNU-style flags, then calls New-OdinProject from
# the oscaff module next to it (oscaff.psd1; the same command it exposes as `oscaff`).
$ErrorActionPreference = 'Stop'

# Usage errors go to stderr with exit 1 and no stack trace, regardless of
# $ErrorActionPreference (Write-Error would throw under 'Stop').
function Fail($msg) {
	[Console]::Error.WriteLine("oscaff: $msg")
	exit 1
}

function Show-Help {
	Write-Host @'
oscaff - scaffold a new Odin project from disk templates.

Usage: oscaff.ps1 <name> [options]

Options:
  -t, --type <type>   Project type: standard, raylib, otui, ogui
                      (default: standard; -type also accepted)
  --demo              Fancier showcase variant of the type
  --lib               Library instead of executable (ignores --type)
  --ref <ref>         Git ref for the otui/ogui dependency (default: main)
  -h, --help          Show this help

The entry file is named <name>.odin and placeholders __PROJECT__,
__PACKAGE__ and __EXE__ are substituted.

Requires ODIN_OSCAFF: the path to the scaffolds folder (the one
containing standard/, raylib/, otui/, ogui/ and shared/).

Examples:
  oscaff.ps1 game --type raylib     # game loop with init/update/draw
  oscaff.ps1 game --type raylib --demo
  oscaff.ps1 app --type otui        # terminal UI (fetches deps/otui)
  oscaff.ps1 my-lib --lib           # library + test file
'@
}

$name = $null
$type = 'standard'
$typeGiven = $false
$demo = $false
$lib = $false
$ref = $null

$i = 0
while ($i -lt $args.Count) {
	$a = $args[$i]
	if ($a -eq '-t' -or $a -eq '--type' -or $a -eq '-type') {
		$i++
		if ($i -ge $args.Count) { Fail '--type needs a value (standard|raylib|otui|ogui)' }
		$type = $args[$i]
		$typeGiven = $true
	} elseif ($a.StartsWith('--type=')) {
		$type = $a.Substring(7)
		$typeGiven = $true
	} elseif ($a -eq '--demo') {
		$demo = $true
	} elseif ($a -eq '--lib') {
		$lib = $true
	} elseif ($a -eq '--ref') {
		$i++
		if ($i -ge $args.Count) { Fail '--ref needs a value' }
		$ref = $args[$i]
	} elseif ($a.StartsWith('--ref=')) {
		$ref = $a.Substring(6)
	} elseif ($a -eq '-h' -or $a -eq '--help' -or $a -eq 'help') {
		Show-Help
		exit 0
	} elseif ($a.StartsWith('-')) {
		Fail "Unknown option: $a"
	} else {
		if ($null -ne $name) { Fail "Unexpected argument: $a" }
		$name = $a
	}
	$i++
}

if ($null -eq $name) { Show-Help; exit 1 }
if ($type -notin @('standard', 'raylib', 'otui', 'ogui')) {
	Fail "Unknown type '$type' (want standard|raylib|otui|ogui)"
}

# All the work lives in the module next to this script.
Import-Module (Join-Path $PSScriptRoot 'oscaff.psd1') -Force

$params = @{ Name = $name; Demo = $demo; Lib = $lib }
if ($typeGiven) { $params.Type = $type }
if ($ref) { $params.Ref = $ref }
try {
	New-OdinProject @params
} catch {
	# The module's messages already carry the 'oscaff:' prefix.
	[Console]::Error.WriteLine($_.Exception.Message)
	exit 1
}
