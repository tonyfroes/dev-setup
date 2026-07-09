$commands = @(
    @{ Name = "git"; Cmd = "git" },
    @{ Name = "node"; Cmd = "node" },
    @{ Name = "npm"; Cmd = "npm" },
    @{ Name = "python"; Cmd = "python" },
    @{ Name = "uv"; Cmd = "uv" },
    @{ Name = "docker"; Cmd = "docker" },
    @{ Name = "distrobox"; Cmd = "distrobox" },
    @{ Name = "code"; Cmd = "code" },
    @{ Name = "cursor"; Cmd = "cursor" },
    @{ Name = "winget"; Cmd = "winget" },
    @{ Name = "oh-my-posh"; Cmd = "oh-my-posh" }
)

Write-Host ""
Write-Host "Dev Setup - Status das ferramentas" -ForegroundColor White

foreach ($item in $commands) {
    $found = Get-Command $item.Cmd -ErrorAction SilentlyContinue
    if ($found) {
        $ver = try { & $item.Cmd --version 2>&1 | Select-Object -First 1 } catch { "" }
        Write-Host "  [OK] $($item.Name) $ver" -ForegroundColor Green
    }
    else {
        Write-Host "  [--] $($item.Name) nao encontrado" -ForegroundColor DarkYellow
    }
}
