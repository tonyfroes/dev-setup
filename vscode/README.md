# VS Code / Cursor

Configurações compartilhadas para VS Code e Cursor (mesmo formato).

## Arquivos

| Arquivo | Descrição |
|---------|-----------|
| `settings.json` | Preferências do editor |
| `extensions.json` | Extensões recomendadas |

## Aplicar configs

Copia `settings.json` e `extensions.json` para as pastas User de cada editor.

**Windows**

```powershell
cd vscode\scripts
.\apply.ps1
.\install-extensions.ps1
```

**Linux**

```bash
cd vscode/scripts
chmod +x apply.sh install-extensions.sh
./apply.sh
./install-extensions.sh
```

## Onde ficam os arquivos

| Editor | Windows | Linux |
|--------|---------|-------|
| VS Code | `%APPDATA%\Code\User\` | `~/.config/Code/User/` |
| Cursor | `%APPDATA%\Cursor\User\` | `~/.config/Cursor/User/` |

## Extensões incluídas

- EditorConfig, Prettier, ESLint
- Python + Ruff
- Docker, GitLens, Error Lens
- Material Icon Theme, Path Intellisense
- Auto Rename Tag, Tailwind CSS

## Personalizar

1. Edite `settings.json` ou `extensions.json` neste repo
2. Rode `apply.*` para copiar configs
3. Rode `install-extensions.*` para instalar novas extensões
