# Python

Setup com [uv](https://docs.astral.sh/uv/) — gerenciador rápido de Python, venvs e pacotes.

## Arquivos

| Arquivo | Descrição |
|---------|-----------|
| `tools.txt` | Ferramentas CLI globais (`uv tool install`) |
| `pyproject.toml` | Template de referência para novos projetos |

## Setup

Instala o `uv` (se necessário) e as ferramentas globais.

**Windows**

```powershell
cd python\scripts
.\setup.ps1
```

**Linux**

```bash
cd python/scripts
chmod +x setup.sh
./setup.sh
```

## Por projeto (uv)

```bash
uv init meu-projeto
cd meu-projeto

uv add requests          # adiciona dependencia
uv add --dev pytest ruff   # dev dependencies

uv sync                    # instala tudo do lock
uv run python main.py      # roda no ambiente do projeto
uv run pytest              # roda comando no ambiente

uv lock                    # atualiza uv.lock
```

Projeto existente com `requirements.txt`:

```bash
uv init
uv add -r requirements.txt
uv sync
```

## Ferramentas globais (tools.txt)

| Pacote | Uso |
|--------|-----|
| ruff | linter + formatter |
| ipython | REPL |
| httpie | HTTP CLI |

Instaladas via `uv tool install` (isoladas, sem conflito).

## Comandos uv uteis

```bash
uv python install 3.14     # instala versao do Python
uv python pin 3.14         # fixa versao no projeto
uv venv                    # cria .venv (uv gerencia)
uv pip install pacote      # pip compativel, mas prefira uv add
uv tool list               # ferramentas globais instaladas
uv tool upgrade --all        # atualiza tools globais
```

## Integracao com editor

Ruff como formatter em `vscode/settings.json`.

Interprete no projeto: selecione `.venv/bin/python` (Linux) ou `.venv\Scripts\python.exe` (Windows) apos `uv sync`.
