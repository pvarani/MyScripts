# log PSScriptRoot, $PSScriptRoot -f Green

###########################
## Script Variables, Constants & Patterns
###########################

if (!$BatchScriptOp) {
	$BatchScript5OpScript = @(
	    "@echo off"
	    "powershell.exe -noexit -NoProfile -ExecutionPolicy Bypass -File %~dpn0.ps1 %*"
	    "exit /b"
	)
	$BatchScript7OpScript = @(
	    "@echo off"
	    "pwsh -noexit -NoProfile -ExecutionPolicy Bypass -File %~dpn0.ps1 %*"
	    "exit /b"
	)
	Set-Variable -Name BatchScript5Op -Value $BatchScript5OpScript -Option ReadOnly -Scope Global
	Set-Variable -Name BatchScript7Op -Value $BatchScript7OpScript -Option ReadOnly -Scope Global
	if ($PSVersionTable.PSVersion.Major -eq 7) {
		Set-Variable -Name BatchScriptOp  -Value $BatchScript7Op -Option ReadOnly -Scope Global
	}
	else {
		Set-Variable -Name BatchScriptOp  -Value $BatchScript5Op -Option ReadOnly -Scope Global
	}

}

###########################
## Helpers
###########################

function Get-RequestCommit { 
    $_commit = Read-Host "Please enter yes to continue"
    if ($_commit -match "y") {
        write-host $c_ommit -ForegroundColor Yellow
    }
    else {
        exit
    }
}
Set-Alias -Name RequestCommit -Value Get-RequestCommit

function Get-CreateHelpers { 
param(
    [Parameter(Mandatory = $false)]
    [string]$ScriptName,
    [Parameter(Mandatory = $false)]
    [string[]]$Option = "Op",
    [string]$WorkingDirectory,
    [string]$Arguments,
    [string]$Description,
    [string]$ScriptPath
)  
    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen

    # write-host $PSBoundParameters -ForegroundColor Yellow
    
    # ***
    # *** powershell.exe -file ScriptName.ps1
    # *** powershell.exe -file $Scripts\ScriptLib\ScriptName.ps1
    # ***
    
    $all = [System.Collections.Generic.List[Object]]::new()

    # $callStack = Get-PSCallStack | Select-Object -Property ScriptName, FunctionName, Command
    # $tmp = $callStack | format-list | out-string
    # write-host $tmp
    
    $ScriptFile = get-item -Path $ScriptName
    if (!$ScriptFile) {
        $ScriptFile = get-item -Path $MyInvocation.ScriptName
    }
    $ScriptPath = $ScriptFile.DirectoryName
    $ScriptName = $ScriptFile.BaseName

    # if ([string]::IsNullOrEmpty($ScriptName)) { $ScriptName = $(get-item -Path $PSCommandPath).BaseName }
    
    $shortcutBatch = ("{0}\{1}.bat" -f $ScriptPath, $ScriptName)
    # log shortcutBatch, $shortcutBatch

    if (!(Test-Path -Path $shortcutBatch)) {
        Write-Host "Creating default script batch file ... " -NoNewline -ForegroundColor DarkGray
        Set-Content -Path $shortcutBatch -Value $BatchScriptOp
        $All.Add($shortcutBatch)
        Write-Host "done! " -ForegroundColor Gray
    }
    
    # write-host $BatchScriptOp
    [string[]]$Option = [array]$Option
    # log ("{0} {1}" -f $Option.GetType(), $Option.Length) , $Option -f Yellow

    <#
    $callStack = Get-PSCallStack | Select-Object -Property ScriptName, FunctionName, Command
    $tmp = $callStack | format-list | out-string
    write-host $tmp
    
    log ScriptName, $MyInvocation.ScriptName -f Yellow
    log PSCommandPath, $PSCommandPath -f Yellow
    log PSScriptRoot, $PSScriptRoot -f Yellow
    log MyCommand, $MyInvocation.MyCommand
    log Line, $MyInvocation.Line.Trim()
    log ScriptName, $MyInvocation.ScriptName
    log CommandOrigin, $MyInvocation.CommandOrigin
    log CommandRuntime, $MyInvocation.CommandRuntime
    log InvocationName, $MyInvocation.InvocationName
    #>
    $currentDirectory = get-item $(get-location)
    if ([string]::IsNullOrEmpty($WorkingDirectory)) { 
        $WorkingDirectory = $currentDirectory
    }

    $Option | % {
        # $currentOp = $Option[0]
        $currentOp = $_
        $currentOptionLabel = ""
        
        if (($currentOp.StartsWith("-")) -or ($currentOp -eq "")) { ## <- checking if maps to command or needs remap
            # UPDATE TO CHECK IF option IS PART OF GET-COMMAND
            $currentOptionLabel = $currentOp
        }
        elseif (($currentOp -ne "op") -and -not ($currentOp.StartsWith("-"))) { ## <- checking if maps to command or needs remap
            # UPDATE TO CHECK IF option IS PART OF GET-COMMAND
            $currentOptionLabel = "-" + $currentOp
        }
        $shortcutTarget = ("{0}\{1}{2}.lnk" -f $currentDirectory, $ScriptName, $currentOptionLabel)
        # log shortcutTarget, $shortcutTarget -f Cyan
        if ([string]::IsNullOrEmpty($Description)) { 
            $Description = @($ScriptName, $currentOp) -join " "
        }
        $currentArguments = $Arguments
        if ([string]::IsNullOrEmpty($currentArguments)) { 
            $currentArguments = $currentOp
        }
        else { 
            $currentArguments = @($currentOp, $Arguments) -join " "
        }

        $h = @{
            Path = $shortcutTarget
            TargetPath = $shortcutBatch
            WorkingDirectory = $WorkingDirectory
            Arguments = $currentArguments
            Description = $Description
        }
        # $tmp = $h | format-list | out-string
        # log tmp, $tmp

        if (!(Test-Path -Path $shortcutTarget)) {
            $All.Add($shortcutTarget)
            Write-Host "Creating local shortuct ... " -NoNewline -ForegroundColor DarkGray
            $sc = New-Shortcut @h
            Write-Host "done! " -ForegroundColor Gray
        }
    }
    return $All
}
Set-Alias -Name CreateHelpers -Value Get-CreateHelpers

function Get-BatchScriptOpTable { 
param(
    [Parameter(Mandatory=$true, Position=0)]
    [ValidateNotNullOrEmpty()]
    [string]$ScriptName
)  
    $script:scriptop = [io.path]::GetFileNameWithoutExtension($ScriptName)
    # write-host scriptop, $scriptop
    $ht = @{
        "ScriptName" = $ScriptName
    }
    # $scriptop = "CreateWorkfolder"
    $_script_options = @("")
    $cp = Get-CommandProperties $scriptop
    $Parameters = $(Get-Command $scriptop).Parameters.Values | Where-Object { $cp.Contains($_.Name) } | Where-Object { $_.ParameterType.Name -eq "SwitchParameter" }
    if ($Parameters) {
        $Parameters = $Parameters.Name | ForEach-Object { "-$_" }
        $_script_options += $Parameters
    }
    if ($_script_options.length -gt 0) {
        $ht.Add("Option",  ([string[]]$_script_options))
    }
    return $ht
}
Set-Alias -Name BatchScriptOpTable -Value Get-BatchScriptOpTable

###########################
## Utils
###########################

function Get-NothingCmd {
}
Set-Alias -Name NothingCmd -Value Get-NothingCmd

function Get-NothingCmdlet {
    [CmdletBinding()]
    Param()
}
Set-Alias -Name NothingCmdlet -Value Get-NothingCmdlet

function Get-CommonProperties {
    [CmdletBinding()]
    [OutputType([string[]])]
    Param()
    $CommandOnlyCommonProperties = "GetCommonProperties"
    $commonParameters = [string[]](Get-Command $CommandOnlyCommonProperties).Parameters.Keys
    # write-host $commonParameters -ForegroundColor Cyan
    return $commonParameters
}
Set-Alias -Name GetCommonProperties -Value Get-CommonProperties

function Get-CommandProperties {
    [Alias("GetCommandProperties")]
    [CmdletBinding()]
    [OutputType([string[]])]
    Param(
        [Parameter(Mandatory=$false)]
        [ValidateNotNullOrEmpty()]
        [string]$CommandName,
        [switch]$IsMandatory
    )
    $commonParameters = GetCommonProperties
    $Command = Get-Command $CommandName
    $CommandParameters = [string[]]$Command.Parameters.Keys
    $SpecificParameters = [string[]]$CommandParameters | Where-Object { $commonParameters -notcontains $_ }
    if ($SpecificParameters -and $IsMandatory) {
        $SpecificParameters = [string[]]$CommandParameters | Where-Object { $Command.Parameters[$_].Attributes.Mandatory }
    
        $SpecificParameters | % {
            $parameter = $Command.Parameters[$_]
            # write-host $parameter.Attributes.Mandatory -ForegroundColor Green
            # write-host $parameter.Attributes
        }
    }
    return [string[]] $SpecificParameters
}
Set-Alias -Name GetCommandProperties -Value Get-CommandProperties

function Get-EmptyScriptCommand {
    $inits = Get-Alias | where-object -FilterScript { $_.Name -match "^init" }
    write-host $($inits.Name | format-table | out-string)
}
Set-Alias -Name EmptyScriptCommand -Value Get-EmptyScriptCommand

###########################
## InformationAboutScript - Simple
###########################

function Get-InformationAboutScript {
    [CmdletBinding()]
    [OutputType([bool])]
    Param(
        [Parameter(Mandatory=$false, Position=0)]
        [object]$SimpleCommand
    ) 

    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen
    write-host $PSItem -ForegroundColor DarkGreen

    if ($SimpleCommand) {
        $SimpleCmdContext = $SimpleCommand | Format-list | Out-String
        write-host $SimpleCmdContext -ForegroundColor DarkYellow
    }
    else {
        write-host "Empty Call, No SimpleCommand" -ForegroundColor DarkYellow
    }
    # ScriptInfoBasic
    # & $ScriptInfoBasicBlock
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

    }

    $Examine_PSCallStack = {
        $callStack = Get-PSCallStack 
        # write-host $callStack.GetType()
        # write-host $callStack[0].GetType()
        $tmp = $callStack | format-list | out-string
        write-host $tmp
    }
    # & $Examine_PSCallStack

    if ($false) {
        log PSBoundParameters, $PSBoundParameters.Keys -f Cyan
        $PSBoundParameters.Keys | % {
            log ("PSBoundParameter:{0}" -f $_), ("Type:{0}" -f $PSBoundParameters[$_].GetType()), $PSBoundParameters[$_]
            if ($PSBoundParameters[$_].GetType().ToString() -eq "System.Management.Automation.SwitchParameter") {
                # write-host $_, $PSBoundParameters[$_], $PSBoundParameters[$_].GetType()
                # if ($PSBoundParameters[$_]) {
                #     $so = $_
                # }
            }
        }
    }

    if ($false) {
        $searchname = "*Simple"
        $searchname = "Handle*"
        $c = Get-Command -Name $searchname
        write-host $searchname, $c.GetType() -ForegroundColor Yellow
        $c | % { write-host $_ }
    }

    if ($false) {
        $searchname = "*Job"
        $c = Get-alias -Name $searchname
        write-host $searchname, $c.GetType() -ForegroundColor Yellow
        $c | % { write-host $_ }
    }

    if ($false) {
        write-host MyCommand, $MyInvocation.MyCommand -ForegroundColor Yellow
        write-host ScriptName, $MyInvocation.ScriptName -ForegroundColor Yellow
        write-host Line, $MyInvocation.Line -ForegroundColor DarkYellow
        write-host Parameters, $MyInvocation.MyCommand.Parameters.keys -ForegroundColor DarkYellow
        write-host MyCommand, $MyInvocation.MyCommand
    }

    if ($false) {
        $cmdName = 'HandleJobs'
        $p = [string[]]$(GetCommandProperties $cmdName -IsMandatory)
        Write-Host $p.Length 
        Write-Host $p 
    }
    
    if ($false) {
        $name = "Info"
        $name = "Init"
        $name = "InformationAboutScript"
        $name = $MyInvocation.MyCommand
        $name = "JBSSimple"
        $name = "HandleJobs"
        $name = "NothingCmd"
        $c = Get-Command -Name $name
        $s = Get-Command -Name $c -Syntax
        $i = Get-Command -Name $c -ShowCommandInfo
        
        write-host "$name " -NoNewline 
        write-host $c, $c.GetType() -ForegroundColor Yellow
        write-host Syntax, $s
        # write-host ShowCommandInfo, $i
        write-host "$name OutputType:" -NoNewline 
        write-host $c.OutputType -ForegroundColor Yellow
    }

    if ($false) {
        $simpleOption = ("{0}Simple" -f $SimpleCommand.Option )

        $tc = Get-Command $simpleOption
        $result = &"$tc" $SimpleCommand

        Write-Host $tc -ForegroundColor Green
        Write-Host $tc.Parameters.Keys
        Write-Host $tc, $SimpleCommand.Request -ForegroundColor Cyan
    }

    return $false
}
Set-Alias -Name HandleEmptyCall -Value InformationAboutScript
Set-Alias -Name Info -Value InformationAboutScript
Set-Alias -Name InfoSimple -Value InformationAboutScript
Set-Alias -Name DoNothing -Value InformationAboutScript

$ScriptMetadataForUtilLibTools = {
	[OutputType([PSCustomObject])]
	$o = get-content "$PSScriptRoot\UtilLibTools.js" -Raw
	$o = ConvertFrom-Json $o
	return $o
}

