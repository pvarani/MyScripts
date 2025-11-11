Add-Type -AssemblyName System.speech

if (!($env:Path.contains("VLC"))) {
    $env:Path += ";C:\Program Files (x86)\VideoLAN\VLC"
}

$PromptTTS = New-Object System.Speech.Synthesis.SpeechSynthesizer
$PromptTTS.SelectVoice("Microsoft Mark")

write-host $PromptTTS.Rate

# $PromptTTS.Rate = 1
# $PromptTTS.Dispose()
# exit

$ssmlFile = "peter-speak.xml"
$ssmlFile = "peter-clean-speak.xml"
$speakAsOutput = "$Scripts\SimpleTransformTest\domain-architect-clean-speak.xml"
$speakAsOutput = "$Scripts\SimpleTransformTest\domain-architect\domain-architect-clean-speak.xml"

$ssmlFile = $speakAsOutput

$ssmlFilePath = Get-Item $ssmlFile 
$wavCopy = $ssmlFilePath.DirectoryName + '\' + $ssmlFilePath.Basename + ".wav"
write-host $wavCopy
$mp3Copy = $ssmlFilePath.DirectoryName + '\' + $ssmlFilePath.Basename + ".mp3"
# $mp3Copy = $mp3Copy -replace " ", "-"
write-host $mp3Copy

$Phrase = Get-Content -Path $ssmlFile

set-location $ssmlFilePath.DirectoryName

if ((Test-Path -Path $mp3Copy) -and (Test-Path -Path $wavCopy)) {
    write-host "Remove..."
    Remove-Item -Path $wavCopy
    write-host "Wait..."
    [System.GC]::Collect()
    [System.GC]::WaitForPendingFinalizers()
    exit
}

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
    $work = $work -join " "
    # SHOWS NO ERRORS ON FAIL
    Start-Process -FilePath "vlc" -ArgumentList $work -NoNewWindow -Wait

    write-host $work -ForegroundColor Yellow
    $vlcWork = "vlc " + $work
    write-host $vlcWork -ForegroundColor Yellow
    # USE TO SHOW ERRORS ON FAIL
    # cmd.exe /c $vlcWork

}

if (!(Test-Path -Path $wavCopy)) {
    try{
        write-host "save..."
        $PromptTTS.SetOutputToWaveFile($wavCopy)
        write-host "Wait..."
        [System.GC]::Collect()
        [System.GC]::WaitForPendingFinalizers()
        write-host "Sleep..."
        Start-Sleep -Seconds 5
        $PromptTTS.SpeakSsml($Phrase)
        write-host "Wait..."
        [System.GC]::Collect()
        [System.GC]::WaitForPendingFinalizers()
    } catch {
        write-host "ERROR"
        $Error.ToString()
    } finally{
        write-host "finally"
        write-host "Wait..."
        [System.GC]::Collect()
        [System.GC]::WaitForPendingFinalizers()
        write-host "dispose"
        $PromptTTS.Dispose()
    }
}
exit


$speakStack = @()
$md = Get-Content -Path "Peter~~~.md"
$md | % {
$tmp = $_

if ($true) {
[regex]$pattern = "\x3c"
$replc1 = '<mark name="'
$replc2 = ""
$tmp = $pattern.replace($tmp, $replc1) 
# $tmp = $pattern.replace($tmp, $replc2, 1) 

[regex]$pattern = "\x3e"
$replc1 = '" />'
$replc2 = ""
$tmp = $pattern.replace($tmp, $replc1) 
# $tmp = $pattern.replace($tmp, $replc2, 1) 
}

[regex]$pattern = "\s*\x26\s*"
$replc1 = " and "
$replc2 = ""
$tmp = $pattern.replace($tmp, $replc1, 1) 
# $tmp = $pattern.replace($tmp, $replc2, 1) 


[regex]$pattern = "\*+"
$replc1 = "<s>"
$replc2 = "</s>"
$tmp = $pattern.replace($tmp, $replc1, 1) 
$tmp = $pattern.replace($tmp, $replc2, 1) 


[regex]$pattern = "^[\s#]+"
$replc1 = ""
$replc2 = ""
$tmp = $pattern.replace($tmp, $replc1, 1) 
# $tmp = $pattern.replace($tmp, $replc2, 1) 


[regex]$pattern = "^[\s-]+"
if($tmp -match $pattern) {
    $replc1 = ""
    $replc2 = ""
    $tmp = $pattern.replace($tmp, $replc1, 1) 
    # $tmp = $pattern.replace($tmp, $replc2, 1) 
    $tmp = '<prosody rate="+20%">' + $tmp + '</prosody>'
}

[regex]$pattern = "\s*\x5c\x7c\s*"
$replc1 = ", "
$replc2 = ""
$tmp = $pattern.replace($tmp, $replc1) 
# $tmp = $pattern.replace($tmp, $replc2, 1) 


write-host $tmp

$speakStack += $tmp
}



$synth = New-Object System.Speech.Synthesis.SpeechSynthesizer
$installedVoices = $synth.GetInstalledVoices()
$installedVoices | % {
    write-host $_.VoiceInfo.Name
}
$synth.GetInstalledVoices() | Select-Object -ExpandProperty VoiceInfo


$Sapi = New-Object -ComObject Sapi.spvoice # Define Com Object    
$Sapi.GetVoices() | ForEach-Object { 
    $_.Id 
    $_.Name
    write-host $_
} # List available voices

$Sapi.GetVoices() | format-list


$PromptTTS.rate
write-host $PromptTTS.voice -ForegroundColor Yellow
write-host $PromptTTS.voice.Name -ForegroundColor Yellow
# $PromptTTS | get-member
# $PromptTTS.Speak("As one of the world")

$speakOpen = @(
'<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xmlns:mstts="http://www.w3.org/2001/mstts" xml:lang="en-US">'
'<voice name="en-US-AvaNeural">'
'<mstts:silence  type="Sentenceboundary" value="200ms"/>'
)

$speakClose = @(
'</voice>'
'</speak>'
)
#'<mark name="'
$speakStack4 = @(
'<p>'
'<!-- <s><emphasis level="strong">Enterprise Architect</emphasis></s> -->'
'<prosody volume="0" duration="1ms" >'
'<s><emphasis level="strong">Enterprise Architect</emphasis></s>'
'<!-- '
'<s><emphasis level="strong">Domain Architect | Business Architect | Solution Architect</emphasis></s>'
'<s><emphasis level="strong">Deliver World-Class Architecture to Align Business Vision and Strategy with IT Delivery</emphasis></s>'
'<s>Recognized as a versatile leader and trusted partner among customers, peers, and stakeholders, providing situational leadership and strategic architecture guidance that is widely adopted and valued by both business and IT partners to achieve organizational goals. Enable stronger decision making through work with business leaders in eliciting requirements and refining scope, reducing complexity, and future-proofing end-to-end solutions. Experienced in supporting large portfolios with complex multiyear programs and developing solutions within tight time frames and challenging environments. Skilled in leveraging automation and AI to provide data-driven insights. Strategic thinker with "big-four" consulting experience and capability-based mindset, guiding enterprise transformation.</s>'
' -->'
'<s><emphasis level="strong">short text 1</emphasis></s>'
'</prosody>'
'<s><emphasis level="strong">short text 2</emphasis></s>'
'</p>'
)

$speakStack2 = @(
'<s>Peter ~~~</s>'
'<s><sub alias="address and phone">Fig Newtown, PA [123.456.7890](tel:123.456.7890)</sub></s>'
'<s>AI</s>

<s><sub alias="trudat"> your text </sub>Data Analytics</s>

<s>Professional Experience</s>'
'<s>Enterprise Architect</s>'
)

$speakStack3 = $speakStack[10..20]
$speakStack3 = $speakStack[21..25]
$speakStack3 = $speakStack[26..40]
$speakStack3 = $speakStack[41..44]
$speakStack3 = $speakStack[45..46]
$speakStack3 = $speakStack[41..47]
$speakStack3 = $speakStack[48..49]

$speakStack3 = $speakStack
$speakStack3 = $speakStack[7..$($speakStack.Length-10)]


$start = 7
$finish = 60
$start = 10
$finish = 13
$speakStack3 = $speakStack[$start..$finish]
$speakStack3 = $speakStack4
# $speakStack3 = $speakStack2

$i = $start
$speakStack3 | % {
    write-host $i, $_ -ForegroundColor Cyan
    $i++
}


$Phrase = @(
    $speakOpen
    $speakStack3
    $speakClose
)

$Phrase5 = '
<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xmlns:mstts="http://www.w3.org/2001/mstts" xml:lang="en-US">
<voice name="en-US-AvaNeural">
<mstts:silence  type="Sentenceboundary" value="200ms"/>
# **Enterprise Architect**

**Domain Architect \| Business Architect \| Solution Architect**

**Deliver World-Class Architecture to Align Business Vision and Strategy with IT Delivery**

Recognized as a versatile leader and trusted partner among customers, peers, and stakeholders, providing situational leadership and strategic architecture guidance that is widely adopted and valued by both business and IT partners to achieve organizational goals. Enable stronger decision making through work with business leaders in eliciting requirements and refining scope, reducing complexity, and future-proofing end-to-end solutions. Experienced in supporting large portfolios with complex multiyear programs and developing solutions within tight time frames and challenging environments. Skilled in leveraging automation and AI to provide data-driven insights. Strategic thinker with "big-four" consulting experience and capability-based mindset, guiding enterprise transformation.
</voice>
</speak>
'

$Phrase4 = '
<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xmlns:mstts="http://www.w3.org/2001/mstts" xml:lang="en-US">
<voice name="en-US-AvaNeural">
<mstts:silence  type="Sentenceboundary" value="200ms"/>
tomato
<phoneme alphabet="ipa" ph="tə.ˈmeɪ.toʊ"> tomato </phoneme>
<phoneme alphabet="ipa" ph="təmeɪˈtoʊ"> tomato </phoneme>
en-US
<phoneme alphabet="sapi" ph="iy eh n y uw eh s"> en-US </phoneme>

<p>Domain Architect, Business Architect, Solution Architect</p>
<emphasis>Domain Architect, Business Architect, Solution Architect</emphasis>
<mstts:express-as style="cheerful" styledegree="2" />
<emphasis>Domain Architect</emphasis>
<emphasis level="strong">Business Architect, Solution Architect</emphasis>

<mstts:express-as style="sad" styledegree="2" >
<p><s>Deliver World-Class Architecture to Align Business Vision and Strategy with IT Delivery</s></p>
<p>Recognized as a versatile leader and trusted partner among customers, peers, and stakeholders, providing situational leadership and strategic architecture guidance that is widely adopted and valued by both business and IT partners to achieve organizational goals. Enable stronger decision making through work with business leaders in eliciting requirements and refining scope, reducing complexity, and future-proofing end-to-end solutions. Experienced in supporting large portfolios with complex multiyear programs and developing solutions within tight time frames and challenging environments. Skilled in leveraging automation and AI to provide data-driven insights. Strategic thinker with "big-four" consulting experience and capability-based mindset, guiding enterprise transformation.</p>
</mstts:express-as>

</voice>
</speak>
'

$Phrase2 = '
<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xmlns:mstts="http://www.w3.org/2001/mstts" xml:lang="en-US">
<voice name="en-US-AvaNeural">
<mstts:silence  type="Sentenceboundary" value="200ms"/>
Some random words in a sentence; Some random words in a sentence.
Some, random, words, in, a, sentence; Some random words in a sentence.
If were home schooling, the best we can do is roll with what each day brings and try to have fun along the way.
A good place to start is by trying out the slew of educational apps that are helping children stay happy and smash their schooling at the same time.
<p>Newtown, PA</p>
/voice>
</speak>
'

$Phrase1 = '
<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" 
    xml:lang="en-US">
    <voice xml:lang="en-US">
    <prosody rate="1">
        <p>Normal pitch. </p>
        <p><prosody pitch="x-high"> High Pitch. </prosody></p>
Here are <say-as interpret-as="characters">SSML</say-as> samples.
I can pause <break time="3s"/>.
I can play a sound
I can speak in cardinals. Your number is <say-as interpret-as="cardinal">10</say-as>.
Or I can speak in ordinals. You are <say-as interpret-as="ordinal">10</say-as> in line.
Or I can even speak in digits. The digits for ten are <say-as interpret-as="characters">10</say-as>.
I can also substitute phrases, like the <sub alias="World Wide Web Consortium">W3C</sub>.
Finally, I can speak a paragraph with two sentences.
<p><s>This is sentence one.</s><s>This is sentence two.</s></p>
    </prosody>
    </voice>
</speak>
'

$PromptTTS.Rate   = 2  # -10 is slowest, 10 is fastest
$PromptTTS.SpeakSsml($Phrase)

exit
$PromptTTS.Speak("As one of the world's fastest growing healthcare technology services companies, CitiusTech plays a significant role in shaping the way healthcare is delivered to patients. We are a tea m of 9,000+ world-class technology and analytics professionals serving 120+ healthcare organizations worldwide, driven by a strong sense of purpose -- to accelerate innovation in healthcare and make a meaningful impact to human lives.

We focus on building highly motivated engineering teams and thought leaders with an entrepreneurial mindset, centred on our core values of passion, respect, openness, unity and depth of knowledge. Our success lies in our ability to create a transparent, collaborative and non-hierarchical work environment that values opinion and empowers you to meet your personal and professional aspirations. This is what has helped make us India's #1 healthcare technology services company and the first Unicorn in this space, way back in 2019. With the exponential growth in healthcare technology adoption, CitiusTech is uniquely positioned to drive disruptive change across the healthcare industry. At CitiusTech, you become a part of this incredible growth story.")




exit

$Sapi.Volume = 80 # max volume is 100
$Sapi.Rate = 2 # rates from -10 to 10
$Sapi.speak('This is a test')
