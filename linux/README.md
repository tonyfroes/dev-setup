# Linux Dev Setup

Instala e atualiza ferramentas de desenvolvimento em distros baseadas em Debian/Ubuntu (Zorin, Ubuntu, etc.).

## Pré-requisitos

- Distro Debian/Ubuntu (testado em Zorin)
- `apt`, `curl`, `sudo`, `python3`
- Acesso `sudo` para pacotes do sistema

## Pacotes

Lista em `config/packages.json`:

| Ferramenta | Método |
|------------|--------|
| Git | apt |
| Node.js LTS | NodeSource |
| Python + pip + venv | apt |
| Docker | repositório oficial |
| VS Code | repositório Microsoft |
| Cursor | repositório APT oficial |
| Oh My Posh | script oficial |
| Bruno | .deb (GitHub releases) |

Stack equivalente ao [setup Windows](../windows/README.md).

## Uso

```bash
cd linux/scripts
chmod +x install.sh update.sh zorin.sh lib/common.sh

# Zorin
./zorin.sh

# qualquer Debian/Ubuntu
./install.sh
```

Atualizar repositório + pacotes:

```bash
cd linux/scripts
./update.sh
```

## Saída do script

- Etapas numeradas (`==>`)
- `[OK]` sucesso
- `[AVISO]` já instalado / sem atualização
- `[ERRO]` falha com código e detalhes
- Resumo final com contagem de sucesso, ignorados e falhas

Se houver falhas, o script termina com código `1`.

## Observações

- **Docker**: após instalar, reinicie a sessão para usar sem `sudo` (grupo `docker`).
- **Oh My Posh**: instalado em `~/.local/bin` — adicione ao `PATH` se necessário.
- **Cursor / VS Code**: repositórios APT são configurados automaticamente na primeira instalação.

## Adicionar ou remover pacotes

Edite `config/packages.json` na chave `dev`. Cada item tem:

```json
{ "id": "git", "type": "apt", "packages": ["git"] }
```

Tipos suportados: `apt`, `nodejs`, `docker`, `vscode`, `cursor`, `oh-my-posh`, `bruno`.

Depois rode `install.sh` ou `update.sh`.

## Estrutura

```
linux/
├── config/packages.json
└── scripts/
    ├── install.sh
    ├── update.sh
    ├── zorin.sh
    └── lib/common.sh
```
