
function Get-Shortcut { 
    [CmdletBinding()]

    [OutputType([object])]
    Param(
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )
    $shortcut = $null
    $p = $(Get-ThePath -Path $Path)
    if ($p) {
        # write-host $this.srcPath -ForegroundColor Green
        $sh = New-Object -ComObject WScript.Shell
        $shortcut = $sh.CreateShortcut($p)
    }
    return $shortcut
}
Set-Alias -Name GetShortcut -Value Get-Shortcut

function New-Shortcut { 
    [CmdletBinding()]

    [OutputType([object])]
    Param(
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$Path,
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$TargetPath,
        [string]$WorkingDirectory,
        [string]$Arguments,
        [string]$Description
    )
    $shortcut = $null
    # write-host $PSBoundParameters
    $PSBoundParameters | % { $_ }

    if ($true) {
        $shell = New-Object -comObject WScript.Shell
        $shortcut = $shell.CreateShortcut($Path)
        $shortcut.TargetPath = $TargetPath
        if ($Arguments) {
            $shortcut.Arguments = $Arguments
        }
        if ($WorkingDirectory) {
            $shortcut.WorkingDirectory = $WorkingDirectory
        }
        if ($Description) {
            $shortcut.Description = $Description
        }
        $shortcut.Save()
    }
    return $shortcut
}
Set-Alias -Name NewShortcut -Value New-Shortcut

function Invoke-Shortcut { 
    [CmdletBinding()]
    [OutputType([object])]
    Param(
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$Path,
        [Parameter(Mandatory=$false)]
        [string]$TargetPath,
        [string]$WorkingDirectory,
        [string]$Arguments,
        [string]$Description
    )
    $shortcut = $null
    # write-host $PSBoundParameters
    # $PSBoundParameters | % { $_ }

    if (-not $TargetPath) {
        $shortcut = Get-Shortcut $Path
    }
    else {
        $shortcut = New-Shortcut @PSBoundParameters
    }
    return $shortcut
}
Set-Alias -Name Shortcut -Value Invoke-Shortcut

$testShortcut = {
    $testpath = "$PSScriptRoot\Tests"
    $testpath = "$Script\..\Tools\Work\UtilTestPaths"
    Set-Location -Path $testpath
    # # $o = Get-Shortcut -Path "TestsShortcut.lnk"
    # $o = Get-Shortcut -Path "TestsShortcut.lnk"
    $o = Shortcut -Path "TestsShortcut.lnk"
    Write-Host $o.TargetPath -f Yellow
    $o | ft

    $Path2 = $o.FullName.Substring(0, ($o.FullName.Length -4)) + "_2.lnk"
    Write-Host $Path2

    $h = @{
        Path = $Path2
        TargetPath = $o.TargetPath
        WorkingDirectory = $null
        Arguments = $o.Arguments
    }
    # New-Shortcut @h
    $o = Shortcut @h
    Write-Host $o.TargetPath -f Green
    $o | fl
}
# &$testShortcut

<#
WshShell = CreateObject("WScript.Shell")
strDesktop = WshShell.SpecialFolders("Desktop")
oMyShortCut= WshShell.CreateShortcut(strDesktop+"\Foxtest.lnk")
oMyShortCut.WindowStyle = 7 &&Minimized 0=Maximized 4=Normal
oMyShortcut.IconLocation = home()+"wizards\graphics\builder.ico"
oMyShortCut.TargetPath = "c:\Program Files\Microsoft Visual Studio\VFP98\vfp6.exe"
oMyShortCut.Arguments = '-c'+'"'+Home()+'config.fpw'+'"'
oMyShortCut.WorkingDirectory = "c:\"
oMyShortCut.Save

#>


###########################
## LocalShortcut - Simple
###########################

function script:CreateLocalShortcut {
    [CmdletBinding()]

    [OutputType([string])]
    Param(
        [ValidateNotNullOrEmpty()]
        [Parameter(Mandatory=$true, Position=0)]
        [string]$Path
    )
    $rspth = $Path
    $rspth = Get-Item -Path $rspth
    
    ## \\COMPUTERNAM IS NOT VALID PATH, CHECK NOT NEEDED
    ## if ($rspth.FullName -match "^\\\\(\w+)\\?$") { return $null }

    $computerName = $env:COMPUTERNAME
    if ($rspth.FullName -match "^\\\\(\w+)") {
        # foreach ($match in $Matches) {
        $match = ([string]$Matches[1]).ToUpper()
        $computerName = ([string]$match).ToUpper()
        # }
    }

    if ($false) {
        Write-Host "Computer Name: $computerName"

        write-host RootName, $rspth.Root.Name
        write-host RootBaseName, $rspth.Root.BaseName
        write-host BaseName, $rspth.BaseName
        write-host FullName, $rspth.FullName
        write-host Name, $rspth.Name
        write-host Parent, $rspth.Parent
        write-host PSProviderName, $rspth.PSProvider.Name
        write-host PSDriveName, $rspth.PSDrive.Name
        # write-host (split-path $rspth.Name -Qualifier)
        # $rspth | Get-Member
        # $rspth | Format-List
    }
        
    if (Test-Path -Path $rspth -PathType Container) {
        if ($rspth.Parent) {
            $shortcutName = ("{0}-{1}" -f $rspth.Parent.BaseName, $rspth.BaseName)
        }
        else {
            if ($rspth.PSDrive.Name) {
                $shortcutName = ("{0}-{1}" -f $ComputerName, $rspth.PSDrive.Name)   
            }
            else {
                $shortcutName = ("{0}-{1}" -f $ComputerName, $rspth.BaseName)   
            }             
        }
        # write-host "shortcutName", $shortcutName
        $shortcutTarget = ("{0}\{1}.lnk" -f $(Get-Location), $shortcutName)

        if (!(Test-Path -Path $shortcutTarget)) {
            $h = @{
                Path = $shortcutTarget
                TargetPath = $rspth.FullName 
                WorkingDirectory = $null
                Arguments = $null
            }
            $result = New-Shortcut @h

            $opAction = @(
                $((get-date -Format "yyyyMMddHHmm"| Out-String).Trim())
                $MyInvocation.MyCommand
                $shortcutName
            )
            $opAction = $opAction -join " "
            # Add-Content -Path ("{0}\.history" -f $(Get-Location)) -Value $opAction
            # write-host $opAction
            # write-host ($result.Path) -f Yellow
        }
    }
    
    return $shortcutName
}

function New-LocalShortcut {
    [CmdletBinding()]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )  
    
    # CREATE LINK FOR DIRECTORY
    # CreateLocalShortcut $(New-SimpleResource -AttrVal $Path)
    $result = CreateLocalShortcut $Path

    return $result
    # LSC "$Scripts\SimpleCopyTest 1"
}
Set-Alias -Name NewLocalShortcut -Value New-LocalShortcut
Set-Alias -Name LocalShortcut -Value New-LocalShortcut
