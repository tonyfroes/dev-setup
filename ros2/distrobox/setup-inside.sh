#!/usr/bin/env bash
set -euo pipefail

ROS_DISTRO="${ROS_DISTRO:-humble}"
ROS_PACKAGE="${ROS_PACKAGE:-ros-humble-desktop}"
MARKER="/home/${USER}/.config/dev-setup/ros2-${ROS_DISTRO}.ready"

write_ok() { echo "  [OK] $1"; }
write_step() { echo ""; echo "==> $1"; }
write_err() { echo "  [ERRO] $1" >&2; }

if [[ -f "$MARKER" ]] && [[ -f "/opt/ros/${ROS_DISTRO}/setup.bash" ]]; then
  write_ok "ROS 2 ${ROS_DISTRO} ja configurado."
  exit 0
fi

write_step "Configurando locale"
sudo apt-get update -qq
sudo apt-get install -y -qq locales software-properties-common curl gnupg lsb-release
sudo locale-gen en_US en_US.UTF-8
sudo update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

write_step "Adicionando repositorio ROS 2"
sudo add-apt-repository -y universe
sudo curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
  -o /usr/share/keyrings/ros-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(. /etc/os-release && echo "$UBUNTU_CODENAME") main" |
  sudo tee /etc/apt/sources.list.d/ros2.list >/dev/null

write_step "Instalando ${ROS_PACKAGE}"
sudo apt-get update -qq
sudo apt-get install -y -qq \
  "$ROS_PACKAGE" \
  python3-argcomplete \
  python3-colcon-common-extensions \
  python3-rosdep \
  python3-vcstool

write_step "Configurando rosdep"
if [[ ! -f /etc/ros/rosdep/sources.list.d/20-default.list ]]; then
  sudo rosdep init || true
fi
rosdep update || true

write_step "Configurando shell"
ROS_SOURCE="source /opt/ros/${ROS_DISTRO}/setup.bash"
BASHRC="${HOME}/.bashrc"
SNIPPET="# dev-setup ros2 ${ROS_DISTRO}"

if ! grep -q "$SNIPPET" "$BASHRC" 2>/dev/null; then
  {
    echo ""
    echo "$SNIPPET"
    echo "$ROS_SOURCE"
    echo "[[ -f ~/ros2_ws/install/setup.bash ]] && source ~/ros2_ws/install/setup.bash"
  } >>"$BASHRC"
fi

mkdir -p "$(dirname "$MARKER")"
touch "$MARKER"
write_ok "ROS 2 ${ROS_DISTRO} pronto em /opt/ros/${ROS_DISTRO}"
