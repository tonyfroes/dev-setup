# ROS 2 Humble (Distrobox)

Ambiente ROS 2 Humble isolado em [Distrobox](https://github.com/89luca89/distrobox), usando Ubuntu 22.04 — sem poluir o host (ex.: Zorin 17 / Ubuntu 24.04).

## Por que Distrobox?

ROS 2 Humble exige **Ubuntu 22.04 (Jammy)**. Em distros mais novas, o caminho mais limpo é um container integrado ao sistema:

- Home e projetos compartilhados com o host
- GUI (RViz, Gazebo) via host
- Terminal nativo com `distrobox enter`

## Pré-requisitos

- Linux ou **WSL2**
- `podman` ou `docker` (o script instala podman se faltar)
- `sudo`

Recomendado: rode `linux/scripts/install.sh` antes (instala Docker).

## Setup

```bash
cd ros2/scripts
chmod +x install.sh enter.sh status.sh destroy.sh lib/common.sh
./install.sh
```

Etapas do `install.sh`:

1. Verifica podman/docker + distrobox
2. Cria container `ros2-humble` (Ubuntu 22.04)
3. Instala `ros-humble-desktop` + colcon + rosdep
4. Configura `.bashrc` dentro do container

## Uso diário

```bash
cd ros2/scripts
./enter.sh              # shell com ROS sourced
./status.sh             # verifica container e ROS
```

Dentro do container:

```bash
mkdir -p ~/ros2_ws/src
cd ~/ros2_ws
colcon build
source install/setup.bash
ros2 run demo_nodes_cpp talker
```

Workspace padrão: `~/ros2_ws` (no host e no container — mesmo diretório).

## Configuração

`config/distrobox.env`:

| Variável | Padrão | Descrição |
|----------|--------|-----------|
| `CONTAINER_NAME` | `ros2-humble` | Nome do container |
| `CONTAINER_IMAGE` | `ubuntu:22.04` | Imagem base |
| `ROS_DISTRO` | `humble` | Distribuição ROS |
| `ROS_PACKAGE` | `ros-humble-desktop` | Metapacote ROS |

Para instalação mínima, troque para `ros-humble-ros-base`.

## WSL2

1. Instale Docker Desktop com backend WSL2 **ou** podman no WSL
2. Rode `./install.sh` dentro do WSL
3. Para GUI: configure WSLg (Windows 11) ou X server

Se usar Docker:

```bash
export DBX_CONTAINER_MANAGER=docker
./install.sh
```

## Remover

```bash
./destroy.sh
```

## Estrutura

```
ros2/
├── README.md
├── config/distrobox.env
├── distrobox/setup-inside.sh   # roda dentro do container
└── scripts/
    ├── install.sh
    ├── enter.sh
    ├── status.sh
    ├── destroy.sh
    └── lib/common.sh
```

## Troubleshooting

**Permissão docker**

```bash
sudo usermod -aG docker $USER
# reinicie a sessao
```

**ROS não encontrado após enter**

```bash
source /opt/ros/humble/setup.bash
```

**Reinstalar ROS no container**

```bash
distrobox enter ros2-humble -- rm -f ~/.config/dev-setup/ros2-humble.ready
./install.sh
```
