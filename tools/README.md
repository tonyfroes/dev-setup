# Tools

Scripts utilitários e atalho para aplicar todas as configs do repo.

## Aplicar tudo

Roda os scripts de configuração de cada módulo em sequência.

**Windows**

```powershell
cd tools\scripts
.\apply-all.ps1
```

**Linux**

```bash
cd tools/scripts
chmod +x apply-all.sh
./apply-all.sh
```

Ordem de execução:

1. Git (`.gitconfig`)
2. Terminal (WT / shell)
3. VS Code / Cursor (settings + extensions)
4. Python (uv + tools globais)

## Scripts individuais

| Módulo | Windows | Linux |
|--------|---------|-------|
| Git | `git/scripts/apply.ps1` | `git/scripts/apply.sh` |
| Terminal | `terminal/scripts/apply.ps1` | `terminal/scripts/apply.sh` |
| VS Code | `vscode/scripts/apply.ps1` | `vscode/scripts/apply.sh` |
| Extensões | `vscode/scripts/install-extensions.ps1` | `vscode/scripts/install-extensions.sh` |
| Python | `python/scripts/setup.ps1` | `python/scripts/setup.sh` |
| Pacotes OS | `windows/scripts/install.ps1` | `linux/scripts/install.sh` |

## Outros

| Script | Descrição |
|--------|-----------|
| `status.ps1` / `status.sh` | Verifica se ferramentas do stack estão no PATH |
