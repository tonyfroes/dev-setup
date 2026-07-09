$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$ConfigPath = Join-Path $RepoRoot "windows\config\packages.json"

. (Join-Path $PSScriptRoot "lib\common.ps1")

Write-Host ""
Write-Host "Dev Setup — Instalação (Windows)" -ForegroundColor White
Write-Host "Repositório: $RepoRoot" -ForegroundColor Gray

Write-Step "1/3 Verificando pré-requisitos"

if (-not (Test-WingetAvailable)) {
    exit 1
}
Write-Ok "winget disponível."

try {
    $packages = Get-DevPackages -ConfigPath $ConfigPath
    Write-Ok "$($packages.Count) pacote(s) de dev carregado(s) de packages.json."
}
catch {
    Write-Err $_.Exception.Message
    exit 1
}

Write-Step "2/3 Instalando pacotes de dev"
$results = New-RunResults

foreach ($id in $packages) {
    Invoke-WingetPackage -Action install -PackageId $id -Results $results
}

Write-RunSummary -Title "3/3 Resumo da instalação" -Results $results
