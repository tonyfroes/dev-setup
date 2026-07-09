# Git

Configuração global do Git (`.gitconfig`).

## Arquivo

`git/.gitconfig` — identidade, aliases, editor, merge/diff tool.

## Antes de aplicar

Edite `name` e `email` em `.gitconfig`.

No Linux, troque `editor = code --wait` por `cursor --wait` se preferir Cursor.

## Aplicar

**Windows**

```powershell
cd git\scripts
.\apply.ps1
```

**Linux**

```bash
cd git/scripts
chmod +x apply.sh
./apply.sh
```

Copia para `~/.gitconfig` (com backup do arquivo anterior).

## Aliases incluídos

| Alias | Comando |
|-------|---------|
| `git st` | status resumido |
| `git lg` | log gráfico (15 commits) |
| `git co` | checkout |
| `git br` | branch |
| `git ci` | commit |
| `git last` | último commit + stat |
| `git unstage` | remove do stage |
| `git amend` | amend sem editar msg |

## Delta (opcional)

O config referencia `delta` como pager. Instale se quiser diffs coloridos:

```powershell
winget install jandedobbeleer.delta
```

```bash
sudo apt install git-delta
```

Se não tiver delta, remova ou comente a linha `pager = delta`.
