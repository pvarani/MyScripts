if (!($env:Path.contains("D2"))) {
    $env:Path += ";C:\Program Files\D2"
   
}
Set-Alias DesignTool "C:\Program Files\D2\d2.exe" -Scope script

# DesignTool --help
# DesignTool layout
# DesignTool themes

$designtarget = "box-in-box" # ONLY WORKS IN ELK
$designfile = "$designtarget.d2" # ONLY WORKS IN ELK
# DesignJob validate $designfile
# DesignJob -l elk $designfile # DEFAULTS SVG

$script:DesignOptions = @(
    "--theme=300"
    # "--dark-theme=200"     # only for svg
    "--layout=elk"         #"-l elk" 
    "--sketch"             # "-s=true"
    "-pad=0"
)

# DesignTool $DesignOptions $designfile 2>$null
# DesignTool $DesignOptions $designfile "$designtarget.png"  2>$null
# # DesignTool $DesignOptions $designfile "$designtarget.pptx"  2>$null

function script:RunDesignJob {
    [CmdletBinding()]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0, ValueFromPipeline)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path
    )  
    begin {
        $all = [System.Collections.Generic.List[Object]]::new()

        # log PSBoundParameters, $PSBoundParameters.Keys -f Cyan
        # log PSBoundParameters, ($PSBoundParameters | Format-Table | out-string) -f Cyan
    }
    process {
        $job = Get-Item $Path
        $jobDirectory = $job.DirectoryName
        $jobName = $job.BaseName

        $jobPath = $job.FullName
        $jobLogPath = ("{0}\{1}" -f $job.DirectoryName, $job.BaseName)
        if ($jobDirectory -eq (Get-Location)) {
            $jobPath = $job.Name
            $jobLogPath = $job.BaseName
        }

        $argumentStack = @()
        $argumentStack += $DesignOptions
        
        if (!$IsDisplayOnly) {
            # $cmdInfo = cmd.exe /c "x $($argumentStack + '/QUIT')" | Out-String
            # log "cmdInfo", $cmdInfo
        }
        $argumentStack += $jobPath
        $argumentStack += $job.BaseName + ".svg"

        # $TimeStamp = (Get-Date -Format "yyyyMMddHHmm" | Out-String).Trim()
        # $argumentStack +=  ("/LOG:{0}-{1}-{2}.log" -f $jobLogPath, $TimeStamp, $jobType)
        
        log $job.BaseName, ($argumentStack | Format-Table | Out-String) -f Yellow
        if ($true) {
            # # Start-Process -FilePath "robocopy" -ArgumentList $argumentStack -NoNewWindow -Wait
            # Start-Process -FilePath "robocopy" -ArgumentList $argumentStack -Wait
            # DesignTool $argumentStack 2>$null
            $result = DesignTool $argumentStack 2>&1
            log $result.length, $result
        }
        else {
            cmd.exe /c "robocopy $argumentStack"
        }
        $all.Add($jobPath)
    }
    end {
        $all
    }
}

function script:Invoke-DesignJob { 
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
    [Alias("DesignTk","DesignJobTk")]

    [OutputType([string[]])]
    Param(
        [Parameter(Mandatory=$true, Position=0, ValueFromRemainingArguments=$true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path
    ) 
    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen
    
    # log PSBoundParameters, $PSBoundParameters.Keys -f Cyan
    # log PSBoundParameters, ($PSBoundParameters | Format-Table | out-string) -f Cyan

    $TimeStamp = (Get-Date -Format "yyyyMMddHHmm"| Out-String).Trim()

    # write-host $Path, $cat, $TimeStamp
    
    $realizedPaths = $($Path | Get-Resources)   
    $realizedPaths = $($realizedPaths | Get-Item)  
    if (!$realizedPaths) {
        log "ERR!EMPTY-Resource-List!", ("{0}" -f $Path.Length) -f Red
        return $null
    }

    $folders = [object[]]$($realizedPaths | Where-Object { $_.PSIsContainer } )
    $files = [object[]]$($realizedPaths | Where-Object { !($_.PSIsContainer) } )
    
    $flags = ([hashtable]$PSBoundParameters).Clone()
    $flags.remove("Path")

    $jobs = [object[]]($realizedPaths | Where-Object { $_.Extension -match ".d2" })
    $result = $jobs 
    if ($jobs -and $jobs.Length -gt 0) {
        # $tmp = $jobs | get-content
        # write-host ($tmp | Format-Table | Out-String)

        $result = $jobs | RunDesignJob @flags
        return $result
    }
    <#
    if ($folders -and $folders.Length -eq 2) {
        $FromPath = $folders[0]
        $ToPath = $folders[1]
        $pathMap = @{
            FromPath = $FromPath
            ToPath = $ToPath
        }
        # $result = $(CreateRobocopyJob @pathMap @flags) | Out-String
        $result = $result.Trim()
        log result, $result.trim()
    }        
    #>
    return $result
}
Set-Alias -Name DesignJob -Value Invoke-DesignJob -Scope script
