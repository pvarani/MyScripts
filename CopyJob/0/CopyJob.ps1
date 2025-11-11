
function Convert-GitIgnoreToRobocopy {
    [OutputType([string[]])]
    param (
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )
    # write-host $Path -f Yellow
    # Read the gitignore file content, filter out comments and empty lines
    $ignorePatterns = Get-Content -Path $Path |
                      Where-Object { -not $_.StartsWith('#') -and -not [string]::IsNullOrWhiteSpace($_) }

    $excludeFiles = @()
    $excludeDirs = @()

    foreach ($pattern in $ignorePatterns) {
        # Normalize patterns: trim whitespace and remove leading/trailing slashes for robocopy compatibility
        $normalizedPattern = $pattern.TrimEnd('/') 
        $normalizedPattern = $normalizedPattern.TrimStart('/')

        # Check if the pattern is likely a directory exclusion (ends in / or has no extension)
        if ($pattern.EndsWith('/') -or ($normalizedPattern -notmatch '\.' -and -not $normalizedPattern.Contains('*'))) {
            # Use /XD for directory exclusion
            if (!($excludeDirs)) {
                $excludeDirs += "/XD"
            }
            if ($normalizedPattern -match "[^\w\x5c\x2e\x2a]") {
                $excludeDirs += "`"$normalizedPattern`""
            }
            else {
                $excludeDirs += $normalizedPattern
            }
        } else {
            # Use /XF for file exclusion
            if (!($excludeFiles)) {
                $excludeFiles += "/XF"
            }
            if ($normalizedPattern -match "[^\w.\*]") {
                $excludeFiles += "`"$normalizedPattern`""
            }
            else {
                $excludeFiles += $normalizedPattern
            }
        }
    }
    # $excludeDirs | ft
    # $excludeFiles | ft
    # Combine all exclusion arguments into a single string
    $robocopyOptions = "/E /MIR /ZB /R:5 /W:10 /COPYALL" # Example standard robocopy options
    $excludeArgs = "$($excludeFiles -join ' ') $($excludeDirs -join ' ')"
    # $command = "robocopy `"$Source`" `"$Destination`" *.* $robocopyOptions $excludeArgs"

    # Write-Host "Generated Robocopy Command :"
    # Write-Host $command
    # Write-Host "`nRunning Robocopy (use /L option for a dry run)..."

    # Execute the command
    # Invoke-Expression $command
    # Alternatively, use /L switch to test the command without actually copying files
    # Invoke-Expression "$command /L"

    $result = $excludeDirs + $excludeFiles
    return $result
}

function Get-Ignores {
    [OutputType([string[]])]
    param (
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )
    # because of CreateRobocopyJob attributehMap quptes
    $ignores = $Path -replace '"', ""
    $ignores = (Get-Item $ignores).FullName
    $ignores = ($ignores + "\*.*ignore")
    if ($ignores) {
        $ignores = Get-Item $ignores -ErrorAction 0
    }
    # write-host $ignores -f Yellow
    if ($ignores) {
        $ignores = $ignores[0].FullName
    }
    if ($ignores) {
        $ignores = Convert-GitIgnoreToRobocopy $ignores
    }
    return $ignores
}

$script:RobocopyNoPathArray = @(
    "/NOSD"
    "/NODD"
)

function script:DefineRCJParams { 
    [OutputType([string[]])]
    Param(
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$SyncOption,
        [string]$FromPath = "/NOSD",
        [Alias("ToPath")]
        [string]$Path = "/NODD",
        [switch]$Excludes
    ) 
    
    $RobocopyCopy = @(
        "/E"                # Copy all subdirectories, including empty ones
    )
    $RobocopyMove = @(
        "/E"                # Copy all subdirectories, including empty ones
        "/MOVE"             # MOVE files AND dirs (delete from source after copying).
    )
    $RobocopyMirror = @(
        "/S"                # Copies subdirectories. This option automatically excludes empty directories.
        "/PURGE"            # Deletes destination files and directories that no longer exist in the source. Using this option with the /e option and a destination directory, allows the destination directory security settings to not be overwritten.
    )
    
    $RobocopySyncArgs = $null
    $RobocopySyncArgs = switch ($syncOption) {
        "COP" { $RobocopyCopy }
        "MIR" { $RobocopyMirror }
        "MOV" { $RobocopyMove }
    }
    
    $RobocopyExcludesList = &{    
        $ignores = Get-Ignores $FromPath
        # write-host $ignores -f Magenta
        if ($Excludes -and $ignores) {
            return $ignores
        }
        else {
            $excludeArray = GetExcludes # LOCAL OR DEFAULT
            if ($Excludes -and $excludeArray) {
                return $excludeArray
            }
            else {
                return $null
            }
        }
    }

    $RobocopyPaths = @(
        $FromPath
        $Path
    )
    $RobocopyIncludeFiles = @(
        "*.*"
    )
    $RobocopyCopyFlags = @(
        "/COPY:DAT"
        "/DCOPY:DA"
    )
    $RobocopySelectFlags = @(
        "/XJ"
        "/XJD"
        "/XJF"
        "/FFT"
    )
    $RobocopyRetry = @(
        "/R:2"              # Retry 2 times on failure
        "/W:5"              # Wait 5 seconds between retries
    ) 
    $RobocopyLog = @(
        "/NP"              # No Progress - don't display percentage copied.
        "/V"               # produce Verbose output, showing skipped files.
        "/X"               # report all eXtra files, not just those selected.
        "/TEE"             # output to console window, as well as the log file.
    )

    $RobocopyArray = @()
    $RobocopyArray += $RobocopyPaths
    $RobocopyArray += $RobocopyIncludeFiles
    $RobocopyArray += $RobocopyCopyFlags
    $RobocopyArray += $RobocopySelectFlags
    $RobocopyArray += $RobocopySyncArgs
    $RobocopyArray += $RobocopyRetry
    $RobocopyArray += $RobocopyExcludesList
    $RobocopyArray += $RobocopyLog

    return $RobocopyArray
}

if (0) {
    $ToPath = get-item ($Scripts + "\..\STAGE")
    Set-Location $ToPath
    $FromPath = $Scripts
    $h = @{
        SyncOption = "MIR"
        FromPath = $FromPath
        Path = $ToPath
        Excludes = $true
    }
    $r = DefineRCJParams @h
    $r | ft
    exit
}

function script:Get-Excludes { 
    [Alias("GetExcludes")]

    [OutputType([string[]])]
    Param(
        [switch]$Init
    )
    
    $localExcludeFile = &{
        $excludeFile = "exclude.txt" | Get-Item -ErrorAction 0
        if ($excludeFile) {
            $excludeFile = Get-Content $excludeFile
        }
        else {
            $excludeFile = $null
        }
        return $excludeFile
    }
    if ($localExcludeFile) {
        return $localExcludeFile
    }  
    $defaulExcludesFile = &{
        $excludesFile = ("{0}\excludes.txt" -f $PSScriptRoot)
        $excludesFile = $excludesFile | Get-Item -ErrorAction 0
        if ($excludesFile) {
            $excludesFile = Get-Content $excludesFile
        }
        else {
            $excludesFile = $null
        }
        return $excludesFile
    }
    if ($defaulExcludesFile) {
        if ($Init) {
            $defaulExcludesFile | Set-Content "exclude.txt"
        }
        return $defaulExcludesFile
    } 
       
}

$CreateJobTemplates = {
    $syncOptions = @("MIR", "MOV", "COP")
    $syncOptions | % {
        log Option, $_
        $argumentStack = (DefineRCJParams -SyncOption $_ -Excludes) + @("/SAVE:$_","/QUIT")
        if ($true) {
            # PUBLISH & MANUALLY COPY/MOVE TO TEMPLATE FOLDER
            cmd.exe /c "robocopy $argumentStack"
        }
        # $argumentStack[-16..-2] | Format-Table
        # $argumentStack[-2] | Format-Table
        # $argumentStack[0..12] | Format-Table
    }
    exit
}
# & $CreateJobTemplates 

function script:RunRobocopyJob {
    [CmdletBinding()]
    [Alias("RCJ", "RunRCJ")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0, ValueFromPipeline)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path,
        [Alias("IsCatalogOnly")]
        [switch]$cat,
        [Alias("IsDisplay")]
        [switch]$Display
    )  
    begin {
        $all = [System.Collections.Generic.List[Object]]::new()

        # log PSBoundParameters, $PSBoundParameters.Keys -f Cyan
        # log PSBoundParameters, ($PSBoundParameters | Format-Table | out-string) -f Cyan
        
        $jobType = "RUN"
        $isListOnly = $cat
        if ($isListOnly) {
            $jobType = "CAT"
        }
        $IsDisplayOnly = $show
        if ($IsDisplayOnly) {
            $jobType = "DSP"
        }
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
        $argumentStack += $RobocopyNoPathArray
        if ($isListOnly) {
            $argumentStack += "/L"
        }
        $argumentStack += "/JOB:$jobPath"
        
        if (!$IsDisplayOnly) {
            $cmdInfo = cmd.exe /c "robocopy $($argumentStack + '/QUIT')" | Out-String
            log "cmdInfo", $cmdInfo
        }

        if ($IsDisplayOnly) {
            $argumentStack += "/QUIT"
        }
        $TimeStamp = (Get-Date -Format "yyyyMMddHHmm" | Out-String).Trim()
        $argumentStack +=  ("/LOG:{0}-{1}-{2}.log" -f $jobLogPath, $TimeStamp, $jobType)
        
        log $jobPath, ($argumentStack | Format-Table | Out-String) -f Yellow

        $startParams = @{
            FilePath = "robocopy"
            ArgumentList = $argumentStack
        }

        if ($true) {
            # # Start-Process -FilePath "robocopy" -ArgumentList $argumentStack -NoNewWindow -Wait
            # Start-Process -FilePath "robocopy" -ArgumentList $argumentStack -Wait
            # Start-Process -FilePath "robocopy" -ArgumentList ([string[]] $argumentStack) -Wait
            Start-Process @startParams -Wait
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

function script:CreateRobocopyJob { 
    [Alias("CreateRCJ")]

    [OutputType([string[]])]
    Param(
        [Alias("ToPath")]
        [ValidateNotNullOrEmpty()]
        [string]$Path = "/NODD",
        [ValidateNotNullOrEmpty()]
        [string]$FromPath = "/NOSD",
        [Alias("IsExclude")]
        [switch]$Exclude,
        [switch]$mov,
        [Alias("Mirror", "IsMirror")]
        [switch]$mir #DEFAULT IS COPY
    )

    begin {
        write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen

        # log PSBoundParameters, $PSBoundParameters.Keys -f Cyan
        # log PSBoundParameters, ($PSBoundParameters | Format-Table | out-string) -f Cyan
        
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

        $syncJob = &{
            $syncJob = (Get-Item -Path $Path).BaseName -replace "\W", "-"
            $syncJob = $syncJob.ToLower()
            $syncJob = $syncJob -replace "-+", "-"
            $syncJob = $syncJob -replace "-+$", ""
            $syncJob = ("{0}.{1}" -f $syncOption, $syncJob)
            return $syncJob
        }
        
        
    }
    process {
        log syncOption, $syncOption -f cyan
        log syncJob, $syncJob -f cyan
        log rcj, ("{0}.RCJ" -f $syncJob) -f cyan
        log templateItem, $templateItem -f cyan
        
        if (Get-ThePath -Path ("{0}.RCJ" -f $syncJob)) {
            write-host ("ISSUE!File Exists-{0}" -f $syncJob) -ForegroundColor Yellow
            write-host ("ISSUE!Rename, remove or reuse existing file!") -ForegroundColor Yellow
            # return $null
        }
        
        $attributehMap = @{
            SyncOption = $syncOption
            FromPath = ('"{0}"' -f $FromPath)
            ToPath = ('"{0}"' -f $Path)
        }

        # $a = DefineRCJParams -SyncOption $syncOption -SourcePath $FromPath -TargetPath $Path
        
        $flags = @{ }
        if ($Exclude) {
            $flags = @{ Excludes = $true }
        }
        
        $rcjParams = DefineRCJParams @attributehMap @flags
        # $syncOption | Format-Table
        
        $RobocopyJob = @(
            "/SAVE:$syncJob"
            "/QUIT"
        )
        $argumentStack = $rcjParams + $RobocopyJob
        # write-host ($argumentStack | Format-Table | out-string)
        $tmp = cmd.exe /c "robocopy $argumentStack"
        
        $tmp[6..9] | % {
            Write-Host $_ 
        }
        $tmp[-5..-4] | % {
            Write-Host $_ 
        }

    }
    end {
        return $syncJob
    } 
}

function script:Invoke-CopyFromJob { 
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
    [Alias("CopyFromJob")]

    [OutputType([string[]])]
    Param(
        [Parameter(Mandatory=$true, Position=0, ValueFromRemainingArguments=$false)]
        [ValidateNotNullOrEmpty()]
        [Alias("Resources")]
        [string[]]$Path,
        [Alias("IsCatalogOnly")]
        [switch]$cat,
        [Alias("IsDisplay")]
        [switch]$Display,
        [Alias("IsExclude")]
        [switch]$Exclude,
        [Alias("Move", "IsMove")]
        [switch]$mov, #DEFAULT IS COPY
        [Alias("Mirror", "IsMirror")]
        [switch]$mir #DEFAULT IS COPY
    ) 
    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen
    
    # log PSBoundParameters, $PSBoundParameters.Keys -f Cyan
    # log PSBoundParameters, ($PSBoundParameters | Format-Table | out-string) -f Cyan

    $TimeStamp = (Get-Date -Format "yyyyMMddHHmm"| Out-String).Trim()

    # write-host $Path, $cat, $TimeStamp
    [string[]]$Path | ft
    $PathItems = ([string[]]$Path | get-item)
    $realizedPaths = $($PathItems | Get-Resources)   
    $realizedPaths = $($realizedPaths | Get-Item)  
    if (!$realizedPaths) {
        log "ERR!EMPTY-Resource-List!", ("{0}" -f $Path.Length) -f Red
        return $null
    }

    $folders = [object[]]$($realizedPaths | Where-Object { $_.PSIsContainer } )
    $files = [object[]]$($realizedPaths | Where-Object { !($_.PSIsContainer) } )
    
    $flags = ([hashtable]$PSBoundParameters).Clone()
    $flags.remove("Path")

    $jobs = [object[]]($realizedPaths | Where-Object { $_.Extension -match ".RCJ" })
    if ($jobs -and $jobs.Length -eq 1) {
        # $tmp = $jobs | get-content
        # write-host ($tmp | Format-Table | Out-String)

        $result = $jobs | RunRobocopyJob @flags
        return $result
    }
    if ($jobs -and $jobs.Length -gt 1) {
        # $tmp = $jobs | get-content
        # write-host ($tmp | Format-Table | Out-String)

        $result = $jobs | RunRobocopyJob @flags
        return $result
    }

    if ($folders -and $folders.Length -eq 2) {
        $FromPath = $folders[0]
        $ToPath = $folders[1]
        $pathMap = @{
            FromPath = $FromPath
            ToPath = $ToPath
        }
        $result = $(CreateRobocopyJob @pathMap @flags) | Out-String
        $result = $result.Trim()
        log result, $result.trim()
    }        

    return $result
}

function script:Invoke-CopyJob {
Param(
    [Parameter(Mandatory=$true, Position=0, ValueFromRemainingArguments=$true)]
    [Alias("Resources")]
    [string[]]$Path,
    [Alias("IsCatalogOnly")]
    [switch]$cat,
    [Alias("IsDisplay")]
    [switch]$Display,
    [Alias("IsExclude")]
    [switch]$Exclude,
    [Alias("Move", "IsMove")]
    [switch]$mov, #DEFAULT IS COPY
    [Alias("Mirror", "IsMirror")]
    [switch]$mir #DEFAULT IS COPY
) 
    # write-host ($Path | ft | Out-String) -f Cyan
    # write-host $Path.Length
    $result = Invoke-CopyFromJob @PSBoundParameters
    log result, $result -f Cyan
}

Set-Alias -Name CopyJob -Value Invoke-CopyJob -Scope script
