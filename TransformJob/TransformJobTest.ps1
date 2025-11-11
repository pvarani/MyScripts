Import-Module Utils # -Version 2.0
Import-Module Work # -Version 2.0

. "$PSScriptRoot\0\TransformJob.ps1"

Set-Location -Path $PSScriptRoot
SetWorkfolder "short-doc(sample).lnk" | Out-Null
SetWorkfolder
& $scripts\TransformJob\TransformJob.ps1 "short-doc(sample)"

exit

$testSimpleTransform = {
    $wrk = "domain-architect(from-md)"
    $wrk = "short-doc(sample)"
    $option = "Transform"

    SetWorkfolder "$Scripts\SimpleTest\sample" | Out-Null
    if ($false) {
        SetWorkfolder $wrk | Out-Null
        $trg = GetResourcePath ($wrk + ".html")
        $RequestArgs = @($option, $trg)
    }
    else {
        $RequestArgs = @($option, $wrk)
    }

    $SimpleCommand = CreateSimpleCommand -Request $RequestArgs
    $SimpleCommand | Format-List
    $result = HandleSimpleCommand $SimpleCommand
    log result, $result -f Green
    exit
}
# & $testSimpleTransform
