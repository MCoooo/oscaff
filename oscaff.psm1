# oscaff - scaffold a new Odin project from disk templates (PowerShell module).
# Templates come from $env:ODIN_OSCAFF, which must point at the scaffolds
# folder itself (the one containing standard/, raylib/, otui/, ogui/, shared/).

$script:OtuiUrl = 'https://github.com/MCoooo/otui.git'
$script:OguiUrl = 'https://github.com/MCoooo/ogui.git'

function New-OdinProject {
	<#
	.SYNOPSIS
	Scaffold a new Odin project in the current directory.

	.DESCRIPTION
	Creates <Name>/ with src/<Name>.odin, bin/, test/ (executables),
	build.bat, build.sh, .gitignore, ols.json and a git repo. The otui and
	ogui types fetch their library into deps/ via git subtree.

	Requires $env:ODIN_OSCAFF: the path to the scaffolds folder (the one
	containing standard/, raylib/, otui/, ogui/ and shared/).

	Placeholders __PROJECT__, __PACKAGE__ and __EXE__ are substituted.

	.PARAMETER Name
	Project name: letters, digits, - and _.

	.PARAMETER Type
	standard (default), raylib, otui or ogui.

	.PARAMETER Demo
	Fancier showcase variant of the type.

	.PARAMETER Lib
	Library with a test file instead of an executable (ignores -Type).

	.PARAMETER Ref
	Git ref for the otui/ogui dependency (default: tries main, master, HEAD).

	.EXAMPLE
	oscaff game -Type raylib

	.EXAMPLE
	oscaff app -t otui -Demo

	.EXAMPLE
	New-OdinProject my-lib -Lib
	#>
	[CmdletBinding()]
	param(
		[Parameter(Mandatory, Position = 0)]
		[string] $Name,

		[ValidateSet('standard', 'raylib', 'otui', 'ogui')]
		[string] $Type = 'standard',

		[switch] $Demo,

		[switch] $Lib,

		[string] $Ref
	)

	$ErrorActionPreference = 'Stop'

	# Terminating error reported at the caller, without killing the session
	# (never `exit` inside a module function).
	function Fail($msg) {
		$err = [System.Management.Automation.ErrorRecord]::new(
			[System.InvalidOperationException]::new("oscaff: $msg"),
			'OscaffError',
			[System.Management.Automation.ErrorCategory]::InvalidArgument,
			$null)
		$PSCmdlet.ThrowTerminatingError($err)
	}

	if ($Name -notmatch '^[A-Za-z0-9_][A-Za-z0-9_-]*$') {
		Fail "Invalid project name '$Name' (use letters, digits, - _)"
	}
	# Absolute from here on: .NET file APIs ignore the session location.
	$dest = Join-Path (Get-Location).Path $Name
	if (Test-Path $dest) { Fail "Directory '$Name' already exists" }

	$type = $Type
	if ($Lib) {
		if ($PSBoundParameters.ContainsKey('Type') -and $Type -ne 'standard') {
			Write-Host 'Note: -Lib ignores -Type; creating a standard library.'
		}
		$type = 'standard'
	}

	$scaffolds = $env:ODIN_OSCAFF
	if (-not $scaffolds) {
		Fail 'ODIN_OSCAFF is not set; point it at the scaffolds folder (the one containing standard/ and shared/)'
	}
	if (-not (Test-Path (Join-Path $scaffolds 'shared') -PathType Container)) {
		Fail "ODIN_OSCAFF='$scaffolds' is not a scaffolds folder (no shared/ inside)"
	}

	if ($Lib) {
		$srcFile = if ($Demo) { 'lib-demo.odin' } else { 'lib.odin' }
		$testFile = if ($Demo) { 'lib-demo-test.odin' } else { 'lib-test.odin' }
		$entry = Join-Path $scaffolds "standard/$srcFile"
		$entryTest = Join-Path $scaffolds "standard/$testFile"
		$buildBat = Join-Path $scaffolds 'shared/build-lib.bat'
		$buildSh = Join-Path $scaffolds 'shared/build-lib.sh'
	} else {
		$srcFile = if ($Demo) { 'bin-demo.odin' } else { 'bin.odin' }
		$entry = Join-Path $scaffolds "$type/$srcFile"
		$entryTest = $null
		$buildBat = Join-Path $scaffolds 'shared/build-bin.bat'
		$buildSh = Join-Path $scaffolds 'shared/build-bin.sh'
	}
	$olsName = if ($type -eq 'otui' -or $type -eq 'ogui') { 'ols-deps.json' } else { 'ols.json' }
	$olsFile = Join-Path $scaffolds "shared/$olsName"
	$gitignoreFile = Join-Path $scaffolds 'shared/gitignore'

	$required = @($entry, $buildBat, $buildSh, $olsFile, $gitignoreFile)
	if ($Lib) { $required += $entryTest }
	foreach ($f in $required) {
		if (-not (Test-Path $f)) { Fail "Missing scaffold file: $f" }
	}

	$package = $Name -replace '-', '_'
	if ($package -match '^[0-9]') { $package = "_$package" }
	$exe = $Name -replace '_', '-'

	New-Item -ItemType Directory $dest, "$dest/src", "$dest/bin" | Out-Null
	if (-not $Lib) { New-Item -ItemType Directory "$dest/test" | Out-Null }

	$noBom = [System.Text.UTF8Encoding]::new($false)
	# -Eol forces line endings: CRLF for .bat (cmd misparses labels with LF),
	# LF for .sh (sh chokes on CR).
	function Install-Template($from, $to, $Eol) {
		$text = [System.IO.File]::ReadAllText($from)
		$text = $text.Replace('__PROJECT__', $Name).Replace('__PACKAGE__', $package).Replace('__EXE__', $exe)
		if ($Eol) { $text = $text -replace '\r?\n', $Eol }
		[System.IO.File]::WriteAllText($to, $text, $noBom)
	}

	Install-Template $entry "$dest/src/$Name.odin"
	if ($Lib) { Install-Template $entryTest "$dest/src/${Name}_test.odin" }
	Install-Template $buildBat "$dest/build.bat" "`r`n"
	Install-Template $buildSh "$dest/build.sh" "`n"
	Copy-Item $gitignoreFile "$dest/.gitignore"
	Copy-Item $olsFile "$dest/ols.json"

	$depUrl = $null
	if (-not $Lib) {
		if ($type -eq 'otui') { $depUrl = $script:OtuiUrl }
		elseif ($type -eq 'ogui') { $depUrl = $script:OguiUrl }
	}
	if (Get-Command git -ErrorAction SilentlyContinue) {
		Push-Location $dest
		# Native stderr trips $ErrorActionPreference='Stop', so relax it here and
		# judge git purely by exit code.
		$ErrorActionPreference = 'Continue'
		try {
			git init *> $null
			if ($LASTEXITCODE -ne 0) {
				Write-Host 'Warning: git init failed, skipping git setup'
			} elseif ($depUrl) {
				$depName = $depUrl.Split('/')[-1] -replace '\.git$', ''
				git rev-parse --verify HEAD *> $null
				$haveHead = $LASTEXITCODE -eq 0
				if (-not $haveHead) {
					git add . *> $null
					git commit -m 'Initial commit before adding subtree' *> $null
					git rev-parse --verify HEAD *> $null
					$haveHead = $LASTEXITCODE -eq 0
				}
				if (-not $haveHead) {
					Write-Host 'Note: could not create an initial commit (missing user.name/user.email?).'
					Write-Host "Fetch it later from inside $Name : git subtree add --prefix deps/$depName $depUrl main --squash"
				} else {
					$refs = if ($Ref) { @($Ref) } else { @('main', 'master', 'HEAD') }
					$ok = $false
					foreach ($r in $refs) {
						Write-Host "Trying to add $depUrl as subtree from ref '$r'..."
						git subtree add --prefix "deps/$depName" $depUrl $r --squash *> $null
						if ($LASTEXITCODE -eq 0) { $ok = $true; break }
					}
					if ($ok) {
						Write-Host "Dependency $depName added."
					} else {
						Write-Host "Note: could not fetch $depUrl automatically (offline?)."
						Write-Host "Run from inside $Name : git subtree add --prefix deps/$depName $depUrl main --squash"
					}
				}
			}
		} finally {
			$ErrorActionPreference = 'Stop'
			Pop-Location
		}
	} else {
		Write-Host 'Warning: git not found, skipping git initialization'
	}

	$kind = if ($Lib) { 'library' } else { 'executable' }
	$flavor = if ($Demo) { "$type demo" } else { $type }
	Write-Host "Odin $kind project '$Name' ($flavor) scaffolded."
	Write-Host "Next: cd $Name"
	Write-Host 'Then: .\build.bat (Windows) or ./build.sh (sh)'
}

Set-Alias -Name oscaff -Value New-OdinProject

Export-ModuleMember -Function New-OdinProject -Alias oscaff
