param(
    [Parameter(Mandatory = $true)]
    [string]$HtmlPath,

    [string]$OutputPng = "",

    [int]$Width = 0,

    [int]$Height = 0,

    [double]$Scale = 2
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $HtmlPath)) {
    Write-Error "HTML file not found: $HtmlPath"
    exit 1
}

$resolvedHtml = (Resolve-Path -LiteralPath $HtmlPath).Path

if ([string]::IsNullOrWhiteSpace($OutputPng)) {
    $OutputPng = [System.IO.Path]::ChangeExtension($resolvedHtml, ".png")
}

$outDir = [System.IO.Path]::GetDirectoryName($OutputPng)
if (-not [string]::IsNullOrWhiteSpace($outDir) -and -not (Test-Path -LiteralPath $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}
$resolvedOut = [System.IO.Path]::GetFullPath($OutputPng)

# HTML の <svg width="..." height="..."> または viewBox からサイズを自動検出
if ($Width -le 0 -or $Height -le 0) {
    $content = Get-Content -LiteralPath $resolvedHtml -Raw -Encoding UTF8
    if ($content -match '<svg[^>]*\bwidth\s*=\s*["''](\d+)["''][^>]*\bheight\s*=\s*["''](\d+)["'']') {
        if ($Width -le 0) { $Width = [int]$Matches[1] }
        if ($Height -le 0) { $Height = [int]$Matches[2] }
    } elseif ($content -match '<svg[^>]*\bviewBox\s*=\s*["'']\s*0\s+0\s+(\d+)\s+(\d+)\s*["'']') {
        if ($Width -le 0) { $Width = [int]$Matches[1] }
        if ($Height -le 0) { $Height = [int]$Matches[2] }
    }
}
if ($Width -le 0) { $Width = 1680 }
if ($Height -le 0) { $Height = 940 }

# 既存の Chrome または Edge を自動検出
$browserCandidates = @(
    "C:\Program Files\Google\Chrome\Application\chrome.exe",
    "C:\Program Files (x86)\Google\Chrome\Application\chrome.exe",
    "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
    "C:\Program Files\Microsoft\Edge\Application\msedge.exe"
)
$browserPath = $browserCandidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $browserPath) {
    Write-Error "Chrome or Edge was not found on this machine."
    exit 1
}

$tempProfile = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-diagram-" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tempProfile -Force | Out-Null

try {
    $fileUri = ([System.Uri]$resolvedHtml).AbsoluteUri
    $args = @(
        "--headless=new",
        "--disable-gpu",
        "--no-sandbox",
        "--hide-scrollbars",
        "--user-data-dir=$tempProfile",
        "--force-device-scale-factor=$Scale",
        "--window-size=$Width,$Height",
        "--screenshot=$resolvedOut",
        $fileUri
    )

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $proc = Start-Process -FilePath $browserPath -ArgumentList $args -Wait -PassThru
    $sw.Stop()

    if ($proc.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $resolvedOut)) {
        Write-Error "Headless browser failed (ExitCode=$($proc.ExitCode)). If running inside a sandbox, retry outside the sandbox."
        exit 1
    }

    $bytes = [System.IO.File]::ReadAllBytes($resolvedOut)
    if ($bytes.Length -lt 24) {
        Write-Error "Generated PNG is unexpectedly small ($($bytes.Length) bytes)."
        exit 1
    }

    # PNG IHDR ヘッダから実ピクセルサイズを読み取り
    $pxW = ([int]$bytes[16] -shl 24) -bor ([int]$bytes[17] -shl 16) -bor ([int]$bytes[18] -shl 8) -bor [int]$bytes[19]
    $pxH = ([int]$bytes[20] -shl 24) -bor ([int]$bytes[21] -shl 16) -bor ([int]$bytes[22] -shl 8) -bor [int]$bytes[23]

    Write-Output "OK: $resolvedOut"
    Write-Output "Browser: $browserPath"
    Write-Output "Viewport: ${Width}x${Height} (scale=$Scale) -> PNG: ${pxW}x${pxH} px ($($bytes.Length) bytes)"
    Write-Output "ElapsedMs: $($sw.ElapsedMilliseconds)"
}
finally {
    if (Test-Path -LiteralPath $tempProfile) {
        Remove-Item -LiteralPath $tempProfile -Recurse -Force -ErrorAction SilentlyContinue
    }
}
