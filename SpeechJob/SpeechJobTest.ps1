
Set-Location -Path $PSScriptRoot
$trg = "atx(reference)"
SetWorkfolder "$trg.lnk" | Out-Null

# & $scripts\SpeechJob\SpeechJob.ps1 -IsQuiet $(get-item ("$trg.ssml")).FullName

SetWorkfolder
& $scripts\SpeechJob\SpeechJob.ps1 -IsQuiet $trg
