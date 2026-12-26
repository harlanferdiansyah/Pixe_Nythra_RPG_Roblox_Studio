# ============================================================
#  Pixe Nythra — Summon Saga : BUILD & PETUNJUK UPLOAD ROBLOX
#  Jalankan: klik kanan file ini > "Run with PowerShell"
#  (atau ketik:  powershell -File build.ps1)
# ============================================================
$ErrorActionPreference = "Stop"
$root   = $PSScriptRoot
$out    = Join-Path $root "PixeNythraSummonSaga.rbxlx"
$config = Join-Path $root "default.project.json"

Write-Host ""
Write-Host "==================== PIXE NYTHRA = SUMON SAGA ====================" -ForegroundColor Cyan
Write-Host "  Proyek : $root" -ForegroundColor DarkGray
Write-Host ""

$rojo = Get-Command rojo -ErrorAction SilentlyContinue
if ($null -ne $rojo) {
    Write-Host "[1/2] Membangun place Roblox dengan Rojo ..." -ForegroundColor Yellow
    & $rojo.Source build $config --output $out
    if ($LASTEXITCODE -ne 0) {
        Write-Host "  [!] 'rojo build' gagal. Periksa pesan di atas." -ForegroundColor Red
        exit 1
    }
    Write-Host "  [OK] Berhasil: $out" -ForegroundColor Green

    Write-Host ""
    Write-Host "[2/2] Langkah berikutnya DI ROBLOX STUDIO:" -ForegroundColor Yellow
    Write-Host "   1) Buka Roblox Studio, File > Open from File -> pilih:"
    Write-Host "      $out"
    Write-Host "   2) Supaya cepat kembali (opsional): aktifkan plugin Rojo lalu"
    Write-Host "      'rojo serve' di folder ini untuk sync langsung ke Studio."
    Write-Host "   3) File > Publish to Roblox (WAJIB publish, DataStore baru aktif)."
    Write-Host "   4) Uji dengan Play / Start Server + 2 pemain."
} else {
    Write-Host "[!] Rojo belum terpasang sehingga tidak bisa build otomatis." -ForegroundColor Red
    Write-Host ""
    Write-Host "  Opsi A: Install Rojo dari https://rojo.space lalu jalankan ulang script ini."
    Write-Host "  Opsi B: Ikuti pemasangan MANUAL di README_ID.txt (paste ke Studio)."
}

Write-Host ""
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "Selesai. Press Enter untuk menutup window..." -ForegroundColor DarkGray
Read-Host | Out-Null
