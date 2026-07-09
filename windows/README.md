# Windows Dev Setup

Instala e atualiza ferramentas de desenvolvimento via [winget](https://learn.microsoft.com/windows/package-manager/winget/).

## Pré-requisitos

- Windows 10/11
- [App Installer](https://apps.microsoft.com/detail/9nblggh4nns1) (winget)
- PowerShell 5.1+

## Pacotes

Lista em `config/packages.json`:

| Ferramenta | ID winget |
|------------|-----------|
| Git | `Git.Git` |
| Node.js LTS | `OpenJS.NodeJS.LTS` |
| Python 3.14 | `Python.Python.3.14` |
| Python Launcher | `Python.Launcher` |
| Docker Desktop | `Docker.DockerDesktop` |
| Cursor | `Anysphere.Cursor` |
| VS Code | `Microsoft.VisualStudioCode` |
| Windows Terminal | `Microsoft.WindowsTerminal` |
| Oh My Posh | `JanDeDobbeleer.OhMyPosh` |
| Bruno | `Bruno.Bruno` |
| PowerToys | `Microsoft.PowerToys` |

## Uso

```powershell
cd windows\scripts
.\install.ps1
```

Atualizar repositório + pacotes:

```powershell
cd windows\scripts
.\update.ps1
```

## Saída do script

- Etapas numeradas (`==>`)
- `[OK]` sucesso
- `[AVISO]` já instalado / sem atualização
- `[ERRO]` falha com código e detalhes do winget
- Resumo final com contagem de sucesso, ignorados e falhas

Se houver falhas, o script termina com código `1`.

## Adicionar ou remover pacotes

Edite `config/packages.json` na chave `dev` e rode `install.ps1` ou `update.ps1`.

Para descobrir IDs instalados:

```powershell
winget list --source winget
winget export -o packages.winget.json
```

## Estrutura

```
windows/
├── config/packages.json
└── scripts/
    ├── install.ps1
    ├── update.ps1
    └── lib/common.ps1
```
