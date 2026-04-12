# 奥比中光 Astra Mini S 在 ROS 2 Humble 下跑通说明

仓库首页说明见 `README.md`，本文档保留完整环境准备、启动流程、验证方法和排障记录。

这是一个可独立使用的 Astra Mini S ROS 2 工作区仓库，包含驱动源码、启动脚本、依赖说明和基础验证脚本，目标是让这套环境可以在新机器上复现并直接运行。

当前公开仓库目录默认按下面路径举例：`/home/koji/桌面/astra-mini-s-ros2`。

## 0. 依赖说明入口

这个工作区的依赖说明分成两部分：

- Python 依赖：`requirements.txt`
- 系统/ROS/构建依赖：`requirements-system.md`

如果你是在新机器上完整复现环境，请同时参考这两份文件，不要只看 `requirements.txt`。

## 1. 工作区说明

- 工作区路径：`/home/koji/桌面/astra-mini-s-ros2`
- ROS 版本：`ROS 2 Humble`
- 当前可用驱动：`src/astra_camera`
- 消息包：`src/astra_camera_msgs`
- 当前确认可用的方案：旧版 `astra_camera`
- 当前未采用的方案：`orbbec_camera`

说明：这个工作区最终跑通时使用的是旧版 `astra_camera` 包，而不是新版 `orbbec_camera`。在这台机器上，新版方案没有成功把设备拉起。

## 2. 已验证可用的数据

已经验证过以下 topic 可以正常发布：

- `/camera/depth/image_raw`
- `/camera/depth/camera_info`
- `/camera/depth/points`
- `/camera/depth/color/points`
- `/camera/ir/image_raw`
- `/camera/color/image_raw`

其中当前最稳定、最适合直接在 RViz 里看的点云 topic 是：`/camera/depth/points`

## 3. 目录中的关键文件

- `start_astra_camera.sh`：启动相机节点和点云节点
- `start_astra_rviz.sh`：使用现成 RViz 配置打开可视化
- `start_astra_all.sh`：相机和 RViz 一起启动
- `probe_pointcloud.py`：检查是否真的收到了深度图和点云
- `src/astra_camera/params/astra_mini_params.yaml`：Astra Mini S 的参数模板
- `src/astra_camera/rviz/pointcloud.rviz`：已验证可用的 RViz 配置

## 4. 环境要求

### 4.1 系统环境

- Ubuntu 22.04
- ROS 2 Humble
- 已安装 `colcon`
- 已安装 RViz 2
- USB 正常连接相机

### 4.2 ROS 包依赖

`astra_camera` 包在 `package.xml` 和 `CMakeLists.txt` 中依赖了这些关键组件：

- `ament_cmake`
- `rclcpp`
- `rclcpp_components`
- `sensor_msgs`
- `std_msgs`
- `std_srvs`
- `tf2`
- `tf2_ros`
- `tf2_msgs`
- `tf2_sensor_msgs`
- `cv_bridge`
- `image_transport`
- `image_geometry`
- `image_publisher`
- `class_loader`
- `camera_info_manager`
- `Eigen3`
- `OpenCV`
- `glog`
- `libuvc`
- `magic_enum`

### 4.3 Python 依赖

本工作区里额外使用到的 Python 依赖很少，主要是：

- `rclpy`
- `sensor_msgs`

这部分只记录在 `requirements.txt` 中。

注意：`requirements.txt` 只包含 Python 辅助脚本依赖，不包含 apt、rosdep、ROS 包和系统库依赖。完整环境要求请同时查看 `requirements-system.md`。

## 5. 建议安装方式

如果是全新机器，建议按下面顺序准备环境。

### 5.1 安装 ROS 2 基础环境

先确保系统已经安装 ROS 2 Humble，并且下面命令存在：

```bash
source /opt/ros/humble/setup.bash
ros2 --help
colcon --help
rviz2 --help
```

### 5.2 安装工作区构建依赖

进入工作区后安装依赖：

```bash
cd /home/koji/桌面/astra-mini-s-ros2
source /opt/ros/humble/setup.bash
rosdep install --from-paths src --ignore-src -r -y
```

如果有个别包 rosdep 没拉全，可以手动补这些常见系统包：

```bash
sudo apt update
sudo apt install -y \
  ros-humble-cv-bridge \
  ros-humble-image-transport \
  ros-humble-image-geometry \
  ros-humble-image-publisher \
  ros-humble-camera-info-manager \
  ros-humble-tf2-sensor-msgs \
  ros-humble-rclcpp-components \
  libgoogle-glog-dev \
  libuvc-dev \
  libeigen3-dev
```

如果你的系统仓库里没有 `magic_enum`，需要额外安装该开发包，或者按系统环境自行提供给 CMake。

### 5.3 构建工作区

```bash
cd /home/koji/桌面/astra-mini-s-ros2
source /opt/ros/humble/setup.bash
colcon build --symlink-install
source install/setup.bash
```

## 6. 启动方式

### 6.1 只启动相机

```bash
cd /home/koji/桌面/astra-mini-s-ros2
./start_astra_camera.sh
```

这个脚本会启动：

- `astra_camera::OBCameraNodeFactory`
- `astra_camera::PointCloudXyzNode`
- `astra_camera::PointCloudXyzrgbNode`

当前脚本中实际启用的主要参数是：

- `enable_color:=false`
- `enable_ir:=true`
- `enable_depth:=true`
- `depth_width:=640`
- `depth_height:=480`
- `depth_fps:=30`
- `ir_width:=640`
- `ir_height:=480`
- `ir_fps:=30`
- `publish_tf:=true`

也就是说，当前主要是以 IR + 深度 + 点云为主来跑通设备。

### 6.2 启动 RViz

打开第二个终端后执行：

```bash
cd /home/koji/桌面/astra-mini-s-ros2
./start_astra_rviz.sh
```

### 6.3 一次性全部启动

```bash
cd /home/koji/桌面/astra-mini-s-ros2
./start_astra_all.sh
```

## 7. 如何确认已经跑通

### 7.1 查看 topic

```bash
source /opt/ros/humble/setup.bash
source /home/koji/桌面/astra-mini-s-ros2/install/setup.bash
ros2 topic list | grep camera
```

重点确认这些 topic 存在：

- `/camera/depth/image_raw`
- `/camera/depth/points`
- `/camera/ir/image_raw`

### 7.2 查看某个 topic 是否持续发布

```bash
ros2 topic hz /camera/depth/image_raw
ros2 topic hz /camera/depth/points
```

### 7.3 使用探测脚本验证深度图和点云

在相机启动后，另开终端执行：

```bash
cd /home/koji/桌面/astra-mini-s-ros2
source /opt/ros/humble/setup.bash
source install/setup.bash
python3 probe_pointcloud.py
```

正常情况下会打印一个字典，至少应关注这些字段：

- `pointcloud_received: True`
- `depth_received: True`
- `finite_points_in_first5000` 大于 0
- `depth_nonzero_in_sample` 大于 0

这说明深度数据和点云数据都真正出来了，不只是 topic 名字存在。

## 8. RViz 使用说明

当前已验证可用的 RViz 配置文件是：

- `src/astra_camera/rviz/pointcloud.rviz`

这个配置里已经确认过以下设置可正常显示：

- Fixed Frame：`camera_depth_optical_frame`
- PointCloud2 topic：`/camera/depth/points`
- PointCloud2 的 `Color Transformer`：`AxisColor`

注意事项：

- 使用 `/camera/depth/points` 时，不要手动强制改成 `RGB8`
- 如果强行把点云显示方式切到不匹配的 RGB 格式，RViz 里可能会看不到点云
- 当前最稳妥的选择就是直接加载已有 RViz 配置文件

## 9. 为什么不用默认 launch 文件

仓库里原本有：

- `src/astra_camera/launch/astra_mini.launch.py`

它使用的是 composable container 方式启动。当前这台机器上曾出现过一种情况：容器进程起来了，但相机组件没有真正加载完成，最终表现为只有容器在跑，相机没有正常出图。

因此这里改用顶层脚本，通过 `ros2 component standalone` 分别启动：

- 相机节点
- XYZ 点云节点
- XYZRGB 点云节点

这套方式在当前机器上更稳定，也就是现在实际跑通的方案。

## 10. 常见问题

### 10.1 插拔 USB 后设备没起来

现象：

- topic 消失
- RViz 没图
- 节点没有重新连上相机

处理方式：

1. 关闭当前相机脚本
2. 重新插好相机 USB
3. 重新执行 `./start_astra_camera.sh`

### 10.2 RViz 打开了但没有点云

优先检查：

1. Fixed Frame 是否是 `camera_depth_optical_frame`
2. PointCloud2 订阅的话题是否是 `/camera/depth/points`
3. 是否错误地把颜色模式改成了 `RGB8`
4. `/camera/depth/points` 是否真的在发布

### 10.3 只有容器，没有相机数据

如果你直接用 `astra_mini.launch.py` 后出现这个问题，改用本文档里的脚本启动方式。

### 10.4 彩色图像不是当前主路径

当前启动脚本里 `enable_color:=false`，所以这套已验证方案并不是以 RGB 图像为主要目标，而是优先保证：

- 深度图
- IR 图
- 点云

如果后面要重新启用彩色流，可以再单独调整参数验证。

## 11. 快速复现流程

如果环境已经装好，最短路径如下：

```bash
cd /home/koji/桌面/astra-mini-s-ros2
source /opt/ros/humble/setup.bash
source install/setup.bash
./start_astra_camera.sh
```

第二个终端：

```bash
cd /home/koji/桌面/astra-mini-s-ros2
./start_astra_rviz.sh
```

第三个终端可选验证：

```bash
cd /home/koji/桌面/astra-mini-s-ros2
source /opt/ros/humble/setup.bash
source install/setup.bash
python3 probe_pointcloud.py
```

## 12. 当前结论

- Astra Mini S 已经在这个工作区跑通
- 当前稳定方案基于旧版 `astra_camera`
- 当前稳定显示方案使用 `/camera/depth/points`
- 当前推荐启动方式是顶层 shell 脚本，不是默认 composable launch
