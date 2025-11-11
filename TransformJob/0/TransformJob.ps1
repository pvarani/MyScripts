
function script:ShowXml { 
    [CmdletBinding()]
    [Alias("ml")]

    [OutputType([string[]])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string]$XmlPath,
        [switch]$mir,
        [switch]$mov,
        [switch]$cop
    ) 

    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen
   
    # write-host $XmlPath -ForegroundColor Yellow
    $XmlPath = GetResourcePath $XmlPath
    # write-host $XmlPath -ForegroundColor Yellow
    
    $xmlDocument = New-Object System.Xml.XmlDocument
    $xmlDocument.Load($XmlPath)
    write-host $xmlDocument.Count, 0, $xmlDocument.Name, $_.NodeType -ForegroundColor Cyan
    # $xmlDocument | Format-List
    
    $i = 0
    $nodes = $xmlDocument.ChildNodes
    $nodes | % {
        write-host $nodes.Count, $i, $_.Name, $_.NodeType -ForegroundColor DarkCyan
        $i++
        # $_ | Format-List
        # write-host $_.Node.InnerText -ForegroundColor DarkCyan
        # write-host $_.Node.'#text' -ForegroundColor Cyan
    }
    
    $node = $nodes[$nodes.Count-1]
    write-host Count, $node.ChildNodes.Count, Name, $node.Name, NodeType, $node.NodeType -ForegroundColor White

    $i = 0
    $nodes = $node.ChildNodes
    $nodes | % {
        write-host $nodes.Count, $i, $_.Name, $_.NodeType -ForegroundColor DarkCyan
        $i++
        # $_ | Format-List
        # $_ | Format-List
    }
    
    $bodynode = $nodes[$nodes.Count-1] # bodynode or voicenode (under speak)
    write-host Count, $node.ChildNodes.Count, Name, $node.Name, NodeType, $node.NodeType -ForegroundColor White
    
    <#
    $i = 0
    $body = $bodynode.ChildNodes
    $body | % {
        write-host $body.Count, $i, $_.Name, $_.NodeType -ForegroundColor DarkCyan
        $i++
        # $_ | Format-List
    }
    
    write-host Count, $node.ChildNodes.Count, Name, $node.Name, NodeType, $node.NodeType -ForegroundColor White
    $i = 0
    $nodes = Select-Xml -XPath "/html/body/*" -Xml $xmlDocument
    $nodes | % {
        write-host $body.Count, $i, $_.Node.Name, $_.Node.NodeType -ForegroundColor DarkCyan
        $i++
        # write-host $_.Node.InnerText -ForegroundColor DarkCyan
        # write-host $_.Node.'#text' -ForegroundColor Cyan
    }
    #>

    $start = 0
    $finish = 60

    $output = get-content -Path $XmlPath
    $i = $start
    $output | % {
        $txt = $_
        if ($txt -and $txt.Length -gt 96) {
            $txt = $txt.substring(0,96)
        }
        write-host "$i-" -ForegroundColor Yellow -NoNewline
        write-host $txt
        $i++
    }

    
    $nodes = Select-Xml -XPath "/html/body" -Xml $xmlDocument
    $nodes | % {
        $node = $_.Node
        write-host $node.LocalName -ForegroundColor DarkGreen
        write-host $node.HasAttributes -ForegroundColor Green
    }
    # write-host "--", $nodes[0].Node.LocalName -ForegroundColor Yellow
    
    # $nodes = Select-Xml -XPath "*" -Xml $nodes[0].Node
    # $nodes = Select-Xml -XPath "/html/body/*" -Xml $xmlOutDoc
    # $nodes = Select-Xml -XPath "/html/body/*" -Xml $nodes[0].Node
    $nodes = Select-Xml -XPath "/html/body/*[not(self::p) and not(self::ul)]" -Xml $xmlDocument
    $nodes | % {
        $node = $_.Node
        $txt = $node.OuterXml
        if ($txt -and $txt.Length -gt 64) {
            $txt = $txt.substring(0,64)
        }
        write-host $node.LocalName, "" -NoNewline -ForegroundColor DarkGreen
        write-host $txt -ForegroundColor Green
    }

    return $XmlPath
}
function script:HandleShowXmlJob {
    [CmdletBinding()]
    [Alias("ShowXmlSimple","ShowXmlJobSimple")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [object]$SimpleCommand
    )  
    
    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen
    
    # "XmlPath" = $SimpleCommand.srcPath
    $p = @{
        "XmlPath" = $SimpleCommand.Paths[0]
    }    
    # $p.Keys | % { write-host $_, $p[$_] }
    
    $tc = Get-Command "ShowXml"
    
    $rca = &"$tc" @p
    # $rca | % { write-host $_ }

    return $rca
}

function script:GetXslt {
    [CmdletBinding()]
    [Alias("GetXslTemplate")]
    [OutputType([string])]

    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )
    # $r = $(GetResourcePath -Path $Path)
    # TODO
    # GOT RID OF THE PATH SERACH IN GetResourcePath
    $XsltPath = (get-item (get-location)).FullName + "\" + $Path
    $r = $(Get-ResourcePath -Path $XsltPath)
    if ($r) {
        return  $r
    }
    $XsltPath = (get-item ($PSScriptRoot)).FullName + "\" + $Path
    $r = $(Get-ResourcePath -Path $XsltPath)
    if ($r) {
        return  $r
    }
}
# log GetXslt, $(GetXslt "clean.xsl")
# log ResPath, $(GetResourcePath "clean.xsl")

#TBD, USE CleanupHtml
function script:CleanupXhtml {
    [CmdletBinding()]
    [Alias("CleanupAsXhtml")]
    [OutputType([string])]

    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string]$XmlPath
    )

    $XmlPath = GetResourcePath $XmlPath

    $xmlCopyExt = ".xhtml"
    $xmlFileName = $(get-item $XmlPath).Basename
    $xmlCopyFileName = $($xmlFileName.tolower()) -replace " ", "-"
    # $xmlCopy = $(get-item $XmlPath).DirectoryName + '\' +$(get-item $XmlPath).Basename + $xmlCopyExt
    $xmlCopy = $(get-location).Path + '\' + $xmlCopyFileName + $xmlCopyExt
    
    # write-host $XmlPath -ForegroundColor Yellow
    # write-host $xmlCopy -ForegroundColor Yellow

    $xmlDocument = New-Object System.Xml.XmlDocument
    $xmlDocument.Load($XmlPath)

    $htmlNode = $xmlDocument.html
    # write-host ("Type:{0} {1} Length:{2} Count:{3}" -f $htmlNode.GetType().Name, $htmlNode.GetType().BaseType, $htmlNode.Length, $htmlNode.Count)  -ForegroundColor Cyan    
    $htmlNode = $htmlNode[1]
    # write-host ("Type:{0} {1}" -f $htmlNode.GetType().Name, $htmlNode.GetType().BaseType)  -ForegroundColor Cyan
    
    $attributeNode = $htmlNode.GetAttributeNode("xmlns")
    # $htmlNode.xmlns
    # $htmlNode.xmlns = "x1x"
    $htmlNode.RemoveAttribute("xmlns")| Out-Null
    $htmlNode.RemoveAttributeNode($attributeNode)| Out-Null
    $htmlNode.RemoveAttribute("lang")| Out-Null
    $htmlNode.RemoveAllAttributes()| Out-Null

    $xmlDocument.DocumentElement.SetAttribute("xmlns","x2x") | Out-Null
    $xmlDocument.DocumentElement.GetAttribute("xmlns") | Out-Null
    $xmlDocument.DocumentElement.RemoveAttribute("xmlns") | Out-Null

    $xmlDocument.Save($xmlCopy)

    # $htmlNode.Attributes | % { write-host ("{0}='{1}'" -f $_, $_.'#text')  -ForegroundColor DarkCyan }

    # $xmlDocument.DocumentElement.GetNamespaceOfPrefix("")
    # $xmlDocument.DocumentElement.GetPrefixOfNamespace("http://www.w3.org/1999/xhtml")
    # $xmlDocument.DocumentElement.GetAttribute("xmlns")
    
    $xmlDocument.RemoveChild($xmlDocument.DocumentType) | Out-Null
    # write-host $xmlDocument.DocumentType.OuterXml -ForegroundColor Yellow
    $xmlDocument.Save($xmlCopy)
    
    # <html xmlns="http://www.w3.org/1999/xhtml">
    $docString = get-content -Path $xmlCopy
    # Write-Host $docString[0]
    $docString[0] = $docString[0] -replace "^<html.*>$", "<html>"
    # Write-Host $docString[0]
    set-content -Path $xmlCopy -Value $docString

    # write-host $xmlCopy -ForegroundColor DarkCyan
    return $xmlCopy
}
function script:HandleCleanupXhtmlJob {
    [CmdletBinding()]
    [Alias("CleanupXhtmlSimple")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [object]$SimpleCommand
    )  
    
    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen
    
    # "XmlPath" = $SimpleCommand.srcPath
    $p = @{
        "XmlPath" = $SimpleCommand.Paths[0]
    }    
    # $p.Keys | % { write-host $_, $p[$_] }
    
    $tc = Get-Command "CleanupXhtml"
    
    $rca = &"$tc" @p
    # $rca | % { write-host $_ }

    return $rca
}

function script:TransformAs {
    [CmdletBinding()]
    [Alias("TransformXmlAs")]
    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [string]$XmlPath,
        [Parameter(Mandatory=$true, Position=1)]
        [ValidateNotNullOrEmpty()]
        [string]$XsltPath,
        [Parameter(Mandatory=$false, Position=2)]
        [Alias("Extension")]
        [string]$OutputExt = "xml"
    )   

    $XmlPath = GetResourcePath $XmlPath
    
    $XsltFile = GetXslt $XsltPath 
    write-host $XsltFile
    $xslItem = get-item -path $XsltFile 

    $xmlCopyExt = "out"
    $xmlCopyExt = $xslItem.BaseName
    $xmlCopyExt = $xmlCopyExt.ToLower()
    # $xmlCopyExt = ("-{0}.{1}" -f $xmlCopyExt, $OutputExt) # FOR XSL NAME EMBEDDING
    $xmlCopyExt = (".{0}" -f $OutputExt)
    $outputPath = $(get-item $XmlPath).DirectoryName + '\' +$(get-item $XmlPath).Basename + $xmlCopyExt
    
    write-host $XmlPath -ForegroundColor Yellow
    write-host $XsltPath -ForegroundColor Yellow
    write-host $outputPath -ForegroundColor Yellow
        
    $xmlDocument = New-Object System.Xml.XmlDocument
    $xmlDocument.Load($xmlPath)

    # write-host $xmlDocument.Count, 0, $xmlDocument.Name, $_.NodeType -ForegroundColor Cyan
    # # $xmlDocument | Format-List
    
    if ($false) {
        $nodes = $xmlDocument.ChildNodes
        $node = $nodes[$nodes.Count-1]
        write-host Count, $node.ChildNodes.Count, Name, $node.Name, NodeType, $node.NodeType -ForegroundColor White
        
        $nodes = Select-Xml -XPath "/html/body/*" -Xml $xmlDocument
        $nodes | % {
            # write-host $_.Node.Name -ForegroundColor DarkCyan
            # write-host $_.Node.InnerText -ForegroundColor DarkCyan
            # write-host $_.Node.'#text' -ForegroundColor Cyan
        }
    }

    # Create the XSLT transform object and load the XSLT stylesheet
    $xslt = New-Object System.Xml.Xsl.XslCompiledTransform
    $xslt.Load($xslItem.FullName)

    # Apply the XSLT transformation and save the result to the output file
    $xslt.Transform($xmlPath, $outputPath)

    $xmlOutDoc = New-Object System.Xml.XmlDocument
    $xmlOutDoc.Load($outputPath)
    $xmlOutDoc.Save($outputPath)

    return $outputPath
    
    #######################################
    #######################################
    
    $start = 0
    $finish = 60

    $output = get-content -Path $outputPath
    $i = $start
    $output | % {
        $txt = $_
        if ($txt -and $txt.Length -gt 12) {
            $txt = $txt.substring(0,12)
        }
        write-host "$i-" -ForegroundColor Yellow -NoNewline
        write-host $txt

        $i++
    }





    $nodes = Select-Xml -XPath "/html/body" -Xml $xmlOutDoc
    $nodes | % {
        $node = $_.Node
        write-host $node.LocalName -ForegroundColor DarkGreen
        write-host $node.HasAttributes -ForegroundColor Green
    }
    # write-host "--", $nodes[0].Node.LocalName -ForegroundColor Yellow
    
    # $nodes = Select-Xml -XPath "*" -Xml $nodes[0].Node
    # $nodes = Select-Xml -XPath "/html/body/*" -Xml $xmlOutDoc
    # $nodes = Select-Xml -XPath "/html/body/*" -Xml $nodes[0].Node
    $nodes = Select-Xml -XPath "/html/body/*[not(self::p) and not(self::ul)]" -Xml $xmlOutDoc
    $nodes | % {
        $node = $_.Node
        write-host $node.LocalName -ForegroundColor DarkGreen
        write-host $node.OuterXml -ForegroundColor Green
    }
    return $outputPath
}
function script:HandleTransformAsJob {
    [CmdletBinding()]
    [Alias("TransformAsSimple")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [ValidateNotNullOrEmpty()]
        [object]$SimpleCommand
    )  
    
    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen
    
    $SimpleCommand | Format-List

    $resources = [string[]]$SimpleCommand.Resource
    $paths = [string[]]$SimpleCommand.getPathResources() 
    # $options = $SimpleCommand.getOptionResources() 
    $resources  | % { 
        # write-host $_._arg
        write-host $_
    }
    $paths  | % { 
        # write-host $_._arg
        write-host $_
    }
    $ptr = 1

    $map = @{}
    $stack = @()
    foreach ($resource in $resources) {
        if ($resource -match "^-") {
            $stack += $resource
            write-host $resource -ForegroundColor Magenta
            write-host $resources[$ptr] -ForegroundColor Magenta
            if ($resources[$ptr]) {
                # write-host $paths[$ptr]._arg, $paths[$ptr]._trgPath
                $stack += $resource
                $map.Add($resource.substring(1), $resources[$ptr])
            }
            else {
                # write-host $paths[$ptr]._arg  -ForegroundColor DarkMagenta
                $stack += $resource
                $map.Add($resource.substring(1), $resources[$ptr])
            }
        }
        $ptr++
    }

    #= $SimpleCommand.srcPath
    $p = @{
        "XmlPath" = $SimpleCommand.Paths[0]
    }    
    # $p.Keys | % { write-host $_, $p[$_] }
    
    $tc = Get-Command "TransformAs"
    # write-host $stack
    # write-host $map
    $rca = &"$tc" @map
    # $rca | % { write-host $_ }

    return $rca
}

function script:CleanupHtml {
    [CmdletBinding()]
    [Alias("CleanupAsHtml")]
    [OutputType([string])]

    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("XmlPath")]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )

    $XmlPath = GetResourcePath $Path

    $xmlCopyExt = ".xhtml"
    $xmlFileName = $(get-item $XmlPath).Basename
    $xmlCopyFileName = $($xmlFileName.tolower()) -replace " ", "-"
    # $xmlCopy = $(get-item $XmlPath).DirectoryName + '\' +$(get-item $XmlPath).Basename + $xmlCopyExt
    $xmlCopy = $(get-location).Path + '\' + $xmlCopyFileName + $xmlCopyExt
    
    # write-host $XmlPath -ForegroundColor Yellow
    # write-host $xmlCopy -ForegroundColor Yellow

    $xmlDocument = New-Object System.Xml.XmlDocument
    $xmlDocument.Load($XmlPath)

    $htmlNode = $xmlDocument.html
    # write-host ("Type:{0} {1} Length:{2} Count:{3}" -f $htmlNode.GetType().Name, $htmlNode.GetType().BaseType, $htmlNode.Length, $htmlNode.Count)  -ForegroundColor Cyan    
    $htmlNode = $htmlNode[1]
    # write-host ("Type:{0} {1}" -f $htmlNode.GetType().Name, $htmlNode.GetType().BaseType)  -ForegroundColor Cyan
    
    $attributeNode = $htmlNode.GetAttributeNode("xmlns")
    # $htmlNode.xmlns
    # $htmlNode.xmlns = "x1x"
    $htmlNode.RemoveAttribute("xmlns")| Out-Null
    $htmlNode.RemoveAttributeNode($attributeNode)| Out-Null
    $htmlNode.RemoveAttribute("lang")| Out-Null
    $htmlNode.RemoveAllAttributes()| Out-Null

    $xmlDocument.DocumentElement.SetAttribute("xmlns","x2x") | Out-Null
    $xmlDocument.DocumentElement.GetAttribute("xmlns") | Out-Null
    $xmlDocument.DocumentElement.RemoveAttribute("xmlns") | Out-Null

    $xmlDocument.Save($xmlCopy)

    # $htmlNode.Attributes | % { write-host ("{0}='{1}'" -f $_, $_.'#text')  -ForegroundColor DarkCyan }

    # $xmlDocument.DocumentElement.GetNamespaceOfPrefix("")
    # $xmlDocument.DocumentElement.GetPrefixOfNamespace("http://www.w3.org/1999/xhtml")
    # $xmlDocument.DocumentElement.GetAttribute("xmlns")
    
    $xmlDocument.RemoveChild($xmlDocument.DocumentType) | Out-Null
    # write-host $xmlDocument.DocumentType.OuterXml -ForegroundColor Yellow
    $xmlDocument.Save($xmlCopy)
    
    # <html xmlns="http://www.w3.org/1999/xhtml">
    $docString = get-content -Path $xmlCopy
    Write-Host $docString[0]
    $docString[0] = $docString[0] -replace "^<html.*>$", "<html>"
    Write-Host $docString[0]
    set-content -Path $xmlCopy -Value $docString

    # write-host $xmlCopy -ForegroundColor DarkCyan
    return $xmlCopy
}

function script:CleanupXhtml {
    [CmdletBinding()]
    [Alias("CleanupAsXhtml")]
    [OutputType([string])]

    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("XmlPath")]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )

    return $(TransformAs -XmlPath $Path -XsltPath "clean.xsl")
}

function script:TransformXmlToSsml {
    [CmdletBinding()]
    [Alias("CleanupAsXhtml")]
    [OutputType([string])]

    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("XmlPath")]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )

    return $(TransformAs -XmlPath $Path -XsltPath "speak.xsl" -Extension "ssml")
}

function script:Transform {
    [CmdletBinding()]
    [Alias("Transforming")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("Resource")]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )
    
    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen

    $realized = get-item $Path
    
    $fromExtension = $realized.Extension.substring(1)                
    $newOption = switch ($fromExtension) {
        html    { "CleanupHtml" }
        xhtml   { "CleanupXhtml" }
        xml     { "TransformXmlToSsml" }
        Default { "DoNothing" }
    }

    $tc = Get-Command -Name $newOption
        
    if ($tc) {
        # $result = &"$tc" @pathStack @h
         $result = &"$tc" $Path
    }
    
    log fromExtension, $fromExtension

    return $result
}

function script:TransformWorkfolder {
    [CmdletBinding()]
    [Alias("Transform-Workfolder")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0)]
        [Alias("Resource")]
        [ValidateNotNullOrEmpty()]
        [string]$Path
    )
    
    write-host (" ** {0}" -f $MyInvocation.MyCommand) -ForegroundColor DarkGreen

    $realized = get-item $Path
    if (!$realized.PSIsContainer) {
        $result = $(Transform @PSBoundParameters)
        return $result
    }
    
    $workFolder = $realized.BaseName
    # $workFile = ("{0}\{1}.lnk" -f $realized.FullName, $realized.BaseName)
    $workFile = ("{0}\{1}.html" -f $realized.FullName, $realized.BaseName)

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
        log Path, $parameters.Path -f Green
        $trg = Transform @parameters
        log trg1, $trg -f Green
    } while (!!$trg)

    SetWorkfolder | Out-Null
    return $Resource
}

function script:Invoke-TransformJob {
    [CmdletBinding()]
    [Alias("TransformSimple")]

    [OutputType([string])]
    Param(
        [Parameter(Mandatory=$true, Position=0, ValueFromRemainingArguments=$true)]
        [Alias("Resource")]
        [ValidateNotNullOrEmpty()]
        [string[]]$Path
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
            $result = $(TransformWorkfolder @h)
            $all.Add($result)
        }
        
        return $all
    }

}
Set-Alias -Name TransformJob -Value Invoke-TransformJob -Scope script
