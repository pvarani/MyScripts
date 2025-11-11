
# Import-Module Utils -Version 2.0
# Import-Module Work -Version 2.0

if (0) {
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
. $PSScriptRoot\Archive.ps1 "init"
}

if (1) {
    SetScriptRootTest -Child 
    & "$PSScriptRoot\Archive.ps1" "$Scripts\Archive"
    & "$PSScriptRoot\Archive.ps1" "Archive.7z"
}

exit

$testArchives = {
    SetScriptRootTest -Child
    $testFolderPath = $scripts
    $testFolder = (get-item $testFolderPath).basename
    write-host $testFolderPath
    write-host $testFolder
    
    if (Test-Path "$testFolder.7z") {
        # $result = (Archive -Path "$testFolder.7z")
        $result = (Archive -Path "$testFolder.7z")
        Write-Host result, $result -f Blue
        Remove-Item "$testFolder.7z"
        exit
    }

    # $result = SetSevenZipArchive -Path $testFolder -Here
    # $result = SetSevenZipArchive -Path $testFolder -Full -Here
    $result = Archive -Path $testFolderPath  -git

    write-host $result -f Red
}
# & $testArchives

exit

$private:TestBlock = {
    # $PSBoundParameters.Path = "init"
    # $PSBoundParameters.Environments = $true
    # $PSBoundParameters.NetDrives = $true
    # Invoke-CopyJob "init"
    Invoke-CopyJob

}
# & $TestBlock
