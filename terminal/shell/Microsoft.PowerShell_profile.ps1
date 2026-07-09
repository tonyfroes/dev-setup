$DevSetupRoot = "__DEV_SETUP_ROOT__"
$OmpConfig = Join-Path $DevSetupRoot "terminal\oh-my-posh.omp.json"

if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh init pwsh --config $OmpConfig | Invoke-Expression
}

Set-Alias -Name g -Value git -Option AllScope -ErrorAction SilentlyContinue
Set-Alias -Name d -Value docker -Option AllScope -ErrorAction SilentlyContinue

function dev-setup {
    Set-Location $DevSetupRoot
}
