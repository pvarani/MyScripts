# Import-Module Utils -Version 2.0

function Get-JunctionLink { 
    [CmdletBinding()]

    [OutputType([object])]
    Param(
        [Parameter(Mandatory=$true, Position=0, ValueFromPipeline)]
        [ValidateNotNullOrEmpty()]
        [Alias("JunctionPath")]
        [string[]]$Path
    )
    begin {
        $all = [System.Collections.Generic.List[Object]]::new()
    }
    process {
        $junctionItem = ($Path | Get-Item) | Where-Object { $_.LinkType -match "Junction" }
        if (-not ($junctionItem)) {
            return $null
        }
        if ($junctionItem.LinkType -ne "Junction") {
            return $null
        }
        $ht = @{
            "Name" = $junctionItem.Name
            "FullName" = $junctionItem.FullName
            "Target" = $junctionItem.Target
            "LinkType" = $junctionItem.LinkType
            "TargetMatch" = ($targetPath -eq $junctionItem.Target)
        }
        # return ([pscustomobject]$ht)
        $all.Add([pscustomobject]$ht)
    }
    end {
        $all
    }
}

function Set-JunctionLink { 
    [CmdletBinding()]

    [OutputType([object])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [Alias("JunctionPath")]
        [string]$Path,
        [Parameter(Mandatory=$true, Position=1)]
        [ValidateNotNullOrEmpty()]
        [string]$TargetPath
    )
    if (-not (Test-Path $TargetPath)) {
        return $null
    }
    $TargetPathItem = $($TargetPath | Get-Resources)   
    if (-not ($TargetPathItem)) {
        write-host TargetPathItem, $TargetPathItem -f Red
        return $null
    }
    elseif (Test-Path $Path) {
        return (Get-JunctionLink $Path)
    }
    else {
        $result = $(New-Item -ItemType Junction -Path $Path -Target $TargetPathItem)
        sleep -Seconds 5
        return (Get-JunctionLink $Path)
    }
    <#
    return $null
    $TargetPathItem = $($TargetPath | Get-Resources)   
    if (-not ($TargetPathItem)) {
        return $null
    }
    if (![System.IO.Path]::IsPathRooted($Path)) {
        $Path = "$(get-location)\$Path"
    }
    # write-host $Path
    # write-host $TargetPathItem
    if (-not (Test-Path $Path)) {
        $result = $(New-Item -ItemType Junction -Path $Path -Target $TargetPathItem)
        sleep -Seconds 5
    }
    $junctionItem = $Path | Get-Item
    # $junctionItem | fl
    $ht = @{
        "Name" = $junctionItem.Name
        "Target" = $junctionItem.Target
        "LinkType" = $junctionItem.LinkType
        "TargetMatch" = ($targetPath -eq $junctionItem.Target)
    }
    # $ht | fl
    return ([pscustomobject]$ht)
    #>
}

function Invoke-JunctionLink { 
    [CmdletBinding()]

    [OutputType([object])]
    Param(
        [Parameter(Mandatory=$true, Position=0, ValueFromRemainingArguments=$true)]
        [ValidateNotNullOrEmpty()]
        [Alias("JunctionPath")]
        [string[]]$Path
    )
    $pathtest = (Test-Path -Path $Path)
    if (-not ($pathtest -contains $true)) {
        return $null # MUST HAVE A VALID PATH
    }
    $item = [object[]] (get-item $Path -ErrorAction SilentlyContinue)
    if ($item.LinkType -eq "Junction") {
        return $(Get-JunctionLink $item) # HANDLE JUNCTION (ALLOWS MULTIPLE)
    }
    elseif ($item.length -gt 1) {
        return $null # ONLY ONE LINK
    }
    else {
        # Write-Host ($item[0].fullname) -f Cyan
        $junctionpath = $path[0]
        $targetpath = $path[-1]
        if ($junctionpath -eq $targetpath) {
            $junctionpath = $item[0].basename
            $junctionpath = $junctionpath -replace "\s*-\s+.*$", ""
        }
        else {
            if (0 -eq ([Array]::IndexOf($pathtest, $true))) {
                $junctionpath = $path[-1]  # HANDLE REVERSE OF TARG JUNCT
            }
        }

        $result = (Set-JunctionLink $junctionpath $item[0].fullname)
        return $result
    }
}

Set-Alias -Name JunctionLink -Value Invoke-JunctionLink

$testing = {
    $loc = "$Scripts\..\Tools\Work"
    Set-Location $loc

    $sc = "$loc\0 - Shortcut.lnk"
    $sc = $(get-item $sc)
    # $sc | ft
    $sc = Shortcut "$loc\0 - Shortcut.lnk"
    # $sc = get-item $sc
    # $sc | ft

    $result = JunctionLink "$loc\test"
    $result = JunctionLink "$loc\0 - Shortcut.lnk"
    $result = JunctionLink @($result[0].name, $result[0].name, $result[0].name, $result[0].name)
    $result | fl
    $result = JunctionLink @("2.0 - Shortcut.lnk","0 - Shortcut","2.0 - Shortcut.lnk","2.0 - Shortcut.lnk","0 - Shortcut")


    $result = $null
    $result = JunctionLink @("20", "2.0 - Shortcut.lnk")
    $result | fl
    exit
    Set-Location "$PSScriptRoot"
    Set-Workfolder
    JunctionLink "2" 
    # Get-JunctionLink @("2", "2", "$loc\test")

    $Path = "2"
    $realizedPaths = $($Path | Get-Item)  
    # $jobs = [object[]]($realizedPaths | Where-Object { $_.Extension -match ".RCJ" })
    $jobs = [object[]]($realizedPaths | Where-Object { $_.LinkType -match "Junction" })
    $jobs | ft
    $jobs | fl
}
# &$testing
