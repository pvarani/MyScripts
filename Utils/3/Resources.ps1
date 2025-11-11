function Test-IsValidPathPattern { 
	[CmdletBinding()]
	[OutputType([boolean])]
	Param(
	    [Parameter(Mandatory=$true)]
	    [ValidateNotNullOrEmpty()]
	    [string]$Path
	)  
    return (($Path.IndexOfAny([System.IO.Path]::GetInvalidPathChars()) -ge 0) -or (Test-Path -Path $Path -IsValid))
}

function script:Find-FolderPath { 
    Param(
        [Parameter(Mandatory=$true, Position=0, ValueFromPipeline)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path,
        [Alias("IsVirtual")]
        [switch]$virtual
    )
    begin {
        $all = [System.Collections.Generic.List[Object]]::new()
    }
    process {    
        $foundPath = $null
        $virtualPath = $null
        $target = $Path
        if (Split-Path -Path $Path -IsAbsolute) {
            # A:\....
            if ((Test-Path -LiteralPath $Path) -or (Test-Path -Path $Path)) {
                # $all.Add($(get-item $Path).FullName)
                $foundPath = $(get-item $Path).FullName
            }
            elseif (Test-Path -Path (Split-Path -Path $Path -Qualifier)) {
                $target = $Path
                $virtualPath = $Path
                Do {
                    $target = (Split-Path -Parent $target)
                } 
                While (!(Test-Path -Path $target))
                # $all.Add($target)
                $foundPath = $target
            }
            else {
                write-host $(Split-Path -Path $Path -Qualifier) -f Red
            }
        }
        elseif ($Path -match "^\x5c{2}[^\x5c]") {
            # \\UNC\
            write-host "Not supported", $Path -f DarkRed
        }
        else {
            if ((Test-Path -LiteralPath $Path) -or (Test-Path -Path $Path)) {
                # $all.Add($(get-item $Path).FullName)
                $foundPath = $(get-item $Path).FullName
            }
            else {
                $target = $(Get-Location).Path
                if ($Path -match "^\x2e{2}\x5c") {
                    $target = (Split-Path -Parent $(Get-Location).Path)
                    $target += ($Path -replace "^\x2e{2}", "")
                }
                elseif ($Path -match "^[\x2e\x3a]{1}\x5c") {
                    $target += ($Path -replace "^[\x2e\x3a]{1}", "")
                }
                elseif ($Path -match "^[^\x5c]{1}") {
                    $target += "\" + $Path
                }
                else {
                    $target += $Path
                }
                if ((Test-Path -LiteralPath $target) -or (Test-Path -Path $target)) {
                    # $all.Add($(get-item $target).FullName)
                    $foundPath = $(get-item $target).FullName
                }
                else {
                    $virtualPath = $target
                    Do {
                        $target = (Split-Path -Parent $target)
                    } 
                    While (!(Test-Path -Path $target))
                    # $all.Add($target)
                    $foundPath = $(get-item $target).FullName
                }
            }
        } 
        if ($foundPath) {
            if ($virtual -and $virtualPath) {
                $all.Add($virtualPath)
                # $all.Add($foundPath)
            }
            else {
                $all.Add($foundPath)
            }
        }
    }
    end {
        return $all
    }
}

##################################

function script:Get-TheFullPath { 
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string]$Path,
        [Alias("IsVirtual")]
        [switch]$virtual
    )
    $foundPath = $null
    $virtualPath = $null
    $target = $Path
    if (Split-Path -Path $Path -IsAbsolute) {
        # A:\....
        if (Test-IsValidPathPattern $Path) {
        }
        elseif ((Test-Path -LiteralPath $Path) -or (Test-Path -Path $Path)) {
            $foundPath = $(get-item $Path).FullName
        }
        elseif (Test-Path -Path (Split-Path -Path $Path -Qualifier)) {
            # TRY 
            $foundPath = $Path
        }
        else {
            write-host $(Split-Path -Path $Path -Qualifier) -f Red
        }
    }
    elseif ($Path -match "^\x5c{2}[^\x5c]") {
        # \\UNC\
        if (Test-IsValidPathPattern $Path) {
            write-host "Not supported", $Path -f DarkRed
        }
        else {
            $foundPath = $Path
        }
    }
    else {
        if ((Test-Path -LiteralPath $Path) -or (Test-Path -Path $Path)) {
            # $all.Add($(get-item $Path).FullName)
            $foundPath = $(get-item $Path).FullName
        }
        else {
            $target = $(Get-Location).Path
            if ($Path -match "^\x2e{2}\x5c") {
                $target = (Split-Path -Parent $(Get-Location).Path)
                $target += ($Path -replace "^\x2e{2}", "")
            }
            elseif ($Path -match "^[\x2e\x3a]{1}\x5c") {
                $target += ($Path -replace "^[\x2e\x3a]{1}", "")
            }
            elseif ($Path -match "^[^\x5c]{1}") {
                $target += "\" + $Path
            }
            else {
                $target += $Path
            }
            if ((Test-Path -LiteralPath $target) -or (Test-Path -Path $target)) {
                # $all.Add($(get-item $target).FullName)
                $foundPath = $(get-item $target).FullName
            }
            else {
                $foundPath = $target
            }
        }
    } 
    return $foundPath
}

function script:Get-FullPath { 
    Param(
        [Parameter(Mandatory=$true, Position=0, ValueFromPipeline)]
        [ValidateNotNullOrEmpty()]
        [string]$Path,
        [Alias("IsVirtual")]
        [switch]$virtual
    )
    begin {
        $all = [System.Collections.Generic.List[Object]]::new()
    }
    process {    
		$foundPath = $null
        if (1) {
			# write-host $Path -f magenta
			$foundPath = Get-TheFullPath $Path
		}
		else {
			write-host $Path -f red
			$foundPath = $null
			$virtualPath = $null
			$target = $Path
			if (Split-Path -Path $Path -IsAbsolute) {
				# A:\....
				if (Test-IsValidPathPattern $Path) {
				}
				elseif ((Test-Path -LiteralPath $Path) -or (Test-Path -Path $Path)) {
					$foundPath = $(get-item $Path).FullName
				}
				elseif (Test-Path -Path (Split-Path -Path $Path -Qualifier)) {
					# TRY 
					$foundPath = $Path
				}
				else {
					write-host $(Split-Path -Path $Path -Qualifier) -f Red
				}
			}
			elseif ($Path -match "^\x5c{2}[^\x5c]") {
				# \\UNC\
				if (Test-IsValidPathPattern $Path) {
					write-host "Not supported", $Path -f DarkRed
				}
				else {
					$foundPath = $Path
				}
			}
			else {
				if ((Test-Path -LiteralPath $Path) -or (Test-Path -Path $Path)) {
					# $all.Add($(get-item $Path).FullName)
					$foundPath = $(get-item $Path).FullName
				}
				else {
					$target = $(Get-Location).Path
					if ($Path -match "^\x2e{2}\x5c") {
						$target = (Split-Path -Parent $(Get-Location).Path)
						$target += ($Path -replace "^\x2e{2}", "")
					}
					elseif ($Path -match "^[\x2e\x3a]{1}\x5c") {
						$target += ($Path -replace "^[\x2e\x3a]{1}", "")
					}
					elseif ($Path -match "^[^\x5c]{1}") {
						$target += "\" + $Path
					}
					else {
						$target += $Path
					}
					if ((Test-Path -LiteralPath $target) -or (Test-Path -Path $target)) {
						# $all.Add($(get-item $target).FullName)
						$foundPath = $(get-item $target).FullName
					}
					else {
						$foundPath = $target
					}
				}
			} 
		}
        if ($foundPath) {
            $all.Add($foundPath)
        }
    }
    end {
        return $all
    }
}

function script:Find-FullPath { 
    Param(
        [Parameter(Mandatory=$true, Position=0, ValueFromPipeline)]
        [ValidateNotNullOrEmpty()]
        [string]$Path,
        [Alias("IsVirtual")]
        [switch]$virtual
    )
    begin {
        $all = [System.Collections.Generic.List[Object]]::new()
    }
    process {    
        $foundPath = $null
        if (Test-IsValidPathPattern $Path) {
            if ((Test-Path -LiteralPath $Path) -or (Test-Path -Path $Path)) {
                $foundPath = $(get-item $Path).FullName
            }
            else {
                $target = Get-FullPath $Path
                if ($target) {
                    if ((Test-Path -LiteralPath $target) -or (Test-Path -Path $target)) {
                        $foundPath = $(get-item $target).FullName
                    }
                }
            }
        }
        if ($foundPath) {
            $all.Add($foundPath)
        }
    }
    end {
        return $all
    }
}

function Get-ThePath { 
    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )   
    # return FindThePath($Path) 
    return Find-FullPath($Path) 
    
}

function Get-TheTargetPath { 
    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )
    $FullPath = Find-FullPath -Path $Path
    if ($FullPath) {
        # write-host $a, $p -ForegroundColor Green
        if ($FullPath.endswith(".lnk")) {
            # write-host $this.srcPath -ForegroundColor Green
            $sh = New-Object -ComObject WScript.Shell
            $FullPath = $sh.CreateShortcut($FullPath).TargetPath
            $FullPath = Find-FullPath -Path $FullPath
        }
    }
    return $FullPath
}

function Get-ResourcePath {
    [CmdletBinding()]
    [OutputType([string])]

    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string]$Path,
        [Alias("IsNewItem", "Force")]
        [switch]$IsNew
    )
    $resultPath = Get-TheTargetPath -Path $Path
    if ($IsNew) {
        # WORK IN PROGRESS, IF ISNEW, AND FULL/LITERAL PATH, RETURN PATH IF NOT EXISTS
    }
    return $resultPath
}
Set-Alias -Name GetResourcePath -Value Get-ResourcePath

function Get-Resources {
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [string]$Path
    )
    begin {
        $all = [System.Collections.Generic.List[Object]]::new()
    }
    process {
        # write-host $Path
        $resourcePath = Get-ResourcePath($Path)
        if ($resourcePath) {
            $all.Add($resourcePath)
        }
    }
    end {
        $all
    }
}
Set-Alias -Name GetResources -Value Get-Resources
Set-Alias -Name Resources -Value Get-Resources

function Get-PathName {
    param(
        [Parameter(Mandatory,ValueFromPipeline)]
        [string]$Path
    )
    begin {
        $all = [System.Collections.Generic.List[Object]]::new()
    }
    process {
        $FullPath = Get-TheTargetPath -Path $Path
        if ($FullPath) {
            $all.Add($FullPath)
        }
    }
    end {
        $all
    }
}
Set-Alias -Name PathName -Value Get-PathName
