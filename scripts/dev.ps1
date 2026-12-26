param()

$ErrorActionPreference = 'Stop'

$repositoryRoot = Split-Path -Parent $PSScriptRoot
$projectFile = Join-Path $repositoryRoot 'PixeNythraRPG\default.project.json'
$placeFile = Join-Path $repositoryRoot 'PixeNythraRPG\PixeNythraSummonSaga.rbxlx'

if (-not (Test-Path -LiteralPath $projectFile)) {
    throw "File project Rojo tidak ditemukan: $projectFile"
}

if (-not (Test-Path -LiteralPath $placeFile)) {
    throw "File place Roblox tidak ditemukan: $placeFile"
}

$rojoCommand = Get-Command rojo -ErrorAction SilentlyContinue
if ($null -ne $rojoCommand) {
    $rojoPath = $rojoCommand.Source
} else {
    $rojoPath = Get-ChildItem -Path (Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages') `
        -Filter rojo.exe -Recurse -File -ErrorAction SilentlyContinue |
        Select-Object -First 1 -ExpandProperty FullName
}

if ([string]::IsNullOrWhiteSpace($rojoPath)) {
    throw 'Rojo tidak ditemukan. Install Rojo dari https://rojo.space lalu jalankan ulang npm run dev.'
}

$studioPath = Get-ChildItem -Path (Join-Path $env:LOCALAPPDATA 'Roblox\Versions') `
    -Filter RobloxStudioBeta.exe -Recurse -File -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1 -ExpandProperty FullName

if ([string]::IsNullOrWhiteSpace($studioPath)) {
    throw 'Roblox Studio tidak ditemukan. Install Roblox Studio lalu jalankan ulang npm run dev.'
}

Write-Host 'Memulai Rojo server...' -ForegroundColor Cyan
$rojoProcess = Start-Process -FilePath $rojoPath -ArgumentList @('serve', $projectFile) -PassThru

try {
    Start-Sleep -Seconds 2
    if ($rojoProcess.HasExited) {
        throw "Rojo berhenti sebelum server siap. Jalankan '$rojoPath serve $projectFile' untuk melihat error."
    }

    Write-Host 'Membuka Roblox Studio...' -ForegroundColor Cyan
    Start-Process -FilePath $studioPath -ArgumentList @($placeFile)

    Write-Host ''
    Write-Host 'Rojo berjalan pada http://localhost:34872' -ForegroundColor Green
    Write-Host 'Di Roblox Studio: buka plugin Rojo, lalu klik Connect untuk menyinkronkan proyek.' -ForegroundColor Yellow
    Write-Host 'Tekan Ctrl+C di terminal ini untuk menghentikan Rojo.' -ForegroundColor Yellow

    Wait-Process -Id $rojoProcess.Id
} finally {
    if (-not $rojoProcess.HasExited) {
        Stop-Process -Id $rojoProcess.Id -Force
    }
}