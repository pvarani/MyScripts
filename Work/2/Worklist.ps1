# WIP
function Test-IsWorkspace {
    [Alias("IsWorkspace", "TestIsWorkspace")]
    
    [OutputType([bool])]
    Param(
        [string]$Path
    )
    if (-not ($Path)) {
        $Path = Get-Location
    }
    $currentLocation = $Path | Get-Item
    # TODO, DOES WORKSPACE NEED TO BE FileWorkName PATTERNS
    $IsWorkspace = (($currentLocation.BaseName | GetFileWorkName) -eq $currentLocation.BaseName)
    $IsWorkspace = $IsWorkspace -and !(Test-Path ("{0}\{1}.lnk" -f $currentLocation.FullName, $currentLocation.BaseName))
    # log IsWorkspace, $IsWorkspace -f Cyan
    
    $workfilesPath = ("{0}\{1}.workfiles" -f $currentLocation.FullName, $currentLocation.BaseName)
    $IsWorkspace = $IsWorkspace -or (Test-Path $workfilesPath)
    return $IsWorkspace
}

function Get-Workfiles {
    [CmdletBinding()]
    [OutputType([string[]])]
    Param(
        [Parameter(Mandatory=$false, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )
    if (-not ($Path)) {
        $Path = Get-Location
    }
    $worklist = @()
    $currentLocation = ($Path | Get-Item)
    $workfilesPath = ("{0}\{1}.workfiles" -f $currentLocation.FullName, $currentLocation.BaseName)
    if (Test-Path -Path $workfilesPath) {
        $worklist = Get-Content -Path $workfilesPath -ErrorAction SilentlyContinue
    }
    return $worklist
}

function Add-Workfiles {
    [CmdletBinding()]
    [Alias("AddWorkfiles")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("Resource")]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path
    )
    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen

    # log SimpleCommand, $($SimpleCommand | Format-List | Out-String) -f DarkGreen

    $IsWorkspace = Test-IsWorkspace
    
    $currentLocation = Get-Location | Get-Item
    $workfilesPath = ("{0}\{1}.workfiles" -f $currentLocation.FullName, $currentLocation.BaseName)
        
    $pathrefs = [string[]]$($Path | Group-Object).Values
    if (!$pathrefs) {
        return $workfilesPath
    }
    # write-host PathRefs, $pathrefs -f Gray

    $worklist = Get-Workfiles
    if (!$worklist) {
        Set-Content -Path $workfilesPath -Value $pathrefs
        return $workfilesPath
    }

    $comparisonResult = Compare-Object  -ExcludeDifferent -IncludeEqual -ReferenceObject $worklist -DifferenceObject $pathrefs
    $comparisons = [string[]]$comparisonResult.InputObject
    # write-host $comparisons.length -f Yellow
    # write-host $comparisons -f Yellow

    $tmp = $comparisonResult | Format-List | Out-String
    # write-host $comparisonResult.length, $tmp -f Cyan
        
    if (!$comparisons.length) {
        # ADD ALL
        Add-Content -Path $workfilesPath -Value $pathrefs
    }
    elseif ($comparisons.length -eq $pathrefs.length) {
        #DO NOTHING
    }
    else {
        # ADD MISSING
        $diffArray = [string[]]$($pathrefs | Where-Object { $comparisons -notcontains $_ })
        Add-Content -Path $workfilesPath -Value $diffArray
        # log $diffArray.length, $diffArray -f Cyan
    }
    

    return $workfilesPath
}
