
Set-Variable -Name WorkfolderSampleVariable -Value "TestSampleVariable"

###########################
## ScriptRootTest
###########################

function Set-ScriptRootTest { 
	[CmdletBinding()]
	param([switch]$Child)

    $scriptRoots = [string[]]$(Get-CallStackRoots)
	$ScriptPath = $scriptRoots[0]
    if ($Child) {
	    $opTestPath = ("{0}\Test" -f $ScriptPath)
    }
    else {
	    $opTestPath = ("{0}Test" -f $ScriptPath)
    }
	if (!(Test-Path -Path $opTestPath)) {
	    New-Item -Path $opTestPath -ItemType Directory | out-null
	    exit
	}
	else {
	    Set-Location -Path ($opTestPath)
	}
}
Set-Alias -Name SetScriptRootTest -Value Set-ScriptRootTest

###########################
## WorkName
###########################

function Get-WorkName {
    [CmdletBinding()]
    [Alias("GetWorkName")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0, ValueFromPipeline)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path
    )  
    begin {
        $all = [System.Collections.Generic.List[Object]]::new()
    }
    process {
        $workPath = $Path.toLower()
        $workPath = $workPath -replace " ", "-"
        $all.Add($workPath)
    }
    end {
        $all
    }
}

$testWorkname = {
    GetWorkName "test name 1"; GetWorkName "test name 1", "test name 2"; GetWorkName @("test name 1", "test name 2", "test name 3"); @("test name 1", "test name 2", "test name 3", "test name 4") | GetWorkName
    exit
}
# &$testWorkname

###########################
## Workfolder
###########################

function Get-Workfolder {
    [CmdletBinding()]
    [Alias("Create-Workfolder")]
    
    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string]$Path,
        [Alias("Directory")]
        [switch]$IsDirectory
    )  
    if (!(Test-IsValidPathPattern -Path $Path)) {
        write-host ("{0}:Invalid pattern:{1}" -f $MyInvocation.MyCommand, $Path) -ForegroundColor Red
        return $null
    }
    $workPath = GetResourcePath -Path $Path

    if ($workPath) {
        $itm = Get-Item -Path $workPath
        if ($itm.PSIsContainer) {
            return $workPath
        }
        else {
            $workPath = $itm.BaseName
        }
    }
    else {
        $workPath = $Path
    }
    
    if (([System.IO.Path]::IsPathRooted($workPath))) {
        write-host ("{0}:Rooted but not found :{1}" -f $MyInvocation.MyCommand, $Path) -ForegroundColor Red
        return $null
    }
    if ($workPath -match "\.\w+$") {
        # DO NOT REQUEST WORK FOLDER WITH . IN IT, ONLY FILES
        write-host ("{0}:File but not found :{1}" -f $MyInvocation.MyCommand, $Path) -ForegroundColor Red
        return $null
    }
    
    $workPath = GetWorkName($workPath)
    $workPath = ("{0}\{1}" -f $(get-location), $workPath)
                
    if (Test-Path -Path $workPath -PathType Leaf) {
        # DO NOT REQUEST WORK FOLDER WITH . IN IT, ONLY FILES
        write-host ("{0}:Pattern found as file:{1}" -f $MyInvocation.MyCommand, $Path) -ForegroundColor Red
        return $null
    }

    if (Test-Path -Path $workPath -PathType Container) {
        return $workPath
    }
    else {
        $workPath = New-Item -Path $workPath -ItemType Directory
        return $workPath.FullName
    }
}
Set-Alias -Name CreateWorkfolder -Value Get-Workfolder

function Set-Workfolder {
    [CmdletBinding()]
    
    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$false, Position=0)]
        [string]$Path
    )
    
    if (!($Path)) {
        $p = (Get-Item $(Get-Location)).Parent.FullName
        Set-Location $p
        return $p
    }

    $resultPath = GetResourcePath -Path $Path
    if ($resultPath) {
        Set-Location -Path $resultPath
    }
    return $resultPath
}
Set-Alias -Name SetWorkfolder -Value Set-Workfolder

function Test-Workfolder {
    
    [OutputType([string])]
    Param(
        [string]$Path,
        [Alias("Directory")]
        [switch]$IsDirectory
    )
    if (!(Test-IsValidPathPattern -Path $Path)) {
        write-host ("{0}:Invalid pattern:{1}" -f $MyInvocation.MyCommand, $Path) -ForegroundColor Red
        return $null
    }
    $workPath = GetResourcePath -Path $Path
    return $workPath
}
Set-Alias -Name TestWorkfolder -Value Test-Workfolder

###########################
## InitWorkfolder
###########################

function Set-InitWorkfolder {
    [CmdletBinding()]
    [Alias("Initalize-Workfolder", "InitalizeWorkfolder", "Init-Workfolder", "InitWorkfolder")]
    
    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [Alias("Path")]
        [string]$FilePath
    )  

    # write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen
    # write-host $FilePath -ForegroundColor DarkGreen

    $WorkfolderName = FileWorkfolder -Path $FilePath
    # write-host WorkfolderName, $WorkfolderName -ForegroundColor Gray

    $WorkfolderPath = Create-Workfolder -path $WorkfolderName
    # write-host WorkfolderPath, $WorkfolderPath -ForegroundColor Gray

    if (($targetFile = Get-TheTargetPath -Path $FilePath)) {
        $targetFile = Get-Item -Path $targetFile
    }
    # Write-Host targetFile, $targetFile -ForegroundColor Gray

    $targetPath = ("{0}\{1}{2}.lnk" -f $WorkfolderPath, $WorkfolderName, $targetFile.Extension)
    # Write-Host targetPath, $targetPath -ForegroundColor Gray

    $h = @{
        Path = $targetPath 
        TargetPath = $targetFile.FullName
    }
    $sc = New-Shortcut @h
    # Write-Host "Shortcut TargetPath", $sc.TargetPath -ForegroundColor Gray

    $targetPath = ("{0}\{1}.lnk" -f $WorkfolderPath, $WorkfolderName)
    # Write-Host targetPath, $targetPath -ForegroundColor Gray

    $h = @{
        Path = $targetPath 
        TargetPath = $targetFile.FullName
    }
    $sc = New-Shortcut @h
    # Write-Host "Shortcut TargetPath", $sc.TargetPath -ForegroundColor Gray

    return $WorkfolderPath
}

###########################
## FileWorkName
###########################

function Get-FileWorkName {
    [CmdletBinding()]
    [Alias("CreateFileWorkName", "GetFileWorkNameOp")]
    
    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0, ValueFromPipeline)]
        [ValidateNotNullOrEmpty()]
        [Alias("FilePath")]
        [string]$Path
    )  
    begin {
        $all = [System.Collections.Generic.List[Object]]::new()
    }
    process {
        $workPath = $Path
        $workPath = $workPath -replace " ", "-"
        $workPath = $workPath.toLower()

        $all.Add($workPath)
    }
    end {
        $all
    }
}
Set-Alias -Name FileWorkName -Value Get-FileWorkName
Set-Alias -Name GetFileWorkName -Value Get-FileWorkName

###########################
## FileWorkName OLD
###########################

function script:Set-WorkFileFolder { 
    [CmdletBinding()]
    # [Alias("SetWorkFileFolder", "Setup-WorkFileFolder", "SetupWorkFileFolder")]

    [OutputType([string])]
    Param(
        [Alias("WorkFile", "TestFile", "File")]
        [string]$Path,
        [Alias("TestGroup", "Group")]
        [string]$WorkGroup,
        [Alias("IsQuick")]
        [switch]$Quick
    )    
    # write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor Green
    
    $WorkFile = $Path
    $template = $WorkGroup
    # write-host $(Get-Item $(Get-Location)).BaseName
   
    if ($WorkGroup -and ((Get-Item $(Get-Location)).BaseName -eq $WorkGroup)) {
        SetWorkfolder | Out-Null
    }
    if ((-not ($WorkGroup))){
        # $WorkGroup = $(Get-Location)
        $WorkGroup = $((Get-Location | get-item).Name)
        # write-host "Quick1-File  ", $WorkFile -f Yellow
        # write-host "Quick2-Group ", $WorkGroup -f Yellow
        #write-host Quick3, $Quick -f Yellow
    }

    if ($Quick) {
        # $wf = "tx-test\domain-architect"
        # write-host $(SetWorkfolder $wf) -f Yellow
        $WorkFilename = GetFileWorkfolder $WorkFile
        # write-host $WorkFilename -f Yellow
        $wf = ("{0}\{1}" -f $WorkGroup, $WorkFilename)
        # write-host $wf -f Yellow
        $wf = $(SetWorkfolder $wf)

        # write-host "Quick1-File  ", $WorkFile -f Yellow
        # write-host "Quick2-Group ", $WorkGroup -f Yellow

        # write-host $wf -f Yellow
        return $wf
    }

    # TEMP TURN OFF ARCHIVING
    if ($false) {
    if ($template) {
        $templateArchive = ("{0}\{1}.zip" -f $PSScriptRoot, $template)
        $archive = ("{0}\{1}" -f $(Get-Location), $template)
        $archivePattern = ("{0}\*" -f $archive)
        $a = @($archivePattern)
        $compress = @{
            Path = $a
            CompressionLevel = "Fastest"
            DestinationPath = $templateArchive
        }
        if ((-not (Test-Path -Path $templateArchive)) -and (Test-Path -Path $archive)) {
            $tmp = $compress | Format-Table | Out-String
            write-host $tmp
            Compress-Archive @compress
        }

        $expand = @{
            Path = $templateArchive
            DestinationPath = $archive
        }
        if ((Test-Path -Path $templateArchive) -and (-not (Test-Path -Path $archive))) {
            $tmp = $expand | Format-Table | Out-String
            write-host $tmp
            Expand-Archive @expand
        }
    }
    }
    
    $cloc = $((Get-Location | get-item).Name)
    write-host $WorkGroup, $cloc -ForegroundColor Cyan
    write-host $($WorkGroup -eq $((Get-Location | get-item).Name)) -ForegroundColor Yellow
    
    if ($WorkGroup -ne $((Get-Location | get-item).Name)) {
        write-host $cloc, $WorkGroup, $WorkFile
        write-host $cloc, $WorkGroup, $WorkFile
        $wf = GetLocalFolder $WorkGroup
    }
    $wf = SetWorkfolder $WorkGroup
    # Write-Host Workfolder, $wf -f Yellow
    
    $testFile = GetResourcePath $WorkFile
    $testFile = get-item $testFile -ErrorAction SilentlyContinue
    if (-not ($testFile)) {
        write-host ("{0}:Missing WorkFile:{1}" -f $MyInvocation.MyCommand, $Path) -ForegroundColor Red
        return $null
    }
    
    $testShort = $("{0}\{1}.lnk" -f (get-location), $testFile.Name)
    $testShortcut = @{
        PathName = $("{0}\{1}.lnk" -f (get-location), $testFile.Name)
        TargetPath = $testFile.FullName
    }
    if (-not (Test-Path -LiteralPath $testShort)) {
        $sc = NewShortcut @testShortcut
        $tmp = $testShortcut | Format-Table | Out-String
        write-host $tmp
        Write-Host GetShortcut, $sc.TargetPath -f Yellow
    }
    $sc = GetShortcut $testShort
    # Write-Host Shortcut, $((get-item $testShort).basename) -f Yellow

    $workfilename = $(get-item $testShort).Name
    # Write-Host workfilename, $workfilename -f DarkYellow
    
    $wf = GetFileWorkfolder $testShort
    $wf = GetLocalFolder $wf 
    $wf = $(Initalize-Workfolder $workfilename)
    SetWorkfolder $wf | Out-Null
    
    # Write-Host Location, $(Get-Location) -f Cyan

    return $wf
}

###########################
## FileWorkfolder
###########################

function Get-FileWorkfolder {
    [CmdletBinding()]
    [Alias("FileWorkfolder", "CreateFileWorkfolder", "GetFileWorkfolder")]
    
    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [Alias("FilePath")]
        [string]$Path
    )  

    # write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen
		
    $workPath = GetResourcePath -Path $Path

    if ($workPath) {
        $itm = Get-Item -Path $workPath
        if ($itm.PSIsContainer) {
            return $null
        }
        else {
            $workPath = GetWorkName($itm.BaseName)
            return $workPath
        }
    }
    else {
        return $null
    }
}

# Set-WorkFileFolder "test"

function Set-FileWorkFolder {
    [Alias("SetFileWorkFolder", "Setup-FileWorkFolder", "SetupFileWorkFolder")]
    
    param(
        [Parameter(Mandatory,ValueFromPipeline)]
        [Alias("WorkFile", "TestFile", "File")]
        [string]$Path
    )
  
    begin {
        # $sapi = New-Object -ComObject Sapi.SPVoice
        # $sapi.Rate = $Speed
        $all = [System.Collections.Generic.List[Object]]::new()
    
        $dark = [System.ConsoleColor]::DarkGray
        $light = [System.ConsoleColor]::Gray
        $color = $light
    }
  
    process {
        # write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor Green
    
        $WorkFileResourcePath = GetResourcePath $Path
        if (-not ($WorkFileResourcePath)) {
            log  "ERR", ("{0}:Missing WorkFile:{1}" -f $MyInvocation.MyCommand, $Path) -ForegroundColor Red
            return $null
        }
        $WorkFileResourcePath = Get-Item $WorkFileResourcePath -ErrorAction SilentlyContinue

        $localWorkFileSCPath = $("{0}\{1}.lnk" -f (get-location), $WorkFileResourcePath.Name)
        if (-not (Test-Path -LiteralPath $localWorkFileSCPath)) {
            $localWorkFileSCMap = @{
                Path = $localWorkFileSCPath
                TargetPath = $WorkFileResourcePath.FullName
            }
            $localWorkFileShortcut = NewShortcut @localWorkFileSCMap
            # $tmp = $localWorkFileSCMap | Format-Table | Out-String
            # write-host $tmp
            # log GetShortcut, $localWorkFileShortcut.TargetPath -f Yellow
        }
    
        $localWorkFileShortcutItem = $(get-item $localWorkFileSCPath)
        # log Shortcut-BaseName, $($localWorkFileShortcutItem.BaseName) -f Gray

        $workfilename = $localWorkFileShortcutItem.Name
        # log workfilen-Name, $workfilename -f Gray
    
        $WrkfldrName = GetFileWorkfolder $localWorkFileSCPath
        # log FileWorkfolderName, $WrkfldrName -f Gray

        $Wrkfldr = GetLocalFolder $WrkfldrName 
        # log File-LocalFolder, $Wrkfldr -f Gray

        $Wrkfldr = $(Initalize-Workfolder $workfilename)
        # log Initalizing, $Wrkfldr -f Gray

        $Wrkfldr = SetWorkfolder $WrkfldrName
        # log FileWorkfolder, $Wrkfldr -f Gray
    
        # log Location, $(Get-Location) -f Cyan
        $all.Add($Wrkfldr)

        $Wrkfldr = SetWorkfolder
        # log FileWorkfolder, $Wrkfldr -f Gray

    }
    end {
        # return $Wrkfldr
        $all
    }
}

function Set-FileWorkFolderSimple {
    [CmdletBinding()]
    [Alias("SetFileWorkFolderSimple", "SetFileWorkFolderSimple", "HandleDefaultFilesSimple")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [object]$SimpleCommand
    ) 
    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen
    
    $result = $SimpleCommand.Path | SetFileWorkFolder
    $result = $result -join "`n"
    return $result
}

# SetWorkfolder "$Scripts\SimpleTest\sample" | Out-Null
# $wf = SetFileWorkFolder "Domain Architect(from-md).docx.lnk"
# log FileWorkFolder, $wf -f Yellow


