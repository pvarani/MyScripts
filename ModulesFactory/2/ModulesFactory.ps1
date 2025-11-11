Import-Module Utils # -Version 2.0
Import-Module Work # -Version 2.0

. $PSScriptRoot\ModulesFactoryTools.ps1
. $PSScriptRoot\ScriptExportsHelper.ps1
. $PSScriptRoot\ModulesFactoryOp.ps1

Set-Variable -Name TestSample -Value "TestSampleVariable"

<# IN PSM1 ONLY
Export-ModuleMember -Function * -Alias * -Cmdlet * -Variable *
# Export-ModuleMember -Cmdlet * -Variable *
#>
