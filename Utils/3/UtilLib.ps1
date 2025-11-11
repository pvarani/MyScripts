function New-LocalFolder { 
    [CmdletBinding()]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )
    if (!(test-path -Path $Path)) {
        New-Item -Path $Path -ItemType Directory | Out-Null
    }
    return $(Get-Item -Path $Path).FullName
}
Set-Alias -Name NewLocalFolder -Value New-LocalFolder
Set-Alias -Name GetLocalFolder -Value New-LocalFolder

$ScriptMetadataForUtilLib = {
	[OutputType([PSCustomObject])]
	$o = get-content "$PSScriptRoot\UtilLib.js" -Raw
	$o = ConvertFrom-Json $o
	return $o
}

function Get-PathStack {
    [CmdletBinding()]

    [OutputType([hashtable])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string]$CommandName,
        [Parameter(Mandatory=$false, Position=1)]
        [Alias("Resource")]
        [string[]]$Path
    )
    $Command = Get-Command $CommandName -ErrorAction SilentlyContinue
    if (!$Command) {
        Write-Error "CRITICAL ERROR!"
        return $null
    }
    if (!$Command.Parameters) {
        # NOT AN ERROR, PERFECTLY ACCEPTABLE
        return $null
    }
    $PathParameter = $Command.Parameters["Path"]
    if (!$PathParameter) {
        # NOT AN ERROR, PERFECTLY ACCEPTABLE
        return $null
    }
    
		$IsPathParameterMandatory = $PathParameter.Attributes.Mandatory
      
    $IsPathStringEmpty = ([string]::IsNullOrEmpty($Path))
    if ($IsPathParameterMandatory -and $IsPathStringEmpty) {
        Write-Error "CRITICAL ERROR!"
        return $null
    }
    if ($IsPathStringEmpty) {
        return $null
    }
    
    $IsPathStringArray = ($Path -is [array])
    $IsPathString = (!($Path -is [array]))
    $IsPathParameterStringArray = ($PathParameter.ParameterType.Name -eq "String[]")
    $IsPathParameterString = (!($PathParameter.ParameterType.Name -eq "String[]"))

    $pathStack = @{}
    if ($IsPathParameterStringArray) {
        if ($IsPathStringArray) {
            $pathStack.Path = $Path
        }
        else {
            $pathStack.Path = ([string[]]$Path)
        }
    }
    else {
        if ($IsPathStringArray) {
            $pathStack.Path = $Path[0]
        }
        else {
            $pathStack.Path = ([string]$Path)
        }
    }
    return $pathStack
}
Set-Alias -Name CreatePathStack -Value Get-PathStack

$testPathStack = {
    $ht = CreatePathStack -Path "Test" -CommandName "Get-Workfiles"
    write-host ($ht | Format-Table | Out-String) -f Cyan
    $ht = CreatePathStack -Path @("Test1", "Test2") -CommandName "Get-Workfiles"
    write-host ($ht | Format-Table | Out-String) -f DarkCyan

    $ht = CreatePathStack -Path "Test" -CommandName "Add-Workfiles"
    write-host ($ht | Format-Table | Out-String) -f Cyan
    $ht = CreatePathStack -Path @("Test1", "Test2") -CommandName "Add-Workfiles"
    write-host ($ht | Format-Table | Out-String) -f DarkCyan
}






