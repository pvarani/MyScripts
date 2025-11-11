Function Get-DT36 {
    Param([string]$ds) 

    $dp = [datetime]::parseexact($ds, 'yyyyMMddHHmm', $null)
    # $dp
    # Write-Host ("{0}" -f $dp)  -ForegroundColor Red 

    $d = Get-Date -date $dp
    ## $d.TofileTime()
    # $d.ToBinary()
    $d10 = $d.ToBinary().ToString().Substring(0,10)
    # $d10
    $d10L = [long]($d10 + "00000000")
    # Get-Date $d10L
    $d36 = convertTo-Base36($d10)
    return $d36
}

function convertTo-Base36 {
    [CmdletBinding()]
    param ([parameter(valuefrompipeline=$true, HelpMessage="Integer number to convert")][double]$decNum="")
    $alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"

    do {
        $remainder = ($decNum % 36)
        if ($remainder -lt 0) {
            # write-host $remainder
            $remainder = $remainder * -1
        }
        $char = $alphabet.substring($remainder,1)
        $base36Num = "$char$base36Num"
        $decNum = ($decNum - $remainder) / 36
    }
    while ($decNum -gt 0)

    $base36Num
}

function convertFrom-base36 {
    [CmdletBinding()]
    param ([parameter(valuefrompipeline=$true, HelpMessage="Alphadecimal string to convert")][string]$base36Num="")
    $alphabet = "0123456789abcdefghijklmnopqrstuvwxyz"
    $alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    $inputarray = $base36Num.toUpper().tochararray()
    [array]::reverse($inputarray)
    # [long]$decNum=0
    [bigint]$decNum=0
    
    $pos=0

    foreach ($c in $inputarray) {
        # $decNum += $alphabet.IndexOf($c) * [long][Math]::Pow(36, $pos)
        $decNum += $alphabet.IndexOf($c) * [bigint][Math]::Pow(36, $pos)
        $pos++
    }
    $decNum
}

function test-stuff {
    $dt36 = convertTo-Base36("190001010001")
    Write-Host ("{0}" -f $dt36)  -ForegroundColor White 
    $dt10 = convertFrom-base36 $dt36
    Write-Host ("{0}" -f $dt10)  -ForegroundColor White 

    $dt36 = convertTo-Base36("201108041411")
    Write-Host ("{0}" -f $dt36)  -ForegroundColor White 
    $dt10 = convertFrom-base36 $dt36
    Write-Host ("{0}" -f $dt10)  -ForegroundColor White 

    $dt36 = convertTo-Base36("209912312359")
    Write-Host ("{0}" -f $dt36)  -ForegroundColor White 
    $dt10 = convertFrom-base36 $dt36
    Write-Host ("{0}" -f $dt10)  -ForegroundColor White 


    $dt36 = convertTo-Base36("00001")
    Write-Host ("{0}" -f $dt36)  -ForegroundColor White 
    $dt10 = convertFrom-base36 $dt36
    Write-Host ("{0}" -f $dt10)  -ForegroundColor White 

    $dt36 = convertTo-Base36("99999")
    Write-Host ("{0}" -f $dt36)  -ForegroundColor White 
    $dt10 = convertFrom-base36 $dt36
    Write-Host ("{0}" -f $dt10)  -ForegroundColor White 
}
test-stuff
