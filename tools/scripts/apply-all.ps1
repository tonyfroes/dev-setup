$ErrorActionPreference = "Continue"

$RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent

$steps = @(
    @{ Name = "Git"; Script = Join-Path $RepoRoot "git\scripts\apply.ps1" },
    @{ Name = "Terminal"; Script = Join-Path $RepoRoot "terminal\scripts\apply.ps1" },
    @{ Name = "VS Code / Cursor"; Script = Join-Path $RepoRoot "vscode\scripts\apply.ps1" },
    @{ Name = "Extensoes"; Script = Join-Path $RepoRoot "vscode\scripts\install-extensions.ps1" },
    @{ Name = "Python"; Script = Join-Path $RepoRoot "python\scripts\setup.ps1" }
)

Write-Host ""
Write-Host "Dev Setup - Aplicar todas as configs" -ForegroundColor White
Write-Host "Repositorio: $RepoRoot" -ForegroundColor Gray

$failed = @()

foreach ($step in $steps) {
    Write-Host ""
    Write-Host "==> $($step.Name)" -ForegroundColor Yellow

    if (-not (Test-Path $step.Script)) {
        Write-Host "  [ERRO] Script nao encontrado: $($step.Script)" -ForegroundColor Red
        $failed += $step.Name
        continue
    }

    & $step.Script
    if ($LASTEXITCODE -ne 0 -and $null -ne $LASTEXITCODE) {
        $failed += $step.Name
    }
}

Write-Host ""
Write-Host "==> Resumo" -ForegroundColor Yellow

if ($failed.Count -eq 0) {
    Write-Host "  [OK] Todas as etapas concluidas." -ForegroundColor Green
}
else {
    Write-Host "  [ERRO] Falhas em: $($failed -join ', ')" -ForegroundColor Red
    exit 1
}
