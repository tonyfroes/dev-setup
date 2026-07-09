function Write-Step {
    param([string]$Message)
    Write-Host ""
    Write-Host "==> $Message" -ForegroundColor Yellow
}

function Write-Ok {
    param([string]$Message)
    Write-Host "  [OK] $Message" -ForegroundColor Green
}

function Write-Warn {
    param([string]$Message)
    Write-Host "  [AVISO] $Message" -ForegroundColor DarkYellow
}

function Write-Err {
    param([string]$Message)
    Write-Host "  [ERRO] $Message" -ForegroundColor Red
}

function Get-DevPackages {
    param([string]$ConfigPath)

    if (-not (Test-Path $ConfigPath)) {
        throw "Arquivo de pacotes não encontrado: $ConfigPath"
    }

    $config = Get-Content $ConfigPath -Raw | ConvertFrom-Json

    if (-not $config.dev -or $config.dev.Count -eq 0) {
        throw "Nenhum pacote definido em 'dev' em $ConfigPath"
    }

    return @($config.dev)
}

function Test-WingetAvailable {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        return $true
    }

    Write-Err "winget não encontrado no PATH."
    Write-Host "  Instale o App Installer pela Microsoft Store e tente novamente." -ForegroundColor Gray
    return $false
}

function Invoke-WingetPackage {
    param(
        [ValidateSet('install', 'upgrade')]
        [string]$Action,
        [string]$PackageId,
        [PSCustomObject]$Results
    )

    $verb = if ($Action -eq 'install') { 'Instalando' } else { 'Atualizando' }
    Write-Host "  $verb $PackageId..." -ForegroundColor Cyan

    $output = & winget $Action --id $PackageId -e `
        --accept-source-agreements `
        --accept-package-agreements `
        --disable-interactivity 2>&1

    $text = ($output | Out-String).Trim()
    $code = $LASTEXITCODE

    $alreadyDone = $text -match 'already installed|já instalado|No available upgrade|No applicable upgrade|nenhuma atualização'

    if ($code -eq 0 -or $code -eq -1978335189) {
        if ($alreadyDone) {
            Write-Warn "$PackageId — já instalado ou sem atualização disponível."
            $Results.Skipped += $PackageId
        }
        else {
            Write-Ok "$PackageId — $($Action) concluído."
            $Results.Success += $PackageId
        }
        return
    }

    Write-Err "$PackageId — falhou (código de saída: $code)."
    if ($text) {
        Write-Host "  Detalhes:" -ForegroundColor Gray
        foreach ($line in ($text -split "`n")) {
            if ($line.Trim()) {
                Write-Host "    $($line.Trim())" -ForegroundColor DarkRed
            }
        }
    }

    $Results.Failed += [PSCustomObject]@{
        Id     = $PackageId
        Action = $Action
        Code   = $code
        Detail = $text
    }
}

function Write-RunSummary {
    param(
        [string]$Title,
        [PSCustomObject]$Results
    )

    Write-Step $Title
    Write-Host "  Sucesso:  $($Results.Success.Count)" -ForegroundColor Green
    Write-Host "  Ignorado: $($Results.Skipped.Count)" -ForegroundColor DarkYellow
    Write-Host "  Falha:    $($Results.Failed.Count)" -ForegroundColor $(if ($Results.Failed.Count -gt 0) { 'Red' } else { 'Gray' })

    if ($Results.Failed.Count -gt 0) {
        Write-Host ""
        Write-Host "  Pacotes com falha:" -ForegroundColor Red
        foreach ($item in $Results.Failed) {
            Write-Host "    - $($item.Id) ($($item.Action), código $($item.Code))" -ForegroundColor Red
        }
    }

    if ($Results.Failed.Count -gt 0) {
        exit 1
    }
}

function New-RunResults {
    [PSCustomObject]@{
        Success = [System.Collections.Generic.List[string]]@()
        Skipped = [System.Collections.Generic.List[string]]@()
        Failed  = [System.Collections.Generic.List[object]]@()
    }
}
