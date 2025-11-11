
function script:Invoke-ModulesFactory {
[CmdletBinding()]
Param(
    [Parameter(Position=0, ValueFromRemainingArguments=$true)]
    [string[]]$Path,
    [Alias("IsTest")]
    [switch]$Test
)


    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen

    $realizedPaths = $($Path | Get-Resources)   
    $realizedPaths = $($realizedPaths | Get-Item)  

    if (!$realizedPaths) {
        log "ERR!EMPTY-Resource-List!", ("{0}" -f $Path.Length) -f Red
        return $null
    }
    $folders = [object[]]$($realizedPaths | Where-Object { $_.PSIsContainer } )
    $files = [object[]]$($realizedPaths | Where-Object { !($_.PSIsContainer) } )


$moduleFolder = Get-ModuleFolderInfo $($folders)
if (!$moduleFolder){
    Write-Host "Invalid resources" -f Red
    exit
}
Set-Location $moduleFolder.ModuleFolder

$BuildModule = {
    param(
        [Parameter(Mandatory=$true, Position=0)]
        [hashtable]$moduleFolder
    )
    $moduleScriptNames = Get-ModuleFolderScripts $moduleFolder.ModuleFolder
    $moduleScriptExports = Get-ModuleScriptExports $moduleScriptNames
    $moduleExports = Get-ModuleFolderExportsInfo $moduleScriptExports
    $moduleFolder.Add("Exports", $moduleExports)
    Set-ModuleManifest $moduleFolder

}

if (!$Test) {
    & $BuildModule $moduleFolder
    $testresult = Test-ModuleManifest ("{0}.psd1" -f $moduleFolder.ModuleName)
    $testresult | fl
}
Import-Module -Name $moduleFolder.ModuleName -Force -Version $moduleFolder.ModuleVersion -Verbose


if ($Test) {
    $GetAllLoadedModule = {
        write-host "GetAllLoadedModule", ".." -f DarkGreen		
        Get-Module ### Get modules imported into the current session
    }
    & $GetAllLoadedModule

    $ExamineTargetModule = {
        param(
            [Parameter(Mandatory=$true, Position=0)]
            [string]$moduleName
        )
        write-host "ExamineTargetModule", ".." -f DarkGreen		
        # Get-Module -ListAvailable -All    ### Get all exported files
        # Get-Module -ListAvailable 
        # Get-Module -ListAvailable | select-object -property name,path | Format-List
        # Get-InstalledModule | Select-Object -Property Name, Type, InstalledLocation
        
        $TargetModule = Get-Module $moduleName 
        
        $TargetModule  | Format-List

        write-host ($TargetModule | Select-Object Name, ExportedCommands | out-string) -f Cyan
        write-host ($TargetModule | Select-Object Name, ExportedCmdlets | out-string) -f Cyan
        write-host ($TargetModule | Select-Object Name, ExportedVariables | out-string) -f Cyan
        write-host ($TargetModule | Select-Object Name, ExportedAliases | out-string) -f Cyan
        # write-host ($TargetModule  |  get-member| out-string) -f Cyan
    }
    & $ExamineTargetModule $moduleFolder.ModuleName
}

}
Set-Alias -Name ModulesFactory -Value Invoke-ModulesFactory -Scope script
