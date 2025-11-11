Import-Module Utils
Import-Module Work
Import-Module Convert

write-host $Scripts

set-location $PSScriptRoot
SetScriptRootTest -Child

$testitem = get-item "..\short doc(sample).docx.lnk"
write-host $($testitem).FullName

& $scripts\ConvertJob\ConvertJob.ps1 $($testitem).FullName

exit
