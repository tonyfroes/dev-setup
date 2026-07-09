# Python (uv)

```bash
uv init projeto && cd projeto    # novo projeto
uv add requests                  # dependencia
uv add --dev pytest ruff         # dev deps
uv sync                          # instala do lock
uv run python main.py            # executa no ambiente
uv run pytest

uv python install 3.14           # instala Python
uv python pin 3.14               # fixa versao no projeto
uv lock && uv sync               # atualiza lock

uv tool install ruff             # tool global
uv tool list
uv tool upgrade --all
```
