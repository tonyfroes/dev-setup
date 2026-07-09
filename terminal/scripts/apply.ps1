$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$TerminalDir = Join-Path $RepoRoot "terminal"

Write-Host ""
Write-Host "Terminal - Aplicar configs" -ForegroundColor White

$wtPaths = @(
    "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json",
    "$env:LOCALAPPDATA\Microsoft\Windows Terminal\settings.json"
)

$wtSource = Join-Path $TerminalDir "windows\settings.json"
$wtApplied = $false

foreach ($wtTarget in $wtPaths) {
    $dir = Split-Path $wtTarget -Parent
    if (Test-Path $dir) {
        Copy-Item $wtSource $wtTarget -Force
        Write-Host "  [OK] Windows Terminal -> $wtTarget" -ForegroundColor Green
        $wtApplied = $true
        break
    }
}

if (-not $wtApplied) {
    Write-Host "  [AVISO] Windows Terminal nao encontrado" -ForegroundColor DarkYellow
}

$profileDir = Split-Path $PROFILE -Parent
if (-not (Test-Path $profileDir)) {
    New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
}

$profileSource = Join-Path $TerminalDir "shell\Microsoft.PowerShell_profile.ps1"
$profileContent = (Get-Content $profileSource -Raw).Replace('__DEV_SETUP_ROOT__', $RepoRoot)
Set-Content -Path $PROFILE -Value $profileContent -Encoding UTF8
Write-Host "  [OK] PowerShell profile -> $PROFILE" -ForegroundColor Green

Write-Host ""
Write-Host "Reinicie o terminal para aplicar." -ForegroundColor Gray
