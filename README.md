# Astra Mini S ROS 2 Workspace

奥比中光 Astra Mini S 在 ROS 2 Humble 下的独立工作区仓库，包含驱动源码、启动脚本、依赖说明和基础验证脚本。

## Contents

- Detailed setup guide: `README_ASTRA_MINI_S.md`
- Python dependencies: `requirements.txt`
- System and ROS dependencies: `requirements-system.md`

## Quick Start

```bash
cd /home/koji/桌面/astra-mini-s-ros2
source /opt/ros/humble/setup.bash
source install/setup.bash
./start_astra_camera.sh
```

Open a second terminal for RViz:

```bash
cd /home/koji/桌面/astra-mini-s-ros2
./start_astra_rviz.sh
```

## Notes

- Verified working driver: legacy `astra_camera`
- Recommended point cloud topic: `/camera/depth/points`
- Recommended RViz fixed frame: `camera_depth_optical_frame`

For full environment preparation, startup steps, verification, and troubleshooting, see `README_ASTRA_MINI_S.md`.
