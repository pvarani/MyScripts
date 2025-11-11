function Get-ModuleScriptExports {
    [CmdletBinding()]
    [OutputType([object[]])]
    param(
        [Parameter(Mandatory=$true, Position=0)]
        [string[]]$Path
    )
    $resultAnd = $true
    ($Path | Test-Path) | % {
        $resultAnd = $resultAnd -and $_
    }
    if (-not ($resultAnd)) {
        Write-Host "Invalid resources" -f Red
        return
    }

    $pathItem = [System.IO.FileInfo[]](Get-Item $Path)
    # $pathItem.FullName | ft
    $pathItemExtension = $pathItem.Extension | Select-Object -Unique 
    if (($pathItemExtension -is [array]) -or ($pathItemExtension.substring(1) -ne "ps1")) {
        Write-Host "Invalid types", $pathItemExtension -f Red
        return
    }
    $moduleScriptExports = $pathItem.FullName | FileFilterForScript
    return $moduleScriptExports
}

function Get-ModuleFolderScripts {
    [CmdletBinding()]
    [OutputType([string[]])]
    param(
        [Parameter(Mandatory=$true, Position=0)]
        [string]$Path
    )
    $pathItem = (Get-Item $Path)
    if ($pathItem.PSIsContainer) {
        # Set-Location $pathItem
        $scriptPaths = Get-ChildItem -Path $pathItem -Filter "*.ps1"
        $scriptPaths = $scriptPaths.fullname
        $scriptPaths = $scriptPaths | where-Object { $_ -NotMatch "op.ps1$" }
        $scriptPaths = $scriptPaths | where-Object { $_ -NotMatch "test.ps1$" }
    }
    return $scriptPaths
}

function Get-ModuleFolderInfo {
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory=$true, Position=0)]
        [string]$Path
    )
    if ($Path -is [array]) {
        Write-Host "Warn. no array =", ($Path -is [array]) -f DarkRed
    }
    $pathItem = (Get-Item $Path)
    if (!($pathItem.PSIsContainer)) {
        Write-Host "Invalid resources" -f Red
        return
    }
    $pathItem = $pathItem.FullName
    $moduleVersion = Split-Path $pathItem -Leaf
    $moduleName = Split-Path $pathItem -Parent
    $moduleName = Split-Path $moduleName -Leaf
    $ht = @{
        ModuleFolder = $pathItem
        ModuleVersion = $moduleVersion
        ModuleName = $moduleName
    }
    return $ht
}

function Get-ModuleFolderExportsInfo {
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory=$true, Position=0)]
        [object[]]$ExportsInfo
    )
    $ht = @{
        ScriptsAdded = @()
        FunctionsExport = @()
        CmdletsExport  = @()
        AliasesExport  = @()
        VariablesExport  = @()
    }

    foreach ($info in $ExportsInfo) {
	    $ht.ScriptsAdded += $info.name
	    $ht.FunctionsExport += $info.function
	    $ht.CmdletsExport  += $info.function
	    $ht.AliasesExport  += $info.alias
	    $ht.VariablesExport  += $info.variable
    }
    return $ht
}

function Set-ModuleManifest {
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory=$true, Position=0)]
        [hashtable]$ModuleFolder
    )
    $ManifestInfo = $ModuleFolder
    $manifestFile = $ManifestInfo.ModuleName + ".psd1"
    $rootModuleFile = $ManifestInfo.ModuleName + ".psm1"
    $exports = $ModuleFolder.Exports

		$authorname = $ENV:username
		$companyname = $ENV:username
    $moduleSettings = @{
        Path = $manifestFile
        RootModule = $rootModuleFile
        ModuleVersion = $ManifestInfo.ModuleVersion 
        Author = $authorname
        CompanyName = $companyname
        FunctionsToExport = $exports.FunctionsExport + $exports.CmdletsExport
        CmdletsToExport = $exports.CmdletsExport
        VariablesToExport = $exports.VariablesExport
        AliasesToExport = $exports.AliasesExport
        # RequiredModules = @{@('Utils')}
        # ScriptsToProcess = $ScriptsToProcess
    }    
    $topNestedModules = $ManifestInfo.ModuleName + ".ps1"
    if (Test-Path -Path  $topNestedModules) {
        # Write-Host $topScript -f Yellow
        $moduleSettings.Add("NestedModules", @($topNestedModules))
    }
    # $moduleSettings | ft

    $rootModule = @()
    foreach ($script in $ManifestInfo.ScriptsAdded) {
        $rootModule += ('. "$PSScriptRoot\{0}.ps1"' -f $script)
    }
    $defmodule = Get-Content "$PSScriptRoot\default-module.txt"
    $rootModule += $defmodule
    # $rootModule | ft
    $rootModule | Set-Content $rootModuleFile

    # write-host "Create Manifest", $manifestFile
    New-ModuleManifest @moduleSettings
    # write-host "Test Manifest", $manifestFile
    $testresult = Test-ModuleManifest $manifestFile
    $testresult | fl
}
