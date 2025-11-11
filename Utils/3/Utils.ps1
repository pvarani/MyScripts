
. "$PSScriptRoot\UtilBase.ps1"
. "$PSScriptRoot\Resources.ps1"
. "$PSScriptRoot\UtilLib.ps1"
. "$PSScriptRoot\Shortcut.ps1"
. "$PSScriptRoot\UtilLibTools.ps1"

Set-Variable -Name TestSample -Value "TestSampleVariable"

<# IN PSM1 ONLY
Export-ModuleMember -Function * -Alias * -Cmdlet * -Variable *
# Export-ModuleMember -Cmdlet * -Variable *
#>
