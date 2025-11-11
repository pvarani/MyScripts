if (!($env:Path.contains("CSDiff"))) {
    $env:Path += ";C:\Program Files (x86)\ComponentSoftware\CSDiff"
}

function Script:Invoke-Contrast {
    [CmdletBinding()]
    [Alias("CSDiffResources")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0, ValueFromRemainingArguments=$true)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path,
        [Alias("Script")]
        [switch]$IsScript
    )  
    
    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen
    
    $realizedPaths = $($Path | Get-Resources)   
    $realizedPaths = $($realizedPaths | Get-Item)   
    # write-host ($realizedPaths.Name | format-list | Out-String)

    $folders = [object[]]$($realizedPaths | Where-Object { $_.PSIsContainer } )
    $files = [object[]]$($realizedPaths | Where-Object { !($_.PSIsContainer) } )
    
    $isFolders = ($folders.Length -eq 2)
    $isFiles = ($files.Length -eq 2)

    $f = $null
    if ($isFiles) {
        # $f = ('"{0}" "{1}" basefileName cmpfolderName' -f $files[0], $files[1])
        $f = ('"{0}" "{1}" "{2}" "{3}"' -f $files[0], $files[1], $files[0].BaseName, $files[1].BaseName)
    }
    if ($isFolders) {
        # $f = ('"{0}" "{1}" basefolderName cmpfolderName' -f $folders[0], $folders[1])
        $f = ('"{0}" "{1}" "{2}" "{3}"' -f $folders[0], $folders[1], $folders[0].BaseName, $folders[1].BaseName)
    }
    if (!$f) {
        return $null
    }
    if ($isFiles) {
        write-host "baseName", $files[0].BaseName -f Red
        write-host "referenceName", $files[1].BaseName -f Blue
    }
    if ($isFolders) {
        write-host "baseName", $folders[0].BaseName -f Red
        write-host "referenceName", $folders[1].BaseName -f Blue
    }
    
    # CSDiff.exe /OoutFormatOutfile [/bblanksMode] [/scomparMethod] [/i] [/n] [/t=nnn] [/q] BaseFileName CmpFileName [BaseFileTitle CmpFileTitle] 
    # CSDiff.exe /OoutFormatOutfile [/q] [/bblanksMode] [/scomparMethod] [/i] [/IfileTypes | /XfileTypes] [/d] [/rReportDescription] BaseFolderName CmpFolderName [BaseFolderTitle CmpFolderTitle] 
    # /IfileTypes - Generate a report that includes only the specified file types (extensions) 
    # (File types should be written in the form /I*.txt;*.exe) *.ps1;*.bat
    
    $fa = @()
    if (($isFolders) -and ($IsScript)) {
        $fa += "/I*.ps1;*.bat;*.lnk"
    }
    $fa += $f

    # write-host $f
    # csdiff.exe $fa
    # cmd.exe /c "csdiff.exe $fa"
    # Start-Process -FilePath "csdiff.exe" -ArgumentList $fa -NoNewWindow -Wait # DO NOT WAIT FOR WINDOW CLOSE
    Start-Process -FilePath "csdiff.exe" -ArgumentList $fa -NoNewWindow
    # log result, $result
    return $null
}

Set-Alias -Name Contrast -Value Invoke-Contrast -Scope Script
