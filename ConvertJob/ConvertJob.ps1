Import-Module Utils # -Version 2.0
Import-Module Work # -Version 2.0
Import-Module Convert # -Version 1.0

# . "$PSScriptRoot\ConvertJobOP.ps1"

$script:ScriptPath = $MyInvocation.MyCommand.Path
$script:scriptop = [io.path]::GetFileNameWithoutExtension($ScriptPath)
if ($args.Count -eq 0) {
    if ($psISE) {
        Get-InformationAboutScript 
    }
    # write-host $ScriptName
    # $MyInvocation | fl
    # $MyInvocation.MyCommand | fl
    # $scriptop = [io.path]::GetFileNameWithoutExtension($MyInvocation.MyCommand.Name)
}
elseif ($args.Count -eq 1 -and $args -eq "init") {
    if ($psISE) {
        Set-Location $PSScriptRoot
    }
    $ht = BatchScriptOpTable $ScriptPath
    CreateHelpers @ht
    if (-not (get-item "windows-terminal-here.lnk" -ErrorAction SilentlyContinue)) {
        $h = @{
            Path = $(get-item $(get-location)).FullName + "\windows-terminal-here.lnk"
            TargetPath = "$Scripts\windows-terminal-here.bat"
        }
        $sc = New-Shortcut @h
    }
}
elseif ($args.Count -gt 0) {
    $scriptcommand = Get-Command $scriptop -ErrorAction SilentlyContinue
    # & $scriptcommand @PSBoundParameters
    & $scriptcommand @args
}

exit

$private:TestBlock = {
    # $PSBoundParameters.Path = "init"
    # $PSBoundParameters.Environments = $true
    # $PSBoundParameters.NetDrives = $true
    # Invoke-CopyJob "init"
    Invoke-CopyJob

}
# & $TestBlock


