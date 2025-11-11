Add-Type -assembly "system.io.compression.filesystem"

if (!($env:Path.contains("7-Zip"))) {
    $env:Path += ";$env:ProgramFiles\7-Zip"
}
# Install-Module -Name 7Zip4Powershell
Set-Alias SevenZip "$env:ProgramFiles\7-Zip\7z.exe" -Scope script

###########################
## SevenZip Compress
###########################

function script:Compress-SevenZipArchive {
    [CmdletBinding()]
    [Alias("CompressSevenZipArchive")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string]$ArchiveFile,
        [Parameter(Mandatory=$false, Position=1)]
        [ValidateNotNullOrEmpty()]
        [string]$Command = "a",
        [Parameter(Mandatory=$false, Position=2)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Switches = "",
        [Parameter(Mandatory=$true, Position=3)]
        [ValidateNotNullOrEmpty()]
        [string]$Type = "-t7z",
        [Parameter(Mandatory=$false, Position=4)]
        [ValidateNotNullOrEmpty()]
        [string[]]$FilePatterns = ""
    )
    #Usage: 7z <command> [<switches>...] <archive_name> [<file_names>...] [@listfile]
    $keyOrder = @("Command","Switches","Type","ArchiveFile","FilePatterns")
    $compress = @()
    $selectedValues = foreach ($key in $keyOrder) {
        $compress += $PSBoundParameters[$key]
    }
    if ($true) {
        $result = (SevenZip $compress | out-string)
        $result = $result -split "`n"
        if ($Verbose) {
            write-host ($result | Format-Table | out-string) -f Yellow
        }
        # Compress-Archive @compress
        # $cmdlinecall = "7z.exe " + ($compress -join " ")
        # cmd.exe /c $cmdlinecall
    }
    else {
        write-host $($compress | Format-Table | Out-String) 
    }


    return $result[-5..-2]
}

function script:CreateCompressSwitches {
    [OutputType([string[]])]
    Param(
        [string[]]$Exclude = @("*.7z", "*.lnk"),
        [Alias("Recurse")]
        [switch]$Full,
        [Alias("UseHere", "ArchiveHere")]
        [switch]$Here
    )
    <#
    $allFiles = "*.*"
    $everything = "*"
    $selectPattern = $(if($Full){$everything}else{$allFiles})
    
    # CAN ONLY DO TOP LEVEL COPY USING *.*
    # CAN NOT PACK INTO FOLDER UNLESS WORKING DIRECTORY IS BEING USED
    # CAN ONLY USE <folder-path>\pattern and not <folder-path>pattern

    $archivePattern = ('"{0}\{1}"' -f $Path, $selectPattern) ## PACKAGE FOLDER CONTENTS
    # $archivePattern = ('"{0}"' -f $pathItem) ## PACKAGE INTO FOLDER ITSELF
    $patterns = @($archivePattern)
    # $patterns += $archivePattern # MULTI EXAMPLE
    #    -r	 Enable 
    #    -r- Disable default
    #    -r0 for wildcard
    #>
    
    $recursePattern = $(if($Full){"r"}else{"r-"} )
    $recurseSwitch = "-" + $recursePattern

    if (!$exclude) {
        $exclude = @("*.7z", "*.lnk")
    }
    $excludePattern = @()
    $exclude | % {
        $excludePattern += ("-x{0}!{1}" -f $recursePattern, $_) 
    }
    $switches = @()
    $switches += $recurseSwitch
    $switches += $excludePattern    

    return $switches
    
    <#
    # FOR EXTRACTING ONLY
    # "-o" + $('"{0}"' -f $pathItem.Parent.FullName)

    #    -r	 Enable 
    #    -r- Disable default
    #    -r0 for wildcard

    # -x[<recurse_type>]<file_ref>
    # <recurse_type> ::= r[- | 0]
    # <file_ref> ::= @{listfile} | !{wildcard}
    #>
}

function script:CreateCompressFilePatterns {
    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string]$Path,
        [switch]$Full
    )
    $allFiles = "*.*"
    $everything = "*"
    $selectPattern = $(if($Full){$everything}else{$allFiles})
    
    # CAN ONLY DO TOP LEVEL COPY USING *.*
    # CAN NOT PACK INTO FOLDER UNLESS WORKING DIRECTORY IS BEING USED
    # CAN ONLY USE <folder-path>\pattern and not <folder-path>pattern

    $archivePattern = ('"{0}\{1}"' -f $Path, $selectPattern) ## PACKAGE FOLDER CONTENTS
    # $archivePattern = ('"{0}"' -f $pathItem) ## PACKAGE INTO FOLDER ITSELF
    $patterns = @($archivePattern)
    # $patterns += $archivePattern # MULTI EXAMPLE

    return $patterns
}

###########################
## SevenZip
###########################

function script:Set-SevenZipArchive {
    [CmdletBinding()]
    [Alias("SetSevenZipArchive")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [Alias("Resource")]
        [string]$Path,
        [Parameter(Mandatory=$false, Position=1)]
        [string[]]$Exclude = "",
        [Alias("Recurse")]
        [switch]$Full,
        [Alias("UseHere", "ArchiveHere")]
        [switch]$Here
    )

    $Path = Get-ResourcePath -Path $Path
    $pathItem = $($Path | Get-Item -ErrorAction SilentlyContinue)
    if (!$pathItem) {
        return $null
    }
    if (!$pathItem.PSIsContainer) {
        return $null
    }
    $archiveLocation = $pathItem.Parent.FullName
    if ($Here) {
        $archiveLocation = Get-Location
    }
    $archiveType = "7z"
    $archiveName = ("{0}.{1}" -f $pathItem.Name, $archiveType)
    $archivePath = ("{0}\{1}" -f $archiveLocation, $archiveName)
    if (Test-Path $archivePath) {
        return $archivePath
    }
    
    <#
    Usage: 7z <command> [<switches>...] <archive_name> [<file_names>...] [@listfile]

    <Commands>
      a : Add files to archive
      b : Benchmark
      d : Delete files from archive
      e : Extract files from archive (without using directory names)
      h : Calculate hash values for files
      i : Show information about supported formats
      l : List contents of archive
      rn : Rename files in archive
      t : Test integrity of archive
      u : Update files to archive
      x : eXtract files with full paths
#>
    <#
    <Switches>
      -- : Stop switches and @listfile parsing
      -ai[r[-|0]][m[-|2]][w[-]]{@listfile|!wildcard} : Include archives
      -ax[r[-|0]][m[-|2]][w[-]]{@listfile|!wildcard} : eXclude archives
      -ao{a|s|t|u} : set Overwrite mode
      -an : disable archive_name field
      -bb[0-3] : set output log level
      -bd : disable progress indicator
      -bs{o|e|p}{0|1|2} : set output stream for output/error/progress line
      -bt : show execution time statistics
      -i[r[-|0]][m[-|2]][w[-]]{@listfile|!wildcard} : Include filenames
      -m{Parameters} : set compression Method
        -mmt[N] : set number of CPU threads
        -mx[N] : set compression level: -mx1 (fastest) ... -mx9 (ultra)
      -o{Directory} : set Output directory
      -p{Password} : set Password
      -r[-|0] : Recurse subdirectories for name search
      -sa{a|e|s} : set Archive name mode
      -scc{UTF-8|WIN|DOS} : set charset for console input/output
      -scs{UTF-8|UTF-16LE|UTF-16BE|WIN|DOS|{id}} : set charset for list files
      -scrc[CRC32|CRC64|SHA256|SHA1|XXH64|*] : set hash function for x, e, h commands
      -sdel : delete files after compression
      -seml[.] : send archive by email
      -sfx[{name}] : Create SFX archive
      -si[{name}] : read data from stdin
      -slp : set Large Pages mode
      -slt : show technical information for l (List) command
      -snh : store hard links as links
      -snl : store symbolic links as links
      -sni : store NT security information
      -sns[-] : store NTFS alternate streams
      -so : write data to stdout
      -spd : disable wildcard matching for file names
      -spe : eliminate duplication of root folder for extract command
      -spf[2] : use fully qualified file paths
      -ssc[-] : set sensitive case mode
      -sse : stop archive creating, if it can't open some input file
      -ssp : do not change Last Access Time of source files while archiving
      -ssw : compress shared files
      -stl : set archive timestamp from the most recently modified file
      -stm{HexMask} : set CPU thread affinity mask (hexadecimal number)
      -stx{Type} : exclude archive type
      -t{Type} : Set type of archive
      -u[-][p#][q#][r#][x#][y#][z#][!newArchiveName] : Update options
      -v{Size}[b|k|m|g] : Create volumes
      -w[{path}] : assign Work directory. Empty path means a temporary directory
      -x[r[-|0]][m[-|2]][w[-]]{@listfile|!wildcard} : eXclude filenames
      -y : assume Yes on all queries
    #>
    <#
    # 7z <command> [<switch>...] <base_archive_name> [<arguments>...]
    # commands desc
    # a	Add
    # b	Benchmark
    # d	Delete
    # e	Extract
    # l	List
    # t	Test
    # u	Update
    # x	eXtract with full paths
    # Switch	Description
    # --	Stop switches parsing
    # -ai	Include archive filenames
    # -an	Disable parsing of archive_name
    # -ao	Overwrite mode
    # -ax	Exclude archive filenames
    # -i	Include filenames
    # -m	Set Compression Method
    # -o	Set Output directory
    # -p	Set Password
    # -r	Recurse subdirectories
    #    -r	 Enable recurse subdirectories.
    #    -r- Disable recurse subdirectories. This option is default for all commands.
    #    -r0 Enable recurse subdirectories only for wildcard names.
    # -scs	Set charset for list files
    # -slt	Show technical information
    # -sfx	Create SFX archive
    # -si	Read data from StdIn
    # -so	Write data to StdOut
    # -ssc	Set Sensitive Case mode
    # -t	Type of archive
        # 7z, zip, gzip, bzip2, or tar.
    # -u	Update options
    # -v	Create Volumes
    # -w	Set Working directory
    # -x	Exclude filenames
    # -y	Assume Yes on all queries
    #>
    <#
    # 7z a <archive_name> <file_or_directory>: Creates a new 7z archive and adds files or directories to it. 
    # 7z x <archive_name>: Extracts the contents of a 7z archive to the current directory. 
    # 7z l <archive_name>: Lists the contents of a 7z archive. 
    # 7z t <archive_name>: Tests the integrity of a 7z archive. 

    # example, if the file "listfile.txt":
    #    My programs\*.cpp
    #    Src\*.cpp
    # 7z a -tzip archive.zip @listfile.txt
    #>
    
    ## CREATE ARCHIVE FILE
    $archiveFile = $(if($Here){$archiveName}else{$archivePath})
    # $archiveFile = ($Here) ? $$archiveName : $archivePath ## PS7

    $commandOption = "a"
    $switches = (CreateCompressSwitches @PSBoundParameters)
    $archiveTypeFlag = "-t$archiveType"
    $archiveFile = $('"{0}"' -f $archiveFile)
    $patterns = (CreateCompressFilePatterns -Path $pathItem -Full)

    $ht = @{
        Command = $commandOption
        Switches = $switches
        Type = $archiveTypeFlag
        ArchiveFile = $archiveFile
        FilePatterns = $patterns
    }

    # 7z <command> [<switches>...] <archive_name> [<file_names>...] [@listfile]
    $result = (Compress-SevenZipArchive @ht)
    write-host $result -f Cyan

    return $archiveName
}

function script:Get-SevenZipArchive {
    [CmdletBinding()]
    [Alias("GetSevenZipArchive")]

    [OutputType([object[]])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("Resource")]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )
    # write-host "Path        ", $Path -f Yellow
    $pathItem = $($Path | Get-Item -ErrorAction SilentlyContinue)
    if (!$pathItem) {
        return $null
    }
    if ($pathItem.PSIsContainer) {
        return $null
    }
    $commandOption = "l"
    $archiveFile = $('"{0}"' -f $pathItem.FullName)

    $compress = @(
        $commandOption
        $archiveFile
    )
    $result = (SevenZip $compress | out-string)
    $result = $result -split "`n"
    # write-host resultLength, ($result.Length) -f Yellow
    if ($Verbose) {
        write-host ($result | Format-Table | out-string) -f Yellow
    }
    return $result[-2]

    $work = $compress -join " "
    # write-host ("[{0}]" -f $work) -f Cyan

    $cmdlinecall = "7z.exe " + $work
    write-Host $cmdlinecall -ForegroundColor Cyan
    $result = cmd.exe /c $cmdlinecall | Out-String
    write-Host $result -ForegroundColor Cyan

    return $null
    $zipEntries = [io.compression.zipfile]::OpenRead($pathItem).Entries
    
    # write-host $($zipEntries.FullName | Format-Table | Out-String) -f Cyan
    # $zipArchiveEntry = [system.io.compression.ZipArchiveEntry]$zipEntries[1]
    # $zipEntries | Format-List
    # return $zipEntries.FullName
    return $zipEntries
}

function script:SevenZipArchive {
    [CmdletBinding()]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("Resource")]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )
    
    ## Remove-Item -Path Alias:SevenZipArchive -ErrorAction SilentlyContinue

    $pathItem = $($Path | Get-Item -ErrorAction SilentlyContinue)
    if (!$pathItem) {
        return $null
    }
    $result = $null
    if ($pathItem.PSIsContainer) {
        $result = (Set-SevenZipArchive $Path)
    }
    if (!$pathItem.PSIsContainer) {
        if ($pathItem.Extension -eq ".7z") {
            $result = (Get-SevenZipArchive $Path)
        }
    }
    return $result
}

function script:SevenZipBackup {
    [CmdletBinding()]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("Resource")]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )
    ## Remove-Item -Path Alias:SevenZipArchive -ErrorAction SilentlyContinue

    $pathItem = $($Path | Get-Item -ErrorAction SilentlyContinue)
    if (!$pathItem) {
        return $null
    }
    $result = $null
    if ($pathItem.PSIsContainer) {
        $excludeFileTypes = @("*.7z", "*.lnk", "*.history", "*.ini")
        $result = (Set-SevenZipArchive -Path $Path -Exclude $excludeFileTypes -Here)
    }
    if (!$pathItem.PSIsContainer) {
        if ($pathItem.Extension -eq ".7z") {
            $result = (Get-SevenZipArchive $Path)
        }
    }
    return $result
}

###########################
## ZipArchive
###########################

function script:Set-ZipArchive {
    [CmdletBinding()]
    [Alias("ZipArchive", "SetZipArchive")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("Resource")]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )
    $pathItem = $($Path | Get-Item -ErrorAction SilentlyContinue)
    if (!$pathItem) {
        return $null
    }
    if (!$pathItem.PSIsContainer) {
        return $null
    }
    
    $archiveType = "zip"
    $archivePath = ("{0}\{1}.{2}" -f $pathItem.Parent.FullName, $pathItem.Name, $archiveType)
    if (Test-Path $archivePath) {
        return $archiveName
    }

    $archivePattern = ("{0}\*" -f $pathItem)
    $a = @($archivePattern)
    $compress = @{
        Path = $a
        CompressionLevel = "Fastest"
        DestinationPath = $archivePath
    }
    # write-host $($compress | Format-Table | Out-String) -f Cyan
    
    Compress-Archive @compress
    return $archivePath
}

function script:Get-ZipArchive {
    [CmdletBinding()]
    [Alias("GetZipArchive")]

    [OutputType([object[]])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("Resource")]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )
    write-host "Path        ", $Path -f Yellow
    $pathItem = $($Path | Get-Item -ErrorAction SilentlyContinue)
    if (!$pathItem) {
        return $null
    }
    if ($pathItem.PSIsContainer) {
        return $null
    }
    $zipEntries = [io.compression.zipfile]::OpenRead($pathItem).Entries
    
    return $zipEntries
}

###########################
## Archive
###########################

function script:Test-Archive {
    [CmdletBinding()]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("Resource")]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path,
        [Alias("IsBackup")]
        [switch]$Backup 
    )
    $Path = (Get-ResourcePath -Path $Path[0])
    $pathItem = $($Path | Get-Item -ErrorAction SilentlyContinue)
    if (!$pathItem) {
        return $null
    }
    $result = $null
    if ($pathItem.PSIsContainer) {
        # ZipArchive $Path
        if ($Backup) {
            $result = "(SevenZipBackup -Path $Path[0])"
        }
        else {
            $result = "(Set-SevenZipArchive -Path $Path[0] -Full -Here)"
        }
    }
    if (!$pathItem.PSIsContainer) {
        if ($pathItem.Extension -eq ".zip") {
            $result = "(GetZipArchive $Path[0])"
        }
        if ($pathItem.Extension -eq ".7z") {
            $result = "(GetSevenZipArchive -Path $Path[0])"
        }
    }
    # $PSBoundParameters | ft
    # log result, $result -f Cyan
    return $result
}

function script:Invoke-Archive {
    [CmdletBinding()]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("Resource")]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path,
        [Alias("IsBackup")]
        [switch]$Backup ,
        [Alias("IsGit")]
        [switch]$Git 
    )
    $Path = (Get-ResourcePath -Path $Path[0])
    $pathItem = $($Path | Get-Item -ErrorAction SilentlyContinue)
    if (!$pathItem) {
        return $null
    }
    $result = $null
    if ($pathItem.PSIsContainer) {
        # ZipArchive $Path
        if ($Backup) {
            $result = (SevenZipBackup -Path $Path[0])
        }
        else {
            $excludes = ""
            if ($git -and (Test-Path ($Path[0] + "\.gitignore"))) {
                $excludes = Get-Content (get-item ($Path[0] + "\.gitignore"))
                # write-host ($excludes | ft | out-string) -ForegroundColor Yellow
            }
            $result = (Set-SevenZipArchive -Path $Path[0] -Exclude $excludes -Full -Here)
        }
    }
    if (!$pathItem.PSIsContainer) {
        if ($pathItem.Extension -eq ".zip") {
            $result = (GetZipArchive $Path[0])
        }
        if ($pathItem.Extension -eq ".7z") {
            $result = (GetSevenZipArchive -Path $Path[0])
        }
    }
    # $PSBoundParameters | ft
    # log result, $result -f Cyan
    return $result
}
Set-Alias -Name Archive -Value Invoke-Archive -Scope script
