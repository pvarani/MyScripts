# Import-Module Utils -Version 3.0
# Import-Module Work -Version 1.0
# set-location $PSScriptRoot
# JunctionLink "2" "2.0 - Shortcut.lnk" | Out-Null
# TestWorkfolder "2"
# exit

. "$PSScriptRoot\3\Utils.ps1"

$testpaths = {
    $Green = [System.ConsoleColor]::Green
    $Yellow = [System.ConsoleColor]::Yellow
    $Red = [System.ConsoleColor]::Magenta
    
    $simpleFind = @(
        "test-paths\1.txt"
        "\test-paths\1.txt"
        ".\test-paths\1.txt"
        ".\test-paths\..\test-paths\1.txt"
        # "\test-paths\1.txt" # COMPLX BUT NOT SIMPLE FOUND
        "test-paths\a"
        "test-paths\a\2 3.txt"
        "test-paths\a\b c"
        "test-paths\a"
        "test-paths\a\2 3.txt"
        ".\test-paths\a"
        ".\test-paths\a\2 3.txt"
        "..\UtilTestPaths\test-paths\a"
        "..\UtilTestPaths\test-paths\a\2 3.txt"
    )
    $complexFind = @(
        "\test-paths\a\b c\4.txt"
        "\test-paths\a\b c\d"
        "\test-paths\a"
        "\test-paths\a\2 3.txt"
    )    
    $simpleLost = @(
        "-\test-paths\a\b c\d"  # Invalid
        "D:\HOME\fake\path"
        "fake-paths\a"
        "\fake-paths\a"
        ".\fake-paths\a"
        "..\fake-paths\a"
        # "\\test-paths\a" ## TOO LONG TO WAIT WHILE TEST
        # "\\test-paths\a\2 3.txt"
    )
    		
 		$profileroot = $(split-path $profile)

    $p = $simpleFind + $complexFind 

    $workingPath = "$profileroot\Scripts\UtilTest\UtilTestPaths"
    $workingPath = "$profileroot\Tests\UtilTest\UtilTestPaths"
    $hiddenPath = "$profileroot\Scripts"
    set-location $hiddenPath
    set-location $workingPath
    # $p[6..8] | % {
    # $p[10..17] | % {
    if (0) {
        $p | % {
            # log $_, $(IsValidPathPattern($_)) -f Cyan
            # log $_, $(Test-IsValidPathPattern($_)) -f Green
            $FoundPath = FindThePath($_)
            if ($FoundPath) {
                $light = [System.ConsoleColor]::Green
            }
            else {
                $light = [System.ConsoleColor]::Magenta
            }
            log $( if ($FoundPath) {"Found"} else {"Not"}), $("{0} {1}" -f $_, $FoundPath) -f $light
        }
    }

    $simpleFind | ft
    $r = $simpleFind | GetResources 
    write-log ($r | ft | Out-String) -f cyan
    
    $r = $complexFind | Get-FullPath 
    write-log ($r | ft | Out-String) -f Yellow
    
    if (0) {
        $p | % {
            write-host $_
            $FoundPath = Find-FullPath($_)
            if ($FoundPath) {
                $light = [System.ConsoleColor]::Green
            }
            else {
                $light = [System.ConsoleColor]::Magenta
            }
            write-log $( if ($FoundPath) {"Found"} else {"Not"}), $FoundPath -f $light
            if (!$FoundPath) {
                $FoundPath = Get-FullPath $_
                write-log $( if ($FoundPath) {"Found"} else {"Not"}), $FoundPath -f cyan
            }
        }
    }
    
    $r = $p | Get-PathName
    write-log ($r | ft | Out-String) -f Yellow
    write-log ($r.length) -f Yellow
    
    $r = $p | Get-Resources
    write-log ($r | ft | Out-String) -f cyan
    write-log ($r.length) -f cyan
    
}
& $testpaths
# ScriptInfoBasic

