@{
	RootModule           = 'oscaff.psm1'
	ModuleVersion        = '0.1.0'
	GUID                 = 'c714108f-47ff-4d33-b9e9-6fafb9b050bf'
	Description          = 'Scaffold a new Odin project from disk templates. Requires $env:ODIN_OSCAFF (path to the scaffolds folder).'
	PowerShellVersion    = '5.1'
	CompatiblePSEditions = @('Desktop', 'Core')
	FunctionsToExport    = @('New-OdinProject')
	AliasesToExport      = @('oscaff')
	CmdletsToExport      = @()
	VariablesToExport    = @()
}
