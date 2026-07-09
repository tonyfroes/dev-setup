<div align="center">

# dev-setup

**Ambiente de desenvolvimento reproduzível — Windows & Linux, um comando de cada vez.**

Clone. Instala. Configura. Codifica.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Windows](https://img.shields.io/badge/OS-Windows-0078D4?logo=windows)](windows/README.md)
[![Linux](https://img.shields.io/badge/OS-Linux-FCC624?logo=linux)](linux/README.md)

</div>

---

## O que é

Repo pessoal que automatiza tudo que uso no dia a dia: pacotes do sistema, editor, terminal, git, Python, ROS 2 e cheatsheets. A ideia é clonar em uma máquina nova, rodar os scripts de instalação e configuração, e sair com o ambiente pronto — sem lembrar de dezenas de passos manuais.

O fluxo é simples: clona o repositório, instala os pacotes do sistema (winget no Windows, apt no Linux), aplica as configs com um comando (`apply-all`), ajusta o `.gitconfig` com seu nome e email, e opcionalmente sobe o ROS 2 Humble via Distrobox se for trabalhar com robótica.

---

## Stack

| | Ferramenta | Papel |
|---|------------|-------|
| 🔧 | **Git** | versionamento |
| 🟢 | **Node.js LTS** | JS / TS |
| 🐍 | **Python + uv** | scripts, backend, automação |
| 🐳 | **Docker** | containers |
| 🤖 | **ROS 2 Humble** | robótica (Distrobox) |
| ✨ | **Cursor** | editor principal |
| 📝 | **VS Code** | editor secundário |
| 💻 | **Oh My Posh** | prompt |
| 🌐 | **Bruno** | HTTP client |
| 🪟 | *Windows extras* | Terminal, PowerToys |

---

## Deploy — máquina nova

### Windows

```powershell
git clone https://github.com/tonyfroes/dev-setup.git
cd dev-setup

# 1. Pacotes (winget)
.\windows\scripts\install.ps1

# 2. Configs (git, terminal, editor, python)
.\tools\scripts\apply-all.ps1

# 3. Git — edite name/email antes
notepad git\.gitconfig
.\git\scripts\apply.ps1

# 4. Verificar
.\tools\scripts\status.ps1
```

### Linux (Zorin / Ubuntu)

```bash
git clone https://github.com/tonyfroes/dev-setup.git
cd dev-setup

# 1. Pacotes
chmod +x linux/scripts/*.sh linux/scripts/lib/common.sh
./linux/scripts/zorin.sh

# 2. Configs
chmod +x tools/scripts/*.sh
./tools/scripts/apply-all.sh

# 3. Git — edite name/email antes
nano git/.gitconfig
./git/scripts/apply.sh

# 4. Verificar
./tools/scripts/status.sh
```

### ROS 2 (opcional · só Linux)

```bash
chmod +x ros2/scripts/*.sh ros2/scripts/lib/common.sh
./ros2/scripts/install.sh
./ros2/scripts/enter.sh    # entrar no container
```

---

## Atualizar ambiente

```powershell
# Windows
.\windows\scripts\update.ps1
.\tools\scripts\apply-all.ps1
```

```bash
# Linux
./linux/scripts/update.sh
./tools/scripts/apply-all.sh
```

---

## Mapa do repositório

```
dev-setup/
│
├── windows/          winget · install + update
├── linux/            apt · Zorin/Ubuntu
├── vscode/           settings + extensions (VS Code & Cursor)
├── terminal/         Windows Terminal · Oh My Posh · shell
├── git/              .gitconfig global + aliases
├── python/           uv + tools globais
├── ros2/             ROS 2 Humble via Distrobox
├── tools/            apply-all · status
└── cheatsheets/      git · docker · npm · python · ros2
```

| Módulo | Comando principal | Docs |
|--------|-------------------|------|
| `windows/` | `install.ps1` | [→](windows/README.md) |
| `linux/` | `zorin.sh` | [→](linux/README.md) |
| `vscode/` | `apply.ps1` | [→](vscode/README.md) |
| `terminal/` | `apply.ps1` | [→](terminal/README.md) |
| `git/` | `apply.ps1` | [→](git/README.md) |
| `python/` | `setup.ps1` | [→](python/README.md) |
| `ros2/` | `install.sh` | [→](ros2/README.md) |
| `tools/` | `apply-all.ps1` | [→](tools/README.md) |
| `cheatsheets/` | — | [→](cheatsheets/README.md) |

---

## Scripts

Todos seguem o mesmo padrão de saída:

```
==> 2/3 Instalando pacotes de dev
  Instalando Git.Git...
  [OK]   concluído
  [AVISO] já instalado
  [ERRO]  falha + detalhes

==> 3/3 Resumo
  Sucesso: 5 | Ignorado: 6 | Falha: 0
```

Exit code `1` se houver falhas.

---

## Personalizar

**Pacotes OS** — edite `windows/config/packages.json` ou `linux/config/packages.json`.

**Editor / terminal / git** — edite os arquivos em cada pasta e rode o `apply` correspondente (ou `apply-all`).

Os scripts **não desinstalam** o que você remover das listas.

---

## Licença

[MIT](LICENSE) — Tony Froes © 2026
