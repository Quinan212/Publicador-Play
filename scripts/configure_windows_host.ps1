param(
    [Parameter(Mandatory = $true)]
    [string]$ProjectPath
)

$ErrorActionPreference = 'Stop'
$mainCpp = Join-Path $ProjectPath 'windows\runner\main.cpp'
if (-not (Test-Path $mainCpp)) {
    throw "No existe $mainCpp. Ejecute flutter create --platforms=windows primero."
}

$content = Get-Content -Raw -Encoding UTF8 $mainCpp
$content = $content -replace 'L"maillet_play_publisher"', 'L"Maillet Play Publisher"'
$content = $content -replace 'L"Maillet Play Publisher"', 'L"Maillet Play Publisher"'
Set-Content -Path $mainCpp -Value $content -Encoding UTF8

Write-Host 'Host Windows configurado.' -ForegroundColor Green
