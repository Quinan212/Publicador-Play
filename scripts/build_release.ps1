param(
    [string]$ProjectPath = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path,
    [switch]$SkipTests,
    [switch]$CreateInstaller
)

$ErrorActionPreference = 'Stop'
Set-Location $ProjectPath

function Invoke-Step {
    param([string]$Title, [scriptblock]$Action)
    Write-Host "`n=== $Title ===" -ForegroundColor Cyan
    & $Action
    if ($LASTEXITCODE -ne 0) {
        throw "$Title termino con codigo $LASTEXITCODE."
    }
}

Invoke-Step 'flutter pub get' { flutter pub get }
Invoke-Step 'flutter analyze' { flutter analyze }
if (-not $SkipTests) {
    Invoke-Step 'flutter test' { flutter test }
}
Invoke-Step 'flutter build windows --release' { flutter build windows --release }

$releaseDir = Join-Path $ProjectPath 'build\windows\x64\runner\Release'
if (-not (Test-Path $releaseDir)) {
    $candidate = Get-ChildItem -Path (Join-Path $ProjectPath 'build\windows') -Directory -Recurse |
        Where-Object { $_.Name -eq 'Release' -and (Test-Path (Join-Path $_.FullName 'maillet_play_publisher.exe')) } |
        Select-Object -First 1
    if ($null -eq $candidate) {
        throw 'No se encontro la carpeta Release generada por Flutter.'
    }
    $releaseDir = $candidate.FullName
}

$distDir = Join-Path $ProjectPath 'dist'
New-Item -ItemType Directory -Force -Path $distDir | Out-Null
$zipPath = Join-Path $distDir 'MailletPlayPublisher-1.0.0-win-x64.zip'
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
Compress-Archive -Path (Join-Path $releaseDir '*') -DestinationPath $zipPath -CompressionLevel Optimal
Write-Host "ZIP portable: $zipPath" -ForegroundColor Green

if ($CreateInstaller) {
    $isccCandidates = @(
        "$env:ProgramFiles(x86)\Inno Setup 6\ISCC.exe",
        "$env:ProgramFiles\Inno Setup 6\ISCC.exe"
    ) | Where-Object { Test-Path $_ }
    $iscc = $isccCandidates | Select-Object -First 1
    if ($null -eq $iscc) {
        throw 'No se encontro Inno Setup 6. Instálelo o ejecute sin -CreateInstaller.'
    }
    $iss = Join-Path $ProjectPath 'installer\MailletPlayPublisher.iss'
    Invoke-Step 'Crear instalador EXE' { & $iscc $iss }
}
