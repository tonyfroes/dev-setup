$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$Source = Join-Path $RepoRoot "git\.gitconfig"
$Target = Join-Path $HOME ".gitconfig"

Write-Host ""
Write-Host "Git - Aplicar .gitconfig" -ForegroundColor White

if ((Test-Path $Target) -and ($Source -ne $Target)) {
    $backup = "$Target.backup.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Copy-Item $Target $backup -Force
    Write-Host "  [OK] Backup: $backup" -ForegroundColor Gray
}

Copy-Item $Source $Target -Force
Write-Host "  [OK] $Target" -ForegroundColor Green

if ((Get-Content $Target -Raw) -match 'SEU_NOME|seu.email@exemplo.com') {
    Write-Host ""
    Write-Host "  [AVISO] Edite name/email em git\.gitconfig e rode novamente." -ForegroundColor DarkYellow
}
