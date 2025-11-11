# if (!($env:Path.contains("Pandoc"))) {
#     $env:Path += ";$env:ProgramFiles\Pandoc"
# }
# Set-Alias Pandoc "$env:ProgramFiles\Pandoc\pandoc.exe"

<#
pandoc.exe [OPTIONS] [FILES]
  -f FORMAT, -r FORMAT  --from=FORMAT, --read=FORMAT                          
  -t FORMAT, -w FORMAT  --to=FORMAT, --write=FORMAT                           
  -o FILE               --output=FILE                                         
                        --data-dir=DIRECTORY                                  
  -M KEY[:VALUE]        --metadata=KEY[:VALUE]                                
                        --metadata-file=FILE                                  
  -d FILE               --defaults=FILE                                       
                        --file-scope[=true|false]                             
                        --sandbox[=true|false]                                
  -s[true|false]        --standalone[=true|false]                             
                        --template=FILE                                       
  -V KEY[:VALUE]        --variable=KEY[:VALUE]                                
                        --wrap=auto|none|preserve                             
                        --ascii[=true|false]                                  
                        --toc[=true|false], --table-of-contents[=true|false]  
                        --toc-depth=NUMBER                                    
                        --lof[=true|false], --list-of-figures[=true|false]    
                        --lot[=true|false], --list-of-tables[=true|false]     
  -N[true|false]        --number-sections[=true|false]                        
                        --number-offset=NUMBERS                               
                        --top-level-division=section|chapter|part             
                        --extract-media=PATH                                  
                        --resource-path=SEARCHPATH                            
  -H FILE               --include-in-header=FILE                              
  -B FILE               --include-before-body=FILE                            
  -A FILE               --include-after-body=FILE                             
                        --no-highlight                                        
                        --highlight-style=STYLE|FILE                          
                        --syntax-definition=FILE                              
                        --dpi=NUMBER                                          
                        --eol=crlf|lf|native                                  
                        --columns=NUMBER                                      
  -p[true|false]        --preserve-tabs[=true|false]                          
                        --tab-stop=NUMBER                                     
                        --pdf-engine=PROGRAM                                  
                        --pdf-engine-opt=STRING                               
                        --reference-doc=FILE                                  
                        --self-contained[=true|false]                         
                        --embed-resources[=true|false]                        
                        --link-images[=true|false]                            
                        --request-header=NAME:VALUE                           
                        --no-check-certificate[=true|false]                   
                        --abbreviations=FILE                                  
                        --indented-code-classes=STRING                        
                        --default-image-extension=extension                   
  -F PROGRAM            --filter=PROGRAM                                      
  -L SCRIPTPATH         --lua-filter=SCRIPTPATH                               
                        --shift-heading-level-by=NUMBER                       
                        --base-header-level=NUMBER                            
                        --track-changes=accept|reject|all                     
                        --strip-comments[=true|false]                         
                        --reference-links[=true|false]                        
                        --reference-location=block|section|document           
                        --figure-caption-position=above|below                 
                        --table-caption-position=above|below                  
                        --markdown-headings=setext|atx                        
                        --list-tables[=true|false]                            
                        --listings[=true|false]                               
  -i[true|false]        --incremental[=true|false]                            
                        --slide-level=NUMBER                                  
                        --section-divs[=true|false]                           
                        --html-q-tags[=true|false]                            
                        --email-obfuscation=none|javascript|references        
                        --id-prefix=STRING                                    
  -T STRING             --title-prefix=STRING                                 
  -c URL                --css=URL                                             
                        --epub-subdirectory=DIRNAME                           
                        --epub-cover-image=FILE                               
                        --epub-title-page[=true|false]                        
                        --epub-metadata=FILE                                  
                        --epub-embed-font=FILE                                
                        --split-level=NUMBER                                  
                        --chunk-template=PATHTEMPLATE                         
                        --epub-chapter-level=NUMBER                           
                        --ipynb-output=all|none|best                          
  -C                    --citeproc                                            
                        --bibliography=FILE                                   
                        --csl=FILE                                            
                        --citation-abbreviations=FILE                         
                        --natbib                                              
                        --biblatex                                            
                        --mathml                                              
                        --webtex[=URL]                                        
                        --mathjax[=URL]                                       
                        --katex[=URL]                                         
                        --gladtex                                             
                        --trace[=true|false]                                  
                        --dump-args[=true|false]                              
                        --ignore-args[=true|false]                            
                        --verbose                                             
                        --quiet                                               
                        --fail-if-warnings[=true|false]                       
                        --log=FILE                                            
                        --bash-completion                                     
                        --list-input-formats                                  
                        --list-output-formats                                 
                        --list-extensions[=FORMAT]                            
                        --list-highlight-languages                            
                        --list-highlight-styles                               
  -D FORMAT             --print-default-template=FORMAT                       
                        --print-default-data-file=FILE                        
                        --print-highlight-style=STYLE|FILE                    
  -v                    --version                                             
  -h                    --help                                            
#>

Set-Variable -Name TestCaseSampleVariable -Value "TestSampleVariable"

$PandocFromLabels = @{ 
    'htm'  = 'html'
    'html' = 'html'
    'xhtml' = 'html'
    'xml' = 'html'
    'docx' = 'docx'
    'md'   = 'gfm'
    'gfm'   = 'gfm'
    'ast'  = 'json'
    'json'  = 'json'
}
# DEFAULT OUTPUT IS GFM
$PandocToNext = @{ 
    'docx' = 'gfm'
    'gfm'  = 'json'
    'json'  = 'html'
    'html'  = 'gfm'
}    

function script:Invoke-PandocProcess {
    [CmdletBinding()]
    [Alias("PandocProcess")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Arguments
    )
    write-host ($Arguments | ft | Out-String) -f Yellow
    $processCall = "Pandoc.exe"
    # # Start-Process -FilePath $processCall -ArgumentList $processArgs  -Wait
    # Start-Process -FilePath $processCall -ArgumentList $processArgs -NoNewWindow -Wait
    if ($true) {
        $process = Start-Process -FilePath $processCall -ArgumentList $Arguments -PassThru
        Wait-Process -Id $process.Id
        $process.WaitForExit()
    }
    else {
        $cmdlinecall = "Pandoc.exe " + $($Arguments -join " ")
        write-Host $cmdlinecall -ForegroundColor Cyan
        cmd.exe /c "$cmdlinecall"

        # Set-Alias Pandoc "$env:ProgramFiles\Pandoc\pandoc.exe"
        # Pandoc $($Arguments -join " ")
    }
    return $null

    $workPaths = @()
    $workPaths += ("--output={0}" -f $OutFileName)
    $workPaths += ("`"{0}`"" -f $Path)

    $work = @()
    $work += $Options
    $work += $workPaths
    
    # write-host ($Options | format-list | out-string) -f Yellow
    # write-host ($workPaths | format-list | out-string) -f Green

    if ($true) {
        $processCall = "Pandoc.exe"
        # # Start-Process -FilePath $processCall -ArgumentList $processArgs  -Wait
        # Start-Process -FilePath $processCall -ArgumentList $processArgs -NoNewWindow -Wait
        if ($true) {
            $process = Start-Process -FilePath $processCall -ArgumentList $work -PassThru
            Wait-Process -Id $process.Id
            $process.WaitForExit()
        }
        else {
            # $PSBoundParameters.keys | % { write-host $_, $PSBoundParameters[$_] -f Cyan }
            # $work | % { write-host $_ }
        }
    }
    else {
        $PowershellArgs = @(
            "-file"
            "$Scripts\Simple\SimpleDisplay.ps1"
            "some text"
        )
        $PowershellArgs = @(
            "-file"
            "$Scripts\Simple\SimpleDisplay.ps1"
        )
        $PowershellArgs += $work
        $powershellCall = "powershell"

        # $process = Start-Process -FilePath "path\to\your\executable.exe" -PassThru
        $process = Start-Process -FilePath $powershellCall -ArgumentList $PowershellArgs -PassThru
        Wait-Process -Id $process.Id
        $process.WaitForExit()
        
        # Start-Process -FilePath $powershellCall -ArgumentList $PowershellArgs  -Wait

        <#
        $job = Start-Job {
            Start-Process -FilePath $powershellCall -ArgumentList $PowershellArgs  -Wait
        }
        # Start-Process -FilePath $powershellCall -ArgumentList $PowershellArgs -NoNewWindow -Wait

        # $job = Start-Job { Start-Process "notepad" -Wait }
        Wait-Job $job
        Receive-Job $job 
    
        # $cmdlinecall = "Pandoc.exe " + $($work -join " ")
        # write-Host $cmdlinecall -ForegroundColor Cyan
        # # cmd.exe /c $tmp
        #>
    }

    return $outfileFullPath 
}

function script:Get-PandocConvertFilePath {
<#
.SYNOPSIS
PandocConvert

.DESCRIPTION
PandocConvert

.PARAMETER PATH
PATH

.PARAMETER From
From

.INPUTS
None. You can't pipe objects to 

.OUTPUTS
System.String. Add-Extension returns a string with the extension or file name.

.EXAMPLE
PS> Add-Extension -Name "File"
File.txt

.EXAMPLE
PS> Add-Extension -Name "File" -Extension "doc"
File.doc

.EXAMPLE
PS> Add-Extension "File" "doc"
File.doc

.LINK
http://www.fabrikam.com/extension.html

.LINK
PandocConvert
#>
    [CmdletBinding()]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string]$Path,
        [Parameter(Mandatory=$true, Position=1)]
        [ValidateNotNullOrEmpty()]
        [string]$OutFileName,
        [Parameter(Mandatory=$true, Position=2)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Options
    )
    $workPaths = @()
    $workPaths += ("--output={0}" -f $OutFileName)
    $workPaths += ("`"{0}`"" -f $Path)

    $work = @()
    $work += $Options
    $work += $workPaths
    
    # write-host ($Options | format-list | out-string) -f Yellow
    # write-host ($workPaths | format-list | out-string) -f Green

    if ($true) {
        $processCall = "Pandoc.exe"
        # # Start-Process -FilePath $processCall -ArgumentList $processArgs  -Wait
        # Start-Process -FilePath $processCall -ArgumentList $processArgs -NoNewWindow -Wait
        if ($true) {
            $process = Start-Process -FilePath $processCall -ArgumentList $work -PassThru
            Wait-Process -Id $process.Id
            $process.WaitForExit()
        }
        else {
            # $PSBoundParameters.keys | % { write-host $_, $PSBoundParameters[$_] -f Cyan }
            # $work | % { write-host $_ }
        }
    }
    else {
        $PowershellArgs = @(
            "-file"
            "$Scripts\Simple\SimpleDisplay.ps1"
            "some text"
        )
        $PowershellArgs = @(
            "-file"
            "$Scripts\Simple\SimpleDisplay.ps1"
        )
        $PowershellArgs += $work
        $powershellCall = "powershell"

        # $process = Start-Process -FilePath "path\to\your\executable.exe" -PassThru
        $process = Start-Process -FilePath $powershellCall -ArgumentList $PowershellArgs -PassThru
        Wait-Process -Id $process.Id
        $process.WaitForExit()
        
        # Start-Process -FilePath $powershellCall -ArgumentList $PowershellArgs  -Wait

        <#
        $job = Start-Job {
            Start-Process -FilePath $powershellCall -ArgumentList $PowershellArgs  -Wait
        }
        # Start-Process -FilePath $powershellCall -ArgumentList $PowershellArgs -NoNewWindow -Wait

        # $job = Start-Job { Start-Process "notepad" -Wait }
        Wait-Job $job
        Receive-Job $job 
    
        # $cmdlinecall = "Pandoc.exe " + $($work -join " ")
        # write-Host $cmdlinecall -ForegroundColor Cyan
        # # cmd.exe /c $tmp
        #>
    }

    return $outfileFullPath 
}

function script:Get-PandocConvertFileJob {
<#
.SYNOPSIS
PandocConvert

.DESCRIPTION
PandocConvert

.PARAMETER PATH
PATH

.PARAMETER From
From

.INPUTS
None. You can't pipe objects to 

.OUTPUTS
System.String. Add-Extension returns a string with the extension or file name.

.EXAMPLE
PS> Add-Extension -Name "File"
File.txt

.EXAMPLE
PS> Add-Extension -Name "File" -Extension "doc"
File.doc

.EXAMPLE
PS> Add-Extension "File" "doc"
File.doc

.LINK
http://www.fabrikam.com/extension.html

.LINK
PandocConvert
#>
    [CmdletBinding()]
    [Alias("GetPandocConvertFileJob")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path,
        [Alias("f")]
        [string]$From,
        [Alias("t")]
        [string]$To,
        [Alias("s")]
        [switch]$Standalone,
        [switch]$KeepOriginalName,
        [Alias("YAML")]
        [switch]$DataFile
    ) 
    # write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen

    # $PSBoundParameters.keys | % { write-host $_, $PSBoundParameters[$_] -f Cyan }

    $ResourcePaths = [string[]]($Path | GetResources)
    if (!$ResourcePaths) {
        return $null
    }

    $ResourceItems = $ResourcePaths | Get-Item
    if (!$ResourceItems) {
        return $null
    }

    $IsContainers = [bool[]](($ResourceItems | Group-Object PSIsContainer).Values)
    $IsContainers = ($IsContainers[0] -or $IsContainers[-1])
    if ($IsContainers) {
        log Error, "Container not supported yet" -f Red
        return $null
    }

    $Extensions = [string[]]($ResourceItems | Group-Object Extension).Values
    if ($Extensions.Count -ne 1) {
        log Error, "Mixed Extensions not supported yet" -f Red
        return $null
    }
    $resourceItemExtension = $Extensions.Substring(1)
    
    $ResourceItem = $ResourceItems[0]

    if ($resourceItemExtension -eq "yaml") {
        $work = ("--defaults=`"{0}`"" -f $ResourceItem.FullName) #TODO
        $result = PandocProcess $work
        return $ResourceItem.FullName #TODO
    }

    $workOptions = @()
    $workJobHash = @{}

    $fromFormat = if (!$From) { $resourceItemExtension } else { $From }
    $fromFlag = $PandocFromLabels.Get_Item($fromFormat)
    if ($fromFormat -eq "docx") {
        # NOT REALLY GOOD FOR DOC->MD, MAYBE HTML
        # $fromFlag += "+styles"
    }
    if (!$fromFlag) {
        Write-Error "Warning", "No viable From-Flag, leave to intepretation"
    }
    else {
        $workOptions += ("--from={0}" -f $fromFlag)
        $workJobHash["from"] = ("{0}" -f $fromFlag)
    }
        
    <# PandocToNext Flow
        'docx'  => 'gfm'
        'gfm'   => 'html'
        'html'  => 'gfm'
    #>
    $toFormat = $PandocToNext.Get_Item($fromFlag)
    $outExt = $toFormat

    $IsManualFlow = (!!$To)
    if ($To) {
        $outExt = $To
        $toFormat = $To
    }
    if ($outExt -eq "gfm") {
        $outExt = "md"
    }
    if (!$toFormat) {
        $toFormat = "gfm"
        $outExt = "md"
    }
    $workOptions += ("--to={0}" -f $toFormat)
    $workJobHash["to"] = ("{0}" -f $toFormat)

    # 'html'  = 'gfm' CIRCULAR LOGIC HANDLED BELOW ($IsEndOfFlow -and (!!$outfileFullPath))
    $IsEndOfFlow =  (!$IsManualFlow -and ($fromFormat -eq "html") -and ($outExt -eq "md")) 
    if ($false) {
        log IsEndOfFlow, $IsEndOfFlow -f Magenta
        log IsManualFlow, $IsManualFlow
        log fromFormat, $fromFormat
        log fromFlag, $fromFlag
        log toFormat, $toFormat
        log outExt, $outExt
    }

    if ($outExt -eq "html") {
        $workOptions += @(
            "--extract-media"
            "./media"
        )
        $workJobHash["extract-media"] = [string[]]@("./media")
    }

    $standaloneFlag = if (!$Standalone) { $false } else { $true }
    $workOptions += ("--standalone={0}" -f $standaloneFlag)
    
    $standaloneFlagStr = if (!$Standalone) { $false } else { $true }
    $workJobHash["standalone"] = $standaloneFlagStr

    $workOptions += @(
        "--eol=crlf"
        "--wrap=preserve"
    )
    $workJobHash["eol"] = ("{0}" -f "crlf")
    $workJobHash["wrap"] = ("{0}" -f "preserve")

    # write-host (ConvertTo-Yaml -Data $workJobHash -KeepArray | Out-String) -f Magenta
    
    $fileBaseName = if ($KeepOriginalName) { $ResourceItem.BaseName } else { $(GetFileWorkName -path $ResourceItem.BaseName) }
    
    $outBaseName = ("{0}.{1}" -f $fileBaseName, $outExt)
    $outfileFullPath = GetResourcePath $outBaseName
    $outFileName = ("`"{0}`"" -f $outBaseName)
    
    # write-host ($workOptions | format-list | out-string) -f Yellow

    $work = @()
    $work += $workOptions
    $work += ("--output={0}" -f $outFileName)
    
    # $workJobHash["output"] = $outFileName # NOT PANDOC USABLE FOR YAML
    $workJobHash["output-file"] = $outBaseName # PANDOC USABLE FOR YAML
    $workJobHash["input-file"] = [string[]]@($ResourceItem.FullName) # PANDOC ISSUES
    	
    Write-Host ($workJobHash | ft | Out-String)
    
    # $workYaml = ConvertTo-Yaml -Data $workJobHash   | Out-String
    # Write-Host $workYaml -f Yellow
    ConvertTo-Yaml -Data $workJobHash -OutFile ("{0}\{1}.yaml" -f (Get-Location), $outBaseName) -Force
    
    if ($IsEndOfFlow -and (!!$outfileFullPath)) { 
        # USING INFERED, BUT PATH ALREADY EXISTS
        # gfm -> html -> gfm
        # WORK ON RETURNS, SYNCE WITH OTHER EXITS
        # log Resource, $Resource -f Magenta
        log Output-Exists-Stop, $outfileFullPath -f Magenta
        # log outFileName, $outFileName
        # log outBaseName, $outBaseName
        return $null
    }
    
    $result = Get-PandocConvertFilePath -Path $ResourceItem.FullName -OutFileName $OutFileName -Options $workOptions
    
    if (!!$outfileFullPath) {
        ## TODO: CREATE BACKUP\OVERWRITE ROUTINE
        $f = Get-ChildItem -Path $(get-location) -Filter $("{0}*.{1}" -f $fileBaseName, $outExt)
        $f | % {
            write-Host $_ -ForegroundColor Magenta
        }
    }
    if (!$outfileFullPath) {
        $outfileFullPath = ("{0}\{1}" -f $(Get-Location), $outBaseName)
    }    
    return $outfileFullPath 

    # pandoc [OPTIONS] [FILES]
    #LAST ADD - TODO: work on collection of input
    # $inputFiles = ("`"{0}`"" -f $ResourceItem.FullName)
    # $work += $inputFiles
    # write-host $($work -join " ")

    # write-host ($work | format-list | out-string) -f Yellow

    # return $outfileFullPath 
}

function script:ConvertWorkfolder {
    [CmdletBinding()]
    [Alias("PandocWorkfolder", "PandocConvertWorkfolder")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("Resource")]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path,
        [Alias("f")]
        [string]$From,
        [Alias("t")]
        [string]$To,
        [Alias("s")]
        [switch]$Standalone,
        [switch]$KeepOriginalName,
        [Alias("YAML")]
        [switch]$DataFile
    ) 
    
    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen
    
    $realized = get-item $Path
    if (!$realized.PSIsContainer) {
        $result = $(convert @PSBoundParameters)
        return $result
    }

    $workFolder = $realized.BaseName
    $workFile = ("{0}\{1}.lnk" -f $realized.FullName, $realized.BaseName)

    $parameters = [hashtable] $PSBoundParameters
    $parameters.Path = $workFile

    <#
    log parameters, $parameters.Keys -f Cyan
    $parameters.Keys | % {
        log ("parameters:{0},Type:{1}" -f $_, $parameters[$_].GetType()), $parameters[$_]
        # if ($parameters[$_].GetType().ToString() -eq "System.Management.Automation.SwitchParameter") { }
    }
    #>
    
    SetWorkfolder $workFolder | Out-Null
    # log Space, ("{0}" -f $(Get-Location)) -f Cyan

    $trg = $workFile
    do {
        $parameters.Path = $trg
        # log Resource, $parameters.Path -f Red

        # $trg = PandocConvert @parameters
        $trg = GetPandocConvertFileJob @parameters

        # log "converted", $trg -f Green
    } while (!!$trg)

    SetWorkfolder | Out-Null
    return $Resource
}

function Invoke-Convert {
    [CmdletBinding()]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("Resource")]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path,
        [Alias("f")]
        [string]$From,
        [Alias("t")]
        [string]$To,
        [Alias("s")]
        [switch]$Standalone,
        [switch]$NotStandalone,
        [switch]$KeepOriginalName,
        [Alias("YAML")]
        [switch]$DataFile
    ) 
    
    # write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen
    
    # $ResourcePath = GetResourcePath $Path
    # $ResourceItem = $ResourcePath | get-item
    $ResourcePaths = [string[]]($Path | GetResources)
    if (!$ResourcePaths) {
        return $null
    }

    $ResourceItems = $ResourcePaths | Get-Item
    if (!$ResourceItems) {
        return $null
    }

    $IsContainers = [bool[]](($ResourceItems | Group-Object PSIsContainer).Values)
    $IsContainers = ($IsContainers[0] -or $IsContainers[-1])

    
    $parameters = [hashtable] $PSBoundParameters
    if ($parameters.NotStandalone -and $parameters.Contains("Standalone")) {
        $parameters.Remove("Standalone") | out-null
    }
    else {
        $parameters.Standalone = $true
    }
    $parameters.Remove("NotStandalone") | out-null
    
    # $parameters.Path = $workFile

    if ($IsContainers) {
        $result = ConvertWorkfolder @parameters
        return $result 
    }
    else {
        # $result = PandocConvert @PSBoundParameters
        $result = GetPandocConvertFileJob @parameters
        return $result 
    }
}
Set-Alias -Name Convert -Value Invoke-Convert
Set-Alias -Name ConvertFile -Value Invoke-Convert

function Invoke-ConvertJob {
    [CmdletBinding()]
    Param(
        [Parameter(Position=0, ValueFromRemainingArguments=$true)]
        [string[]]$Path
    )
    # $PSBoundParameters | ft

    $realizedPaths = $($Path | Get-Resources)   
    $realizedPaths = $($realizedPaths | Get-Item)  

    if (!$realizedPaths) {
        log "ERR!EMPTY-Resource-List!", ("{0}" -f $Path.Length) -f Red
        return $null
    }
    $folders = [object[]]$($realizedPaths | Where-Object { $_.PSIsContainer } )
    $files = [object[]]$($realizedPaths | Where-Object { !($_.PSIsContainer) } )
    
    # $flags = ([hashtable]$PSBoundParameters).Clone()
    # $flags.remove("Path")

    $result = Convert @PSBoundParameters
    log result, $result -f Cyan
}

Set-Alias -Name ConvertJob -Value Invoke-ConvertJob -Scope script
