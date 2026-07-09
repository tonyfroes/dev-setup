$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$ConfigPath = Join-Path $RepoRoot "windows\config\packages.json"

. (Join-Path $PSScriptRoot "lib\common.ps1")

Write-Host ""
Write-Host "Dev Setup — Atualização (Windows)" -ForegroundColor White
Write-Host "Repositório: $RepoRoot" -ForegroundColor Gray

Write-Step "1/4 Verificando pré-requisitos"

if (-not (Test-WingetAvailable)) {
    exit 1
}
Write-Ok "winget disponível."

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Warn "git não encontrado — pulando atualização do repositório."
}
else {
    Write-Step "2/4 Atualizando repositório dev-setup"
    Write-Host "  Executando git pull..." -ForegroundColor Cyan

    $gitOutput = git -C $RepoRoot pull 2>&1
    $gitCode = $LASTEXITCODE

    if ($gitCode -ne 0) {
        Write-Err "git pull falhou (código $gitCode)."
        foreach ($line in ($gitOutput | Out-String).Trim() -split "`n") {
            if ($line.Trim()) {
                Write-Host "    $($line.Trim())" -ForegroundColor DarkRed
            }
        }
        exit 1
    }

    Write-Ok ($gitOutput | Out-String).Trim()
}

try {
    $packages = Get-DevPackages -ConfigPath $ConfigPath
    Write-Ok "$($packages.Count) pacote(s) de dev carregado(s) de packages.json."
}
catch {
    Write-Err $_.Exception.Message
    exit 1
}

Write-Step "3/4 Atualizando pacotes de dev"
$results = New-RunResults

foreach ($id in $packages) {
    Invoke-WingetPackage -Action upgrade -PackageId $id -Results $results
}

Write-RunSummary -Title "4/4 Resumo da atualização" -Results $results
