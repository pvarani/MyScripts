function script:FilterOutComments {
    [CmdletBinding()]

    [OutputType([string[]])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )  
    $pathItem = $Path | Get-Item
    $inCommentBlock = $false
    $inParamBlock = $false
    $c = Get-Content $pathItem 
    $ContentList = @()
    $c | % {
        $tmp = $_.Trim()
        if ($tmp -match "<#") {
            $inCommentBlock = $true
        }
        if ($tmp -match "#>") {
            $inCommentBlock = $false
        }
        $tmp = $tmp -replace "#.*$", ""
        if ($tmp -match "Param\(") {
            $inParamBlock = $true
        }
        if ($inParamBlock -and ($tmp -match "\)") -and !($tmp -match "\]")) {
            $inParamBlock = $false
        }
        
        # if (!$inCommentBlock -and !$inParamBlock) {
        if (!$inCommentBlock) {
            $ContentList += $tmp
        }
        
    }

    return $ContentList
}

function script:FilterForScript {
    [CmdletBinding()]

    [OutputType([string[]])]
    Param(
        [string[]]$Content
    )  
    $functionList = @()
    $aliasList = @()
    $variables = @()
    $Content | % {
        $tmp = $_.Trim()
        if ($tmp -match "Param\(") {
            $inParamBlock = $true
        }
        if ($inParamBlock -and ($tmp -match "\)") -and !($tmp -match "\]")) {
            $inParamBlock = $false
        }
        
        # if (!$inCommentBlock -and !$inParamBlock) {
        if (!$inParamBlock) {
            if ($tmp -match "^\s*function") {
                $pattern = "^\x20*function\x20+([^\x20\x3D]+)\x20{?"
                $regex = [regex]::new($pattern,[System.Text.RegularExpressions.RegexOptions]::Multiline + [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
                $Matches = $regex.Matches($tmp)
                foreach ($match in $Matches) {
                    if ($match.Groups[1].Value -match "script:") {
                        $tmp = $match.Groups[1].Value -replace "script:", ""
                        # Write-Host ("{0}" -f $tmp) -f Magenta
                    }
                    else {
                        $tmp = $match.Groups[1].Value
                        $functionList += $tmp
                        # Write-Host ("{0}" -f $tmp) -f Yellow
                    }
                }
            }
            if ($tmp -match "set-alias -name") {
                $pattern = "^\x20*set-alias\x20+-name\x20+([^\x20]+)\x20"
                $regex = [regex]::new($pattern,[System.Text.RegularExpressions.RegexOptions]::Multiline + [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
                $Matches = $regex.Matches($tmp)
                foreach ($match in $Matches) {
                    $aliasList += $match.Groups[1].Value
                    # Write-Host ("{0}" -f $match.Groups[1].Value) -f Green
                }
            }
            elseif ($tmp -match "set-alias") {
                $pattern = "^\x20*set-alias\x20+([^\x20]+)\x20"
                $regex = [regex]::new($pattern,[System.Text.RegularExpressions.RegexOptions]::Multiline + [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
                $Matches = $regex.Matches($tmp)
                foreach ($match in $Matches) {
                    $aliasList += $match.Groups[1].Value
                    # Write-Host ("{0}" -f $match.Groups[1].Value) -f Green
                }
            }
            # BEST PRACTICE FOR FINDING
            if ($tmp -match "Set\x2DVariable \x2Dname") {
            	  # Write-Host "XXXX", ($tmp -match "Set\x2DVariable \x2Dname"), $tmp
                # $pattern = "\x20*set\x2Dvariable\x20+\x2Dname\x20+"
            	  # Write-Host "XXXX", ($tmp -match $pattern), $tmp -f red
                $pattern = "\x20*set\x2DVariable\x20+\x2Dname\x20+([^\x20]+)\x20+"
                $regex = [regex]::new($pattern,[System.Text.RegularExpressions.RegexOptions]::Multiline + [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
                $Matches = $regex.Matches($tmp)
                # Write-Host $Matches.length
                foreach ($match in $Matches) {
                    $variables += $match.Groups[1].Value
                    # Write-Host ("{0}" -f $match.Groups[1].Value) -f Magenta
                }
            }
        }
        
    }

    return @{
        function = $functionList
        alias = $aliasList
        variable = $variables
    }
}

function Get-FileFilterForScript {
    param(
        [Parameter(Mandatory,ValueFromPipeline)]
        [System.IO.FileInfo]$SctiptFile
    )
    begin {
        $all = [System.Collections.Generic.List[Object]]::new()
    }
    process {
        $pathItem = $SctiptFile
        
        $scriptName = $pathItem.BaseName
        $jsout = ("{0}\{1}.js" -f $pathItem.DirectoryName, $scriptName)

        $ContentListArray = (FilterOutComments -Path $pathItem)
        $ContentListArray = ([string[]]$ContentListArray)
        $ht = (FilterForScript($ContentListArray))
        $ht.Add("name", $scriptName)
        
        $psco = [PSCustomObject]$ht
        $htjsString = ConvertTo-Json -InputObject $psco
        # write-host htjs, $htjsString

        Set-Content -Path $jsout -Value $htjsString

        # $psco = ConvertFrom-Json -InputObject $htjsString
        
        # $all.Add($jsout) | Out-Null
        # $all.Add($htjsString) | Out-Null
        $all.Add($psco) | Out-Null
    }
    end {
        $all
    }
}
Set-Alias -Name FileFilterForScript -Value Get-FileFilterForScript

function script:FilterForPowerShellExports {
    [CmdletBinding()]
    [Alias("PowerShellExports")]

    [OutputType([string[]])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )  
    $pathItem = $Path | Get-Item
    $inCommentBlock = $false
    $inParamBlock = $false
    $c = Get-Content $pathItem 
    $functionList = @()
    $aliasList = @()
    $variables = @()
    $c | % {
        $tmp = $_
        if ($tmp -match "<#") {
            $inCommentBlock = $true
        }
        if ($tmp -match "#>") {
            $inCommentBlock = $false
        }
        $tmp = $tmp -replace "#.*$", ""
        if ($tmp -match "Param\(") {
            $inParamBlock = $true
        }
        if ($inParamBlock -and ($tmp -match "\)") -and !($tmp -match "\]")) {
            $inParamBlock = $false
        }
        
        if (!$inCommentBlock -and !$inParamBlock) {
            if ($tmp -match "^\s*function") {
                $pattern = "^\x20*function\x20+([^\x20\x3D]+)\x20{?"
                $regex = [regex]::new($pattern,[System.Text.RegularExpressions.RegexOptions]::Multiline + [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
                $Matches = $regex.Matches($tmp)
                foreach ($match in $Matches) {
                    if ($match.Groups[1].Value -match "script:") {
                        $tmp = $match.Groups[1].Value -replace "script:", ""
                        # $functionList += $tmp
                        Write-Host ("{0}" -f $tmp) -f Magenta
                    }
                    else {
                        $tmp = $match.Groups[1].Value
                        $functionList += $tmp
                        Write-Host ("{0}" -f $tmp) -f Yellow
                    }
                }
            }
            if ($tmp -match "set-alias -name") {
                $pattern = "^\x20*set-alias\x20+-name\x20+([^\x20]+)\x20"
                $regex = [regex]::new($pattern,[System.Text.RegularExpressions.RegexOptions]::Multiline + [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
                $Matches = $regex.Matches($tmp)
                foreach ($match in $Matches) {
                    $aliasList += $match.Groups[1].Value
                    Write-Host ("{0}" -f $match.Groups[1].Value) -f Green
                }
            }
            elseif ($tmp -match "set-alias") {
                $pattern = "^\x20*set-alias\x20+([^\x20]+)\x20"
                $regex = [regex]::new($pattern,[System.Text.RegularExpressions.RegexOptions]::Multiline + [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
                $Matches = $regex.Matches($tmp)
                foreach ($match in $Matches) {
                    $aliasList += $match.Groups[1].Value
                    Write-Host ("{0}" -f $match.Groups[1].Value) -f Green
                }
            }
            elseif ($tmp -match "\[alias\(") {
                $pattern = "\x22([^\x22]+)\x22"
                $Matches = ([regex]$pattern).Matches($tmp);
                # $Matches | Get-Member
                foreach ($match in $matches) {
                    $aliasList += $match.Groups[1].Value
                    Write-Host ("{0}" -f $match.Groups[1].Value) -f Cyan
                }
            }
            # BEST PRACTICE FOR FINDING
            if ($tmp -match "Set\x2DVariable \x2Dname") {
            	  # Write-Host "XXXX", ($tmp -match "Set\x2DVariable \x2Dname"), $tmp
                # $pattern = "\x20*set\x2Dvariable\x20+\x2Dname\x20+"
            	  # Write-Host "XXXX", ($tmp -match $pattern), $tmp -f red
                $pattern = "\x20*set\x2DVariable\x20+\x2Dname\x20+([^\x20]+)\x20+"
                $regex = [regex]::new($pattern,[System.Text.RegularExpressions.RegexOptions]::Multiline + [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
                $Matches = $regex.Matches($tmp)
                # Write-Host $Matches.length
                foreach ($match in $Matches) {
                    $variables += $match.Groups[1].Value
                    Write-Host ("{0}" -f $match.Groups[1].Value) -f Magenta
                }
            }
        }
        
    }

    return @{
        function = $functionList
        alias = $aliasList
        variable = $variables
    }
}

function Get-FilePowerShellExports {
    param(
        [Parameter(Mandatory,ValueFromPipeline)]
        [System.IO.FileInfo]$SctiptFile
    )
    begin {
        $all = [System.Collections.Generic.List[Object]]::new()
    }
    process {
        $pathItem = $SctiptFile
        write-host pathItem, $pathItem -f Cyan
        write-host $pathItem.BaseName, $pathItem.DirectoryName -f Yellow
        $jsout = ("{0}\{1}.js" -f $pathItem.DirectoryName, $pathItem.BaseName)
        write-host $jsout -f Yellow

        $ht = FilterForPowerShellExports -Path $pathItem
        write-host ht, ($ht | format-list | Out-String)
        $htjs = ConvertTo-Json -InputObject $ht
        write-host htjs, ($htjs | format-list | Out-String)

        write-host $jsout -f Yellow
        Set-Content -Path $jsout -Value $htjs

        $ht = ConvertFrom-Json -InputObject $htjs
        write-host ht, ($ht | format-list | Out-String)
        
        $all.Add($jsout) | Out-Null
    }
    end {
        $all
    }
}
Set-Alias -Name FilePowerShellExports -Value Get-FilePowerShellExports
