# Astra Mini S Environment Requirements

本文档补充记录这个工作区在 Ubuntu 22.04 + ROS 2 Humble 下跑通奥比中光 Astra Mini S 所需的系统环境、ROS 依赖和构建依赖。

关联文件：

- Python 依赖清单：`requirements.txt`
- 使用说明文档：`README_ASTRA_MINI_S.md`

## 1. 基础环境

- OS: Ubuntu 22.04
- ROS: ROS 2 Humble
- Build tool: `colcon`
- Visualization: `rviz2`
- Python: `python3`
- Device connection: USB 直连相机

建议先确认基础命令可用：

```bash
source /opt/ros/humble/setup.bash
ros2 --help
colcon --help
rviz2 --help
python3 --version
```

## 2. 工作区信息

- Workspace: `/home/koji/桌面/astra_ws`
- Main package: `src/astra_camera`
- Message package: `src/astra_camera_msgs`
- Verified approach: legacy `astra_camera`

## 3. 推荐安装顺序

### 3.1 安装 rosdep

如果系统里还没有 `rosdep`：

```bash
sudo apt update
sudo apt install -y python3-rosdep
sudo rosdep init
rosdep update
```

如果已经初始化过，只执行：

```bash
rosdep update
```

### 3.2 通过 rosdep 安装 ROS 依赖

在工作区根目录执行：

```bash
cd /home/koji/桌面/astra_ws
source /opt/ros/humble/setup.bash
rosdep install --from-paths src --ignore-src -r -y
```

这是首选方式，因为它会根据 `package.xml` 自动解析大部分 ROS 包依赖。

## 4. 手动补充的常见 apt 依赖

如果 rosdep 没有完整安装，或者要在新机器上手动补环境，可以安装以下常见依赖。

### 4.1 ROS 侧依赖

```bash
sudo apt update
sudo apt install -y \
  ros-humble-rclcpp \
  ros-humble-rclcpp-components \
  ros-humble-sensor-msgs \
  ros-humble-std-msgs \
  ros-humble-std-srvs \
  ros-humble-tf2 \
  ros-humble-tf2-ros \
  ros-humble-tf2-msgs \
  ros-humble-tf2-sensor-msgs \
  ros-humble-cv-bridge \
  ros-humble-image-transport \
  ros-humble-image-geometry \
  ros-humble-image-publisher \
  ros-humble-camera-info-manager \
  ros-humble-class-loader \
  ros-humble-ament-cmake \
  ros-humble-ament-index-cpp \
  ros-humble-builtin-interfaces \
  ros-humble-rosidl-default-generators \
  ros-humble-rosidl-default-runtime
```

### 4.2 系统库依赖

```bash
sudo apt update
sudo apt install -y \
  build-essential \
  cmake \
  pkg-config \
  libeigen3-dev \
  libopencv-dev \
  libgoogle-glog-dev \
  libuvc-dev
```

## 5. 关于 `magic_enum`

`src/astra_camera/CMakeLists.txt` 中显式使用了：

- `find_package(magic_enum REQUIRED)`

这意味着系统中还需要能被 CMake 找到 `magic_enum`。

不同环境的安装方式可能不同：

### 5.1 如果系统仓库中有包

优先尝试：

```bash
sudo apt update
sudo apt install -y magic-enum-dev
```

### 5.2 如果系统仓库没有

可以使用以下任一种方式：

- 手动安装到系统可搜索路径
- 用源码方式安装到 `/usr/local`
- 在 CMake 搜索路径里显式提供 `magic_enumConfig.cmake`

如果构建时报 `magic_enum` 找不到，优先排查这一项。

## 6. Python 依赖

本工作区的 Python 侧只用于辅助验证脚本，单独记录在：

- `requirements.txt`

当前内容为：

- `rclpy`
- `sensor_msgs`

注意：

- 这不是一个纯 Python 项目
- 不能只靠 `pip install -r requirements.txt` 跑通
- 关键依赖仍然来自 ROS 2 和系统库

## 7. 构建命令

环境装好后，在工作区执行：

```bash
cd /home/koji/桌面/astra_ws
source /opt/ros/humble/setup.bash
colcon build --symlink-install
source install/setup.bash
```

## 8. 启动前检查

建议在启动相机前检查：

```bash
source /opt/ros/humble/setup.bash
source /home/koji/桌面/astra_ws/install/setup.bash
ros2 pkg list | grep astra_camera
```

如果包存在，再继续启动：

```bash
cd /home/koji/桌面/astra_ws
./start_astra_camera.sh
```

## 9. 最小复现依赖结论

要在新机器上尽量少走弯路，最小建议是：

1. 安装 ROS 2 Humble
2. 安装 `rosdep`
3. 在工作区执行 `rosdep install --from-paths src --ignore-src -r -y`
4. 手动确认系统里有 `libuvc`、`glog`、`OpenCV`、`Eigen3`
5. 手动确认系统里有 `magic_enum`
6. 执行 `colcon build --symlink-install`

## 10. 当前已知风险

- `magic_enum` 是否能直接从 apt 获取，取决于当前系统软件源
- 启动脚本当前记录的方案是可用方案，但路径写法和当前工作区路径不完全一致
- 默认 `astra_mini.launch.py` 在这台机器上不如顶层脚本稳定
