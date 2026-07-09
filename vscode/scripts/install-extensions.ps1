$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$ExtensionsFile = Join-Path $RepoRoot "vscode\extensions.json"

$editors = @(
    @{ Name = "VS Code"; Command = "code" },
    @{ Name = "Cursor"; Command = "cursor" }
)

$config = Get-Content $ExtensionsFile -Raw | ConvertFrom-Json
$extensions = @($config.recommendations)

Write-Host ""
Write-Host "Instalando $($extensions.Count) extensao(oes)..." -ForegroundColor White

foreach ($editor in $editors) {
    if (-not (Get-Command $editor.Command -ErrorAction SilentlyContinue)) {
        Write-Host "  [AVISO] $($editor.Name) nao encontrado no PATH" -ForegroundColor DarkYellow
        continue
    }

    Write-Host ""
    Write-Host "  $($editor.Name):" -ForegroundColor Cyan

    foreach ($id in $extensions) {
        Write-Host "    Instalando $id..." -ForegroundColor Gray
        & $editor.Command --install-extension $id --force 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "    [OK] $id" -ForegroundColor Green
        }
        else {
            Write-Host "    [ERRO] $id" -ForegroundColor Red
        }
    }
}
