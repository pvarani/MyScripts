Param(
    [Parameter(Position=0, ValueFromRemainingArguments=$true)]
    [string[]]$Path
)

function Invoke-IseWorkspace {
    [CmdletBinding()]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]#, ValueFromRemainingArguments=$true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path
    )  
    
    # write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen
    
    $iseProcess = Get-Process "powershell_ise" -ErrorAction SilentlyContinue
    if ($iseProcess) {
        $s = $($iseProcess | Format-Table) | Out-String
        write-host $s 
    }
    $jobs = $Path | Get-Item
    $jobs = $jobs | Where-Object { $_.Extension -match ".ISE" }
    if ($jobs -and $jobs.Length) {
        foreach ($job in $jobs) {
            Write-Host ("*** {0} {1}" -f "Workspace", $job.BaseName) -ForegroundColor Yellow  

            $p = @{
                Path = $job
            }
            $jobStack = Get-Content $job
            $jobStack | % { 
                if ($_) {
                    # write-host $_ -ForegroundColor Yellow 
                }
            }
        }
    }
    
    if ($Path) {
        $scriptitems = ($Path | get-item -ErrorAction 0)
        $scriptitems = $scriptitems | Where-Object { $_.Extension -match "ps1" }
        $scriptitems = $scriptitems.FullName 
    }
    [string[]]$stack = $jobStack + $scriptitems
    $stack = [System.Collections.Generic.HashSet[string]]::new($stack)
    $stack | ft
    # $outfile = "--output=`"$($fileBaseName).$($outExt)`" "
    # $tmp = "Pandoc.exe " + $optsresStr + $outfile + """$src"""

    if ($iseProcess) {
        $argsstr = "-help"
        $tmp = "PowerShell_ISE.exe " + $argsstr
        write-Host $tmp -ForegroundColor Red
        # cmd.exe /c $tmp
    }
    else {
        $argsstr = ('"{0}"' -f $(($stack) -join ","))  
        $tmp = "PowerShell_ISE.exe " + $argsstr
        # write-Host $tmp -ForegroundColor Cyan
        cmd.exe /c $tmp
    }

    return $null
}

## ONLY FOR PWSH 7
Set-Alias -Name IseWorkspace -Value Invoke-IseWorkspace

if ($Path) {
    IseWorkspace $Path
}

if ($psISE) {
    $a = @(($PSScriptRoot + "\workspace.ise"), ($PSScriptRoot + "\UtilsTest.ps1"))
    IseWorkspace ($PSScriptRoot + "\workspace.ise") ($PSScriptRoot + "\UtilsTest.ps1")
}