Import-Module Utils
Import-Module Work
. "$PSScriptRoot\0\CopyJob.ps1"

if (0) {
    $ToPath = (get-item ($Scripts + "\..\STAGE")).FullName
    Set-Location $ToPath
    $ToPath = (get-item ($ToPath + "\MyScripts")).FullName
    $FromPath = $Scripts
    $h = @{
        SyncOption = "MIR"
        FromPath = $FromPath
        Path = $ToPath
        Excludes = $true
    }
    $r = DefineRCJParams @h
    # $r | ft
    CopyJob -mir -Exclude $FromPath $ToPath
    exit
}

if (0) { # RUN LAST
    SetScriptRootTest -Child # INSTEAD OF SIBLING
    # Info
    CopyJob -cat MIR.COPY-TEST.RCJ
    exit
}

if (1) {
    SetScriptRootTest -Child
    $h = @{
        Path = $(get-item $(get-location)).FullName + "\windows-terminal-here.lnk"
        TargetPath = "$Scripts\windows-terminal-here.bat"
        # WorkingDirectory = $WorkingDirectory
        # Arguments = $currentArguments
        # Description = $Description
    }
    if (-not (get-item "windows-terminal-here.lnk" -ErrorAction SilentlyContinue)) {
        $sc = New-Shortcut @h
    }
    
. $PSScriptRoot\CopyJob.ps1 "init"
}

if (1) {
    SetScriptRootTest -Child
    # Info
    GetExcludes -Init | Out-Null
    
    $testpath = Get-ResourcePath ($Scripts + "\..\tests\UtilTestPaths.lnk")
    $LocalShortcutLnk = NewLocalShortcut $testpath 
    $LocalShortcutLnk += ".lnk"
    $testpath = Get-ResourcePath ($LocalShortcutLnk)

    # NewLocalShortcut ".......\tk\SCRIPTS"
    NewLocalFolder "copy test"
    NewLocalShortcut "copy test"
    # CopyJob -mir -Exclude $LocalShortcutLnk,"copy test"
    CopyJob -mir -Exclude $LocalShortcutLnk "copy test"
    NewLocalFolder "move test"
    NewLocalShortcut "move test"
    # jbs versioin # CopyJob Exclude=True "copy test" "move test"
    # CopyJob -Exclude "copy test","move test"
    CopyJob -Exclude "copy test" "move test"
    # jbs versioin # CopyJob mov=True Exclude=True "copy test" "move test"
    # CopyJob -mov -Exclude "copy test","move test"
    CopyJob -mov -Exclude "copy test" "move test"

    CopyJob MIR.COPY-TEST.RCJ
    CopyJob MOV.MOVE-TEST.RCJ  
}

exit
