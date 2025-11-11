$Green = [System.ConsoleColor]::Green
$Yellow = [System.ConsoleColor]::Yellow
$Red = [System.ConsoleColor]::Magenta

function script:FindThePath { 
    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )

    $light = $Yellow    
        
                
    $IsAbsolute = $(Split-Path -Path $Path -IsAbsolute)     
            
    $IsRooted = $([System.IO.Path]::IsPathRooted($Path))
    # $IsPathFullyQualified = $([System.IO.Path]::IsPathFullyQualified($Path))
    $FullPath = $([System.IO.Path]::GetFullPath($Path))
    
    write-host $Path -ForegroundColor Yellow
    write-host $IsRooted
    # write-host $IsPathFullyQualified
    write-host $FullPath
        
    $IsFound = $(Test-Path -LiteralPath $Path)
        
    if (!$IsFound -and (!$IsAbsolute -and $IsRooted)) {
        if ($Path -match "^\x5c{1}[^\x5c]") {
            # COMPLEX FIND - "\@@@" -> ".\@@@"
            $Path = "." + $Path
            $IsFound = $(Test-Path -LiteralPath $Path)
        }
    }              

    if (!$IsFound) {
        if ($Path -match "^\x3a\x5c") {
            # COMPLEX FIND - ":\@@@" -> ".\@@@"
            # $Path = $Path -replace "^\x3a\x5c", ".\"

            # COMPLEX FIND - ":\@@@" -> "\\host\@@@"
            # $Path = $Path -replace "^\x3a\x5c", ""
            # $Path = "\\" + $env:COMPUTERNAME + "\" + $Path
                
            # COMPLEX FIND - ":\@@@" -> "\\host\@@@"
            $q = $(Split-Path -Path $(Get-Location) -Qualifier) + "\"
            $Path = $Path -replace "^\x3a\x5c", $q

            $q = Split-Path -Path $(Get-Location) -Qualifier
            $IsFound = $(Test-Path -LiteralPath $Path)
        }
    }

    if ($IsFound) {
        # Write-Host "LiteralPath " -NoNewline
        # log IsFound, ("{0}" -f $IsFound) -f $(if ($IsFound) {$Green} else {$Red})  
        return (Get-Item -LiteralPath $Path).FullName
    }
        
    $IsFound = $(Test-Path -Path $Path)
    if ($IsFound) {
        # Write-Host "Path " -NoNewline
        # log IsFound, ("{0}" -f $IsFound) -f $(if ($IsFound) {$Green} else {$Red})  
        return (Get-Item -Path $Path).FullName
    }

    # # $ResolvedPaths = $(Resolve-Path -Path $Path -ErrorAction SilentlyContinue)
    # # $ResolvedPaths | % { log ResolvedPaths, ("Empty:{0}" -f $_) -f Cyan }

    if (!$IsFound) { 
        # log NotFound, ("{0}" -f $false) -f $(if ($false) {$Green} else {$Red})  

        $IsValidPath = $((Test-Path -LiteralPath $Path -IsValid) -or (Test-Path -Path $Path -IsValid))
        # log IsValidPath, ("{0}" -f $IsValidPath) -f $(if ($IsValidPath) {$Green} else {$Red})        

        if ((!$IsValidPath) -or ($IsAbsolute -and !$IsRooted)) {
            # log CriticalErr, ("Should not get here!:{0}" -f $Path) -f Red
            return $null
        }
            
        if ($IsAbsolute -and $IsRooted) {
            # log Err, ("Past Literal Path Test:{0}" -f $Path) -f Red
            return $null
        }
                        
        if ($IsValidPath) {
            $trg = ("{0}\{1}" -f $(get-location), $Path)
            # $trg = ("{0}\{1}" -f "$Scripts\UtilTest\UtilTestPaths", $Path)

            $IsFound = $(Test-Path -LiteralPath $trg)
            if ($IsFound) {
                return (Get-Item -Path $trg).FullName
            }

            if (!([string]::IsNullOrEmpty($MyInvocation.ScriptName))) {
                $trg = ("{0}\{1}" -f $(get-item $MyInvocation.ScriptName).DirectoryName, $Path)
                $IsFound = $(Test-Path -LiteralPath $trg)
                if ($IsFound) {
                    return (Get-Item -Path $trg).FullName
                }
            }

            $scriptRoots = [string[]]$(Get-CallStackRoots)
            # $scriptRoots | % { write-host $_ -f Cyan  }
            for ($i = 0; $i -lt $scriptRoots.Length; $i++) {
                $trg = ("{0}\{1}" -f $($scriptRoots[$i]), $Path)
                $IsFound = $(Test-Path -LiteralPath $trg)
                if ($IsFound) {
                    return (Get-Item -Path $trg).FullName
                    # Write-Host $IsFound, $i, $trg -f Cyan 
                }
            }

            return $null              
        } 
    }
}

function script:Find-FolderPath { 
    Param(
        [Parameter(Mandatory=$true, Position=0, ValueFromPipeline)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path,
        [Alias("IsVirtual")]
        [switch]$virtual
    )
    begin {
        $all = [System.Collections.Generic.List[Object]]::new()
    }
    process {    
        $foundPath = $null
        $virtualPath = $null
        $target = $Path
        if (Split-Path -Path $Path -IsAbsolute) {
            # A:\....
            if ((Test-Path -LiteralPath $Path) -or (Test-Path -Path $Path)) {
                # $all.Add($(get-item $Path).FullName)
                $foundPath = $(get-item $Path).FullName
            }
            elseif (Test-Path -Path (Split-Path -Path $Path -Qualifier)) {
                $target = $Path
                $virtualPath = $Path
                Do {
                    $target = (Split-Path -Parent $target)
                } 
                While (!(Test-Path -Path $target))
                # $all.Add($target)
                $foundPath = $target
            }
            else {
                write-host $(Split-Path -Path $Path -Qualifier) -f Red
            }
        }
        elseif ($Path -match "^\x5c{2}[^\x5c]") {
            # \\UNC\
            write-host "Not supported", $Path -f DarkRed
        }
        else {
            if ((Test-Path -LiteralPath $Path) -or (Test-Path -Path $Path)) {
                # $all.Add($(get-item $Path).FullName)
                $foundPath = $(get-item $Path).FullName
            }
            else {
                $target = $(Get-Location).Path
                if ($Path -match "^\x2e{2}\x5c") {
                    $target = (Split-Path -Parent $(Get-Location).Path)
                    $target += ($Path -replace "^\x2e{2}", "")
                }
                elseif ($Path -match "^[\x2e\x3a]{1}\x5c") {
                    $target += ($Path -replace "^[\x2e\x3a]{1}", "")
                }
                elseif ($Path -match "^[^\x5c]{1}") {
                    $target += "\" + $Path
                }
                else {
                    $target += $Path
                }
                if ((Test-Path -LiteralPath $target) -or (Test-Path -Path $target)) {
                    # $all.Add($(get-item $target).FullName)
                    $foundPath = $(get-item $target).FullName
                }
                else {
                    $virtualPath = $target
                    Do {
                        $target = (Split-Path -Parent $target)
                    } 
                    While (!(Test-Path -Path $target))
                    # $all.Add($target)
                    $foundPath = $(get-item $target).FullName
                }
            }
        } 
        if ($foundPath) {
            if ($virtual -and $virtualPath) {
                $all.Add($virtualPath)
                # $all.Add($foundPath)
            }
            else {
                $all.Add($foundPath)
            }
        }
    }
    end {
        return $all
    }
}

function script:Get-CopyToJobStack { 
<#
    .SYNOPSIS
        Copy From Directory Job
    .DESCRIPTION
        Follows typical pattern of copy <from-src-directory> to <to-target-directory>
    .EXAMPLE
        Copy <jobfile1>.RCJ
        Copy <jobfile1>.RCJ <jobfile2>.RCJ ~ @(<jobfile1>.RCJ,<jobfile2>.RCJ)
    .EXAMPLE
        Copy -Path <from-src-directory> <to-target-directory>
    .LINK
        Set-Variable
        About_Functions_Advanced_Parameters
#>
[CmdletBinding()]

[OutputType([string[]])]
Param(
    [Parameter(Mandatory=$true, Position=0)]
    [ValidateNotNullOrEmpty()]
    [string]$DDPath,
    [Parameter(Mandatory=$true, Position=1)]
    [ValidateNotNullOrEmpty()]
    [string]$SDPath
)

}

function script:Get-CopyToJobTemplate { 
    [OutputType([string[]])]
    Param(
        [switch]$mov,
        [switch]$mir #DEFAULT IS COPY
    )
    $syncOption = &{
        if ($mov) {
            $flagOption = "MOV"
        }
        elseif ($mir) {
            $flagOption = "MIR"
        }
        else {
            $flagOption = "COP"
        }
        return $flagOption
    }
        
    $templateItem = ("{0}\TEMPLATE\{1}-TEMPLATE.RCJ" -f $PSScriptRoot, $syncOption) | Get-Item
    return $templateItem.FullName
}

function script:Get-CopyToJobStack { 
<#
    .SYNOPSIS
        Copy From Directory Job
    .DESCRIPTION
        Follows typical pattern of copy <from-src-directory> to <to-target-directory>
    .EXAMPLE
        Copy <jobfile1>.RCJ
        Copy <jobfile1>.RCJ <jobfile2>.RCJ ~ @(<jobfile1>.RCJ,<jobfile2>.RCJ)
    .EXAMPLE
        Copy -Path <from-src-directory> <to-target-directory>
    .LINK
        Set-Variable
        About_Functions_Advanced_Parameters
#>
[CmdletBinding()]
[Alias("CopyToJob")]

[OutputType([string[]])]
Param(
    [Parameter(Mandatory=$true, Position=0)]
    [ValidateNotNullOrEmpty()]
    [string]$DDPath,
    [Parameter(Mandatory=$true, Position=1)]
    [ValidateNotNullOrEmpty()]
    [string]$SDPath
)
    write-host DDPath, $DDPath
    write-host SDPath, $SDPath
    $SDPathItem = $(Get-Item $SDPath)
    $DDPathItem = $(Find-FolderPath $DDPath -virtual)
    write-host $SDPathItem -f Cyan
    write-host $SDPathItem.BaseName -f Cyan
    write-host $DDPathItem -f Cyan
    write-host (split-path -path $DDPathItem -Leaf) -f Cyan
    # $template = ("{0}\{1}" -f $PSScriptRoot, "TEMPLATE.RCJ") | Get-Item
    # write-host $template
    $template = Get-CopyToJobTemplate -mir
    # write-host $template

    $stack = @(
        $SDPathItem.FullName
        $DDPathItem
        ("/JOB:{0}" -f $template)
        ("/SAVE:MIR-{0}" -f $SDPathItem.BaseName)
        "/QUIT"
    )
    # write-host ($stack | format-list | Out-String) -f Yellow
    # Start-Process -FilePath "robocopy" -ArgumentList $stack -NoNewWindow -Wait
    return $stack
}

# Set-Alias -Name Get -Value Get-CopyToJobStack -Scope script

Set-Location $PSScriptRoot
New-Item -ItemType Directory "Test" -ErrorAction SilentlyContinue
Set-Location "Test"

# A positional parameter cannot be found that accepts argument 
# CopyToJobStack $PSScriptRoot "$Scripts\CopyJob\0"

$result = Get-CopyToJobStack "$Scripts\CopyJob\0" $PSScriptRoot
write-host ($result | format-list | Out-String) -f Yellow

$result = Get-CopyToJobStack ".\0\1\2\3\4\5" $PSScriptRoot
write-host ($result | format-list | Out-String) -f Yellow

$result = Get-CopyToJobStack "..\0\1\2\3\4\5" $PSScriptRoot
write-host ($result | format-list | Out-String) -f Yellow
