Import-Module Utils
Import-Module Work

. "$PSScriptRoot\0\DesignJob.ps1"

set-location $PSScriptRoot
JunctionLink "Test(src)" "input7.lnk" | Out-Null
TestWorkfolder "Test(src)"

SetScriptRootTest -Child
log Location, (Get-Location) -f Cyan

# . $scripts\DesignJob\DesignJob.ps1 "init" 
& $scripts\DesignJob\DesignJob.ps1 "init" 

SetScriptRootTest -Child
log Location, (Get-Location) -f Cyan

. "$PSScriptRoot\DesignJob.ps1" "..\box-in-box.d2.lnk" "..\box in box.d2 - Shortcut.lnk"
log Location, (Get-Location)

# DesignTool --help

exit

Set-Location $PSScriptRoot
JunctionLink Test "input7.lnk"
Set-Location "Test"

# DesignJob --help
# DesignJob layout
# DesignJob themes

$designtarget = "box-in-box" # ONLY WORKS IN ELK
$designfile = "$designtarget.d2" # ONLY WORKS IN ELK
# DesignJob validate $designfile
# DesignJob -l elk $designfile # DEFAULTS SVG

$DesignOptions = @(
    "--theme=300"
    # "--dark-theme=200"     # only for svg
    "--layout=elk"         #"-l elk" 
    "--sketch"             # "-s=true"
    "-pad=0"
)

DesignTool $DesignOptions $designfile 2>$null
DesignTool $DesignOptions $designfile "$designtarget.png" 2>$null
# DesignTool $DesignOptions $designfile "$designtarget.pptx" need2>$null

exit
