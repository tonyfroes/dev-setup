# Terminal

Configuração de Windows Terminal, Oh My Posh e shell.

## Arquivos

| Arquivo | Descrição |
|---------|-----------|
| `windows/settings.json` | Perfis do Windows Terminal |
| `oh-my-posh.omp.json` | Tema do prompt (Oh My Posh) |
| `shell/Microsoft.PowerShell_profile.ps1` | Perfil PowerShell |
| `shell/.bashrc.snippet` | Snippet para adicionar ao `.bashrc` (Linux) |

## Aplicar

**Windows**

```powershell
cd terminal\scripts
.\apply.ps1
```

**Linux**

```bash
cd terminal/scripts
chmod +x apply.sh
./apply.sh
```

## Windows Terminal

O script copia `windows/settings.json` para:

```
%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json
```

Se o caminho do pacote for diferente, edite `apply.ps1`.

Requer [CaskaydiaCove Nerd Font](https://www.nerdfonts.com/font-downloads) instalada para ícones no prompt.

## Oh My Posh

O tema é referenciado no perfil PowerShell / bash. Para testar:

```powershell
oh-my-posh init pwsh --config "$env:USERPROFILE\dev-setup\terminal\oh-my-posh.omp.json" | Invoke-Expression
```

Ajuste o caminho se o repo estiver em outro local.

## Linux

O `apply.sh` adiciona o snippet ao `~/.bashrc` (se ainda não existir) e configura Oh My Posh.

Para Zsh, adapte manualmente a partir do snippet bash.
