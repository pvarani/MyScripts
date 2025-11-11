function Compress-String {
    param(
        [Parameter(Mandatory=$true)]
        [string]$StringInput
    )

    $memoryStream = New-Object System.IO.MemoryStream
    $gzipStream = New-Object System.IO.Compression.GZipStream ($memoryStream, [System.IO.Compression.CompressionMode]::Compress)
    $streamWriter = New-Object System.IO.StreamWriter ($gzipStream)

    $streamWriter.Write($StringInput)
    $streamWriter.Close()
    $gzipStream.Close()

    $compressedBytes = $memoryStream.ToArray()
    $memoryStream.Close()

    return [System.Convert]::ToBase64String($compressedBytes)
}

function Decompress-String {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Base64CompressedString
    )

    $compressedBytes = [System.Convert]::FromBase64String($Base64CompressedString)
    # $memoryStream = New-Object System.IO.MemoryStream ($compressedBytes)
    $memoryStream = [System.IO.MemoryStream]::new($compressedBytes)
    $gzipStream = New-Object System.IO.Compression.GZipStream ($memoryStream, [System.IO.Compression.CompressionMode]::Decompress)
    $streamReader = New-Object System.IO.StreamReader ($gzipStream)

    $decompressedString = $streamReader.ReadToEnd()
    $streamReader.Close()
    $gzipStream.Close()
    $memoryStream.Close()

    return $decompressedString
}

Set-Location $PSScriptRoot

# Example Usage:
$originalString = "This is a long string that we want to compress in PowerShell." 
$originalString = $originalString + $originalString + $originalString + $originalString
# $originalString = $originalString + $originalString + $originalString + $originalString 
# $originalString = "PS %Scripts\Utils\3> " 
Write-Host "Original String Length: $($originalString.Length)"

$compressedBase64 = Compress-String -StringInput $originalString
Write-Host "Compressed Base64 String Length: $($compressedBase64.Length)"
Write-Host "Compressed Base64 String: $compressedBase64"

$decompressedString = Decompress-String -Base64CompressedString $compressedBase64
Write-Host "Decompressed String: $decompressedString"


function Get-StringHash {
    param (
        [Parameter(Mandatory=$true)]
        [string]$InputString,

        [Parameter(Mandatory=$true)]
        [string]$Algorithm = 'SHA256' # Default to SHA256, but can be MD5, SHA1, SHA384, SHA512
    )

    # Convert the string to a byte array using UTF8 encoding
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($InputString)

    # Create the hash algorithm object
    $hasher = [System.Security.Cryptography.HashAlgorithm]::Create($Algorithm)

    # Compute the hash
    [byte[]] $hashBytes = $hasher.ComputeHash($bytes)

    $bitConverterString = [System.BitConverter]::ToString($bytes)
    $hashString = $bitConverterString -replace '-'
    

    # Convert the hash bytes to a hexadecimal string (NEWER PS)
    # $hashString = [System.Convert]::ToHexString($hashBytes)

    return $hashString
}

# Example usage:
$myString = "Hello, PowerShell!"
$myString = $originalString
$sha256Hash = Get-StringHash -InputString $myString -Algorithm "SHA256"
Write-Host "SHA256 Hash of '$myString': $sha256Hash"

$md5Hash = Get-StringHash -InputString $myString -Algorithm "MD5"
Write-Host "MD5 Hash of '$myString': $md5Hash"