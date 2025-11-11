Add-Type -AssemblyName System.speech

if (!($env:Path.contains("VLC"))) {
    $env:Path += ";C:\Program Files (x86)\VideoLAN\VLC"
}

$SampleVoices = {
    $PromptTTS = New-Object System.Speech.Synthesis.SpeechSynthesizer
    write-host $PromptTTS.State       # System.Speech.Synthesis.SynthesizerState
    write-host $PromptTTS.Voice.Name  # System.Speech.Synthesis.VoiceInfo
    write-host $PromptTTS.Volume      # int
    write-host $PromptTTS.Rate        # int
    
    $PromptTTS.GetInstalledVoices() | % {
        write-host VoiceInfo, $_.VoiceInfo.Name -ForegroundColor Yellow
        $PromptTTS.SelectVoice($_.VoiceInfo.Name)
        $PromptTTS.Speak("testing, testing. 1, 2, 3.")
    }
    $PromptTTS | get-member
    # $PromptTTS.Voice | Format-List
    # $PromptTTS.State | Format-List
}
# $SampleVoices

$ShowInstalledVoices = {
    $synth = New-Object System.Speech.Synthesis.SpeechSynthesizer
    $installedVoices = $synth.GetInstalledVoices()
    $installedVoices | % {
        write-host VoiceInfo, $_.VoiceInfo.Name -ForegroundColor Yellow
    }
    $installedVoices | Select-Object -ExpandProperty VoiceInfo
    <#
    $Sapi = New-Object -ComObject Sapi.spvoice # Define Com Object    
    $Sapi.GetVoices() | ForEach-Object { 
        write-host $_.Id -ForegroundColor Cyan
        # $_
    }
    $Sapi.GetVoices() | Format-List
    #>
}
# & $ShowInstalledVoices

<#
#x-weak
#weak
#medium (default)
#strong
#moderate
#>

$script:speakOpen = @(
'<speak version="1.0" '
'    xmlns:ssml="http://www.w3.org/2001/10/synthesis" '
'    xmlns:mstts="http://www.w3.org/2001/mstts" '
'    xml:lang="en-US">'
'<voice name="en-US-AvaNeural">'
'<mstts:silence  type="Sentenceboundary" value="200ms" />'
'<prosody rate="1">'
)
$script:speakClose = @(
'</prosody>'
'</voice>'
'</speak>'
) 
$script:speakStack = @(
'<p>Normal pitch.</p>'
'<p><prosody pitch="x-high"> High Pitch.</prosody></p>'
'<p>testing</p>'
'<emphasis level="strong">emphasis strong.</emphasis>'
'<emphasis level="moderate"> moderate default.</emphasis>'
'<emphasis level="reduced">emphasis reduced.</emphasis>'
'<emphasis level="none">emphasis none.</emphasis>'
'<p><!-- no child p -->testing</p>'
'<prosody pitch="medium"><p>Block 1</p><p>Block<s>2</s><s>or b</s></p></prosody>'
'<mstts:express-as style="sad" styledegree="2" ><p>testing</p></mstts:express-as>'
'<p>Newtown, PA<say-as interpret-as="telephone">347.788.8659</say-as></p>'
'<p><say-as interpret-as="telephone">347.788.8659</say-as></p>'
'<p>List: 1, 2, 3.</p>'
)
    
function script:Speak { 
    [CmdletBinding()]
    [Alias("SSML")]

    [OutputType([string[]])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("Path")]
        [ValidateNotNullOrEmpty()]
        [string]$SsmlPath,
        [switch]$IsTest,
        [switch]$IsQuiet
    ) 

    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen
    
    $SsmlPath = GetResourcePath $SsmlPath

    if ($IsTest -or ($SsmlPath -eq "test")) {
        $IsTest = $true
    }
    
    $ssmlFilePath = Get-Item $SsmlPath -ErrorAction SilentlyContinue
    if ($IsTest -or (-not ($ssmlFilePath))) {
        $IsTest = $true
    }
    
    $wavCopy = $null
    $mp3Copy = $null
    if (!$IsTest) {
        $wavCopy = ("{0}\{1}.wav" -f $ssmlFilePath.DirectoryName, $ssmlFilePath.Basename)
        write-host $wavCopy
        $mp3Copy = ("{0}\{1}.mp3" -f $ssmlFilePath.DirectoryName, $ssmlFilePath.Basename)
        # $mp3Copy = $mp3Copy -replace " ", "-"
        write-host $mp3Copy
    }

    $PromptTTS = New-Object System.Speech.Synthesis.SpeechSynthesizer
    
    # $PromptTTS.SelectVoice("Microsoft Mark")
    # write-host $PromptTTS.Rate

    $Phrase = @(
        $speakOpen
        $speakStack
        $speakClose
    )

    if (!$IsTest) {
        $Phrase = Get-Content -Path $SsmlPath
    }

    if ($true) {
        $start = 5
        $finish = $Phrase.Length
        if ($finish -gt 15) {
            # $finish = $finish - 4
            $finish = 8  # REALLY SHORT
        }
        $speakStack = $Phrase[$start..$finish]

        $i = $start
        $speakStack | % {
            write-host $i, $_ -ForegroundColor Cyan
            $i++
        }
    }
    
    if ($true) {
        # log State, $PromptTTS.State       # System.Speech.Synthesis.SynthesizerState
        # log Voice-Name, $PromptTTS.Voice.Name  # System.Speech.Synthesis.VoiceInfo
        # log Volume, $PromptTTS.Volume      # int
        # log Rate, $PromptTTS.Rate        # int
        log "Volume & Rate", ("{0}, {1}" -f $PromptTTS.Volume, $PromptTTS.Rate)

        try {
            if ((!$IsTest) -and (-not (Test-Path -LiteralPath $wavCopy))) {
                write-host "saving... " -NoNewline
                $PromptTTS.SetOutputToWaveFile($wavCopy)
                $PromptTTS.SpeakSsml($Phrase)
                write-host "Waiting... " -NoNewline
                [System.GC]::Collect()
                [System.GC]::WaitForPendingFinalizers()
                write-host "Sleeping... " -NoNewline
                Start-Sleep -Seconds 5
                write-host "done!"
            }
            else {
                write-host "skipped saving... " -NoNewline
                if (!$IsQuiet) {
                    $PromptTTS.SpeakSsml($Phrase)
                    write-host "Waiting..." -NoNewline
                    [System.GC]::Collect()
                    [System.GC]::WaitForPendingFinalizers()
                }
                write-host "done!"
            }
            [System.GC]::Collect()
            [System.GC]::WaitForPendingFinalizers()
        } 
        catch {
            write-host "ERROR"
            $_.Exception
            $_.ErrorDetails.Message.message
            $Error.ToString()
        } 
        finally {
            write-host "finalizing. Waiting..." -NoNewline
            [System.GC]::Collect()
            [System.GC]::WaitForPendingFinalizers()
            write-host "dispose!"
            $PromptTTS.Dispose()
        }
    }

    if (!$IsTest) {
        if ((!(Test-Path -Path $mp3Copy)) -and (Test-Path -Path $wavCopy)) {
            # Here -I dummy runs vlc without showing the GUI and vlc://quit closes vlc once the conversion is complete.
    
            $wavInFile = $(get-item $wavCopy).Name
            $mp3OutFile = $(split-path $mp3Copy -Leaf)

            $work = @(
                "-I" 
                "dummy" 
                ('"{0}"' -f $wavInFile)
                ":sout=#transcode{acodec=mp3,ab=192}:std{dst="+ ('"{0}"' -f $mp3OutFile) + ",access=file}" 
                "vlc://quit"
            )
            # SHOWS NO ERRORS ON FAIL
            Start-Process -FilePath "vlc" -ArgumentList $work -NoNewWindow -Wait
            
            $work = $work -join " "
            write-host $work -ForegroundColor Yellow
            $vlcWork = "vlc " + $work
            write-host $vlcWork -ForegroundColor Yellow
            # USE TO SHOW ERRORS ON FAIL
            # cmd.exe /c $vlcWork
        }
    }
    
    # log wavCopy, ("{0}" -f $wavCopy) -f White
    # log mp3Copy, ("{0}" -f $mp3Copy) -f White

    return $wavCopy
}
# speak -SsmlPath "test" -IsTest

function script:SpeakWorkfolder {
    [CmdletBinding()]
    [Alias("Speak-Workfolder")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("SsmlPath")]
        [ValidateNotNullOrEmpty()]
        [string]$Path,
        [switch]$IsTest,
        [switch]$IsQuiet
    )
    
    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen

    $realized = get-item $Path
    if (!$realized.PSIsContainer) {
        $result = $(Speak @PSBoundParameters)
        return $result
    }
    
    $workFolder = $realized.BaseName
    # $workFile = ("{0}\{1}.lnk" -f $realized.FullName, $realized.BaseName)
    # $workFile = ("{0}\{1}.html" -f $realized.FullName, $realized.BaseName)
    $workFile = ("{0}\{1}.ssml" -f $realized.FullName, $realized.BaseName)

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
    # do {
        $parameters.Path = $trg
        log Path, $parameters.Path -f Green
        $trg = Speak @parameters
        log trg1, $trg -f Green
    # } while (!!$trg)

    SetWorkfolder | Out-Null
    return $Resource
}

function script:Invoke-SpeechJob {
    [CmdletBinding()]
    [Alias("SpeakSimple","SSMLSimple")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("SsmlPath")]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path,
        [switch]$IsTest,
        [switch]$IsQuiet
    ) 
    
    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen

    $realizedPaths = $($Path | Get-Resources)   
    $realizedPaths = $($realizedPaths | Get-Item)  

    if (!$realizedPaths) {
        log "ERR!EMPTY-Resource-List!", ("{0}" -f $Path.Length) -f Red
        return $null
    }
    $folders = [object[]]$($realizedPaths | Where-Object { $_.PSIsContainer } )
    $files = [object[]]$($realizedPaths | Where-Object { !($_.PSIsContainer) } )
    
    if ($true) {
        $flags = "" # $($SimpleCommand.Flags -join "`n")
        $flags = ConvertFrom-StringData -StringData $flags
        foreach($key in $($flags.keys)) {
            if ($flags[$key] -eq $True) {
                $flags[$key] = $True
            }
            elseif ($flags[$key] -eq $False) {
                $flags[$key] = $False
            }
        }
        # write-host $flags.Length, $($flags | format-table | Out-String)
        
        $all = [System.Collections.Generic.List[Object]]::new()

        $folders | % {
        # $SimpleCommand.RealizedPaths() | % {
            $pth = $_.fullname  ## $SimpleCommand.RealizedPaths()[0].fullname
            # $pth = [regex]::Escape($pth)
            $h = [hashtable]$flags.Clone()
            $h.Path = $pth
            ## COMMAND-WORKFOLDER
            $result = $(SpeakWorkfolder @h)
            # $tc = Get-Command "SpeakWorkfolder"
            # $result = &"$tc" @p
            $all.Add($result)
        }
        
        return $all
    }

}

Set-Alias -Name SpeechJob -Value Invoke-SpeechJob -Scope script
