# write-host PSScriptRoot, $PSScriptRoot -f Magenta

###########################
## Constant
###########################

function Set-Constant {
    <#
        .SYNOPSIS
            Creates constants.
        .DESCRIPTION
            This function can help you to create constants so easy as it possible.
            It works as keyword 'const' as such as in C#.
        .EXAMPLE
            PS C:\> Set-Constant a = 10
            PS C:\> $a += 13

            There is a integer constant declaration, so the second line return
            error.
        .EXAMPLE
            PS C:\> const str = "this is a constant string"

            You also can use word 'const' for constant declaration. There is a
            string constant named '$str' in this example.
        .LINK
            Set-Variable
            About_Functions_Advanced_Parameters
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true, Position=0)]
        [string][ValidateNotNullOrEmpty()]$Name,

        [Parameter(Mandatory=$true, Position=1)]
        [char][ValidateSet("=")]$Link,

        [Parameter(Mandatory=$true, Position=2)]
        [object][ValidateNotNullOrEmpty()]$Mean,

        [Parameter(Mandatory=$false)]
        [string]$Surround = "script"
    )
    # The difference between "Constant" and "ReadOnly" is that a read-only 
    # variable can be removed (and then re-created) via
    # Set-Variable -n $name -val $mean -opt Constant -s $surround
    # Set-Variable -n $name -val $mean -opt Constant -s $surround
    Set-Variable -Value $mean -Option ReadOnly -Scope $surround -Name $name 
}
Set-Alias const Set-Constant

###########################
## Script Variables, Constants & Patterns
###########################

if (!$wpsroot) {
	Set-Variable -Name MyDocs -Value  ([environment]::getfolderpath("mydocuments")) -Option ReadOnly -Scope Global
	Set-Variable -Name wpsroot -Value "$MyDocs\WindowsPowerShell" -Option ReadOnly -Scope Global
	Set-Variable -Name ps7root -Value "$MyDocs\PowerShell" -Option ReadOnly -Scope Global
	Set-Variable -Name scproot -Value $wpsroot -Option ReadOnly -Scope Global
	if ($profile) {
		Set-Variable -Name psxroot -Value $(split-path $profile) -Option ReadOnly -Scope Global
	}
}

if ($false) {
    #DO NOT USE CONSTANT DECLARATION IN MODULES
    ## const wpsroot = "-\WindowsPowerShell"
    ## const ps7root = "-\PowerShell"
    const scproot = $wpsroot 

    #							"   <   >   |    /  *   :   ?
    const invchrList		= "\x22\x3C\x3E\x7C\x2f\x2a\x3a\x3f"
    const invchrs			= $("[" + $invchrList + "]")
    #							"   <   >   |    /  \   *   :   ?
    const invpthchrs		= "\x22\x3C\x3E\x7C\x2f\x5c\x2a\x3a\x3f"
    const invpth			= $("[" + $invpthchrs + "]")
    const pthptrn			= $("^([a-aA-Z]{1}(?=:))|^(\x5c)\x5c([^" + $invpthchrs + "]+)")
    const shrtptrn			= $("^\x5c?[^" + $invpthchrs + "][^" + $invchrList + "]*$")
    const uncptrn			= $("^\x5c{2}[^" + $invchrList + "]+$")
    const uncfullptrn		= $("^\x5c{2}[^" + $invchrList + "]+\x5c[^" + $invchrList + "]$")
    const ltrptrn			= "([a-aA-Z]\x3a\x5c)([^\x5c]+)?"
    const validVisible		= "^[\x20-\x7E]+$"
}

if ($true) {
    # USE VARIABLE DECLARATION IN MODULES
    # $wpsroot = "~\WindowsPowerShell"
    # $ps7root = "~\PowerShell"
    # $scproot = $wpsroot 

    #							"   <   >   |    /  *   :   ?
    $invchrList		= "\x22\x3C\x3E\x7C\x2f\x2a\x3a\x3f"
    $invchrs			= $("[" + $invchrList + "]")
    #							"   <   >   |    /  \   *   :   ?
    $invpthchrs		= "\x22\x3C\x3E\x7C\x2f\x5c\x2a\x3a\x3f"
    $invpth			= $("[" + $invpthchrs + "]")
    $pthptrn			= $("^([a-aA-Z]{1}(?=:))|^(\x5c)\x5c([^" + $invpthchrs + "]+)")
    $shrtptrn			= $("^\x5c?[^" + $invpthchrs + "][^" + $invchrList + "]*$")
    $uncptrn			= $("^\x5c{2}[^" + $invchrList + "]+$")
    $uncfullptrn		= $("^\x5c{2}[^" + $invchrList + "]+\x5c[^" + $invchrList + "]$")
    $ltrptrn			= "([a-aA-Z]\x3a\x5c)([^\x5c]+)?"
    $validVisible		= "^[\x20-\x7E]+$"
}

###########################
## Methods
###########################

function Get-CallStackRoots { 
		[CmdletBinding()]
		[OutputType([string[]])]
		Param()  

    $callStack = Get-PSCallStack 
    $invocationInfo = $callStack | Select-Object -Property InvocationInfo
    $scriptRoots = [System.Collections.Generic.HashSet[string]]::new()

    $invocationInfo | Where-Object { !!($_.InvocationInfo.PSScriptRoot) } | % {
        $scriptRoots.Add($_.InvocationInfo.PSScriptRoot) | Out-Null
    }
    $scriptRoots = [array]$scriptRoots
    [array]::Reverse($scriptRoots)
    # $scriptRoots | % { write-host $_ -f Cyan }
    return $scriptRoots
}

function Get-LocalCommands {
    Param()
    Get-Command | where-object -FilterScript { $_.Source -eq "" }
}
Set-Alias -Name LocalCommands -Value Get-LocalCommands

function Get-LocalAlias {
    Param()
    $alias = Get-Alias | where-object -FilterScript { $_.Source -eq "" }

    $inits = $alias | where-object  -FilterScript { $_.Name -match "^init" }
    write-host $($inits.Name | format-table | out-string)

    $jobs = $alias | where-object  -FilterScript { $_.Name -match "job$" }
    write-host $($jobs.Name | format-table | out-string)
    
    $simple = $alias | where-object  -FilterScript { $_.Name -match "^simple|simple$" }
    write-host $($simple.Name | format-table | out-string)

    $handle = $alias | where-object  -FilterScript { $_.Name -match "^handle" }
    write-host $($handle.Name | format-table | out-string)
    write-host $($handle.ResolvedCommandName | format-table | out-string)
    

    # write-host $($handle | format-table | out-string)
    # $handle[1] | Format-List 
    # $handle[1] | Get-Member | Format-List 
}
Set-Alias -Name LocalAlias -Value Get-LocalAlias

function Write-Log {
    [CmdletBinding()]
    Param(
        [Parameter(Mandatory=$false, Position=0)]
        [string[]]$Message,
        [switch]$IsLoud,
        [Alias("f")]
        [System.ConsoleColor]$ForegroundColor
    ) 
    if (-not ($Message)) {
        return
    }
    $dark = [System.ConsoleColor]::DarkGray
    $light = [System.ConsoleColor]::White
    try {
        if ($IsLoud) {
            $dark = [System.ConsoleColor]::DarkYellow
            $light = [System.ConsoleColor]::Yellow
        }
        if ($ForegroundColor -and (-not ($ForegroundColor -match "^Dark")) -and ($ForegroundColor -ne "White")) {
            $dark = [Enum]::Parse([System.ConsoleColor], "Dark" + $ForegroundColor)
            $light = $ForegroundColor
        }

        $newline = (($Message -is [array]) -and $Message.Length -gt 1 -and (!!($Message[1])))

        # foreach ($color in [Enum]::GetValues([ConsoleColor])) { Write-Output $color }
        if (-not $newline) {
            write-host $Message -f $dark
        }
        else {
            write-host $Message[0], "" -NoNewline:$newline -f $dark
            # write-host $Message.Length -f Magenta
            $lines = $Message | Select-Object -Skip 1
            # write-host $lines.Length -f Magenta
            $lines | % {
                write-host $_ -f $light
            }
        }
    }
    catch {
    }
}
Set-Alias -Name Log -Value Write-Log
    
$ScriptInfoBasicBlock = { ## INTERESTING EFFECTS
    # write-host "ScriptInfoBasicBlock"
        $calm = [System.ConsoleColor]::Yellow
        $alert = [System.ConsoleColor]::Yellow
        $alrm = [System.ConsoleColor]::Magenta
        $msglevel = $calm
        $IsNotScript = (-not ($MyInvocation.ScriptName))
        # log IsNotScript, $IsNotScript -f Cyan
        if ($IsNotScript) {
            $msglevel = $alert
        }
        else {
            log "Script DirectoryName", $(get-item $MyInvocation.ScriptName).DirectoryName -f Yellow
        }
        log "Calling from script is", ("[{0}]" -f $(-not ($IsNotScript))) -f $msglevel
        log ScriptName, $MyInvocation.ScriptName -f $msglevel
        log PSCommandPath, $PSCommandPath -f $msglevel
        log PSScriptRoot, $PSScriptRoot -f $msglevel
        log MyCommand, $MyInvocation.MyCommand.ToString().substring(0,64)
        log Line, $MyInvocation.Line.Trim()
        log ScriptName, $MyInvocation.ScriptName
        log CommandOrigin, $MyInvocation.CommandOrigin
        log CommandRuntime, $MyInvocation.CommandRuntime
        log InvocationName, $MyInvocation.InvocationName
        
        # log MyInvocation-Parameters, $MyInvocation.MyCommand.Parameters.keys -ForegroundColor DarkYellow

        # log $($PSCmdlet | format-list | Out-String)
        # $MyInvocation | Get-Member
        # $MyInvocation | Format-List
}
# & $ScriptInfoBasicBlock

function Get-ScriptInfoBasic {
    [CmdletBinding()]
    Param() 
    if ($true) {
        $calm = [System.ConsoleColor]::Gray
        $alert = [System.ConsoleColor]::Yellow
        $alrm = [System.ConsoleColor]::Magenta
        $msglevel = $calm
        $IsNotScript = (-not ($MyInvocation.ScriptName))
        # log IsNotScript, $IsNotScript -f Cyan
        if ($IsNotScript) {
            $msglevel = $alert
        }
        else {
            log "Script DirectoryName", $(get-item $MyInvocation.ScriptName).DirectoryName -f Yellow
        }
        log "Calling from script is", ("[{0}]" -f $(-not ($IsNotScript))) -f $msglevel
        log ScriptName, $MyInvocation.ScriptName -f $msglevel
        log PSCommandPath, $PSCommandPath -f $msglevel
        log PSScriptRoot, $PSScriptRoot -f $msglevel
        log MyCommand, $MyInvocation.MyCommand
        log Line, $MyInvocation.Line.Trim()
        log ScriptName, $MyInvocation.ScriptName
        log CommandOrigin, $MyInvocation.CommandOrigin
        log CommandRuntime, $MyInvocation.CommandRuntime
        log InvocationName, $MyInvocation.InvocationName
        
        # log MyInvocation-Parameters, $MyInvocation.MyCommand.Parameters.keys -ForegroundColor DarkYellow

        # log $($PSCmdlet | format-list | Out-String)
        # $MyInvocation | Get-Member
        # $MyInvocation | Format-List
        log "MyInvocatio", ($MyInvocation | Format-List | out-string) -f Yellow
    }

}
Set-Alias -Name ScriptInfoBasic -Value Get-ScriptInfoBasic

#################################
##### TEXT - UTILS
#################################

Function Get-TidyFileChars {
    param(
        [Parameter(Mandatory=$true,
            Position=0,
            ValueFromPipeline=$true,
            ValueFromPipelineByPropertyName=$true)]
        [String]$Name
    )
    # $invalidChars = [IO.Path]::GetInvalidFileNameChars() -join ''
    # $re = "[{0}]" -f [RegEx]::Escape($invalidChars)
    $Name = $Name -replace '"', ""
    $re = "[{0}\[\]]" -f [RegEx]::Escape("\.'/\\\(\)_")
    # write-host $re 
    return (($Name -replace $re) -replace "\s+"," ")
}
Set-Alias -Name TidyFileChars -Value Get-TidyFileChars

Function Get-RemoveInvalidFileNameChars {
    param(
    [Parameter(Mandatory=$true,
        Position=0,
        ValueFromPipeline=$true,
        ValueFromPipelineByPropertyName=$true)]
    [String]$Name
    )

  $invalidChars = [IO.Path]::GetInvalidFileNameChars() -join ''
  $re = "[{0}]" -f [RegEx]::Escape($invalidChars)
  return ($Name -replace $re)
}
Set-Alias -Name RemoveInvalidFileNameChars -Value Get-RemoveInvalidFileNameChars

Function Get-Right {
    [CmdletBinding()]
    Param (
        [Parameter(Position=0, Mandatory=$True,HelpMessage="Enter a string of text")]
        [string]$text,
        [Parameter(Mandatory=$True)]
        [Int]$Length
    )
    $startchar = [math]::min($text.length - $Length,$text.length)
    $startchar = [math]::max(0, $startchar)
    $right = $text.SubString($startchar ,[math]::min($text.length, $Length))
    $right
}
Set-Alias -Name Right -Value Get-Right

function Get-ParsedParams {
    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true)]
        [ValidateNotNullOrEmpty()]
        [string]$InputObject 
    )   
    $str = $InputObject 
    $result = @()
    $pattern = '(?<=^| )"[^"]*"|[^ ]+'

    $matchings = [regex]::Matches($str, $pattern)
    $matchings | ForEach-Object { 
        # $_.Value.Trim('"') 
        $result += $_.Value.Trim('"') 
    }
    return $result
}

$ScriptMetadataForUtilBase = {
	[OutputType([PSCustomObject])]
	$o = get-content "$PSScriptRoot\UtilBase.js" -Raw
	$o = ConvertFrom-Json $o
	return $o
}

function Get-PSModuleDataFile {
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory=$true, Position=0, ValueFromPipeline)]
        [string]$Path
    )
    $moduleFolder = ($Path | Get-Item)
    $manifest = ("{0}\{1}.psd1" -f $moduleFolder.FullName, $moduleFolder.Parent.BaseName)
    $powerShellDataFile = $null
    if (test-path $manifest) {
        $powerShellDataFile = Import-PowerShellDataFile $manifest
        # $variablesToExport = $powerShellDataFile.VariablesToExport
    }
    return $powerShellDataFile
}

function Get-PSModuleExports {
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory=$true, Position=0, ValueFromPipeline)]
        [string]$Path
    )
    $df = Get-PSModuleDataFile  $Path
    $ht = @{}
    if ($df) {
        if ($df.FunctionsToExport) {
            $ht.Add("Function", $df.FunctionsToExport)
        }
        if ($df.AliasesToExport) {
            $ht.Add("Alias", $df.AliasesToExport)
        }
        if ($df.CmdletsToExport) {
            $ht.Add("Cmdlet", $df.CmdletsToExport)
        }
        if ($df.VariablesToExport) {
            $ht.Add("Variable", $df.VariablesToExport)
        }
    }
    return $ht
}

