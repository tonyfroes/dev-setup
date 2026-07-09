# ROS 2 Humble

```bash
# distrobox (host)
cd ros2/scripts && ./enter.sh
./status.sh

# workspace
mkdir -p ~/ros2_ws/src && cd ~/ros2_ws
colcon build
colcon build --packages-select meu_pacote
source install/setup.bash

# nos / topics
ros2 node list
ros2 topic list
ros2 topic echo /chatter
ros2 run demo_nodes_cpp talker
ros2 run demo_nodes_cpp listener

# pacotes
ros2 pkg list | grep meu
rosdep install --from-paths src --ignore-src -r -y

# launch
ros2 launch pkg launch_file.py
```
