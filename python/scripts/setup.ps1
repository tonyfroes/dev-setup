$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$ToolsFile = Join-Path $RepoRoot "python\tools.txt"
$UvBin = Join-Path $env:USERPROFILE ".local\bin"

Write-Host ""
Write-Host "Python - Setup com uv" -ForegroundColor White

if (-not (Get-Command uv -ErrorAction SilentlyContinue)) {
    Write-Host "  Instalando uv..." -ForegroundColor Cyan
    irm https://astral.sh/uv/install.ps1 | iex

    if (Test-Path $UvBin) {
        $env:Path = "$UvBin;$env:Path"
    }
}

if (-not (Get-Command uv -ErrorAction SilentlyContinue)) {
    Write-Host "  [ERRO] uv nao encontrado apos instalacao. Reinicie o terminal." -ForegroundColor Red
    exit 1
}

Write-Host "  uv: $(uv --version)" -ForegroundColor Gray

foreach ($tool in Get-Content $ToolsFile) {
    $tool = $tool.Trim()
    if (-not $tool -or $tool.StartsWith("#")) { continue }

    Write-Host "  Instalando $tool..." -ForegroundColor Cyan
    uv tool install $tool --force 2>&1 | Out-Null

    if ($LASTEXITCODE -eq 0) {
        Write-Host "  [OK] $tool" -ForegroundColor Green
    }
    else {
        Write-Host "  [ERRO] $tool" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "  [OK] Setup concluido" -ForegroundColor Green
Write-Host "  Novo projeto: uv init nome && cd nome && uv add pacote" -ForegroundColor Gray
