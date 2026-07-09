$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$SourceDir = Join-Path $RepoRoot "vscode"

$targets = @(
    @{ Name = "VS Code"; Path = Join-Path $env:APPDATA "Code\User" },
    @{ Name = "Cursor"; Path = Join-Path $env:APPDATA "Cursor\User" }
)

Write-Host ""
Write-Host "VS Code / Cursor - Aplicar configs" -ForegroundColor White

foreach ($target in $targets) {
    if (-not (Test-Path $target.Path)) {
        Write-Host "  [AVISO] $($target.Name) nao encontrado: $($target.Path)" -ForegroundColor DarkYellow
        continue
    }

    Copy-Item (Join-Path $SourceDir "settings.json") (Join-Path $target.Path "settings.json") -Force
    Copy-Item (Join-Path $SourceDir "extensions.json") (Join-Path $target.Path "extensions.json") -Force
    Write-Host "  [OK] $($target.Name)" -ForegroundColor Green
}

Write-Host ""
Write-Host "Para instalar extensoes: .\install-extensions.ps1" -ForegroundColor Gray
