#!/usr/bin/env bash
set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source /opt/ros/humble/setup.bash
source "${SCRIPT_DIR}/install/setup.bash"

cleanup() {
  if [ -n "${PC2_PID:-}" ] && kill -0 "${PC2_PID}" 2>/dev/null; then
    kill "${PC2_PID}" 2>/dev/null || true
  fi
  if [ -n "${PC1_PID:-}" ] && kill -0 "${PC1_PID}" 2>/dev/null; then
    kill "${PC1_PID}" 2>/dev/null || true
  fi
  if [ -n "${CAM_PID:-}" ] && kill -0 "${CAM_PID}" 2>/dev/null; then
    kill "${CAM_PID}" 2>/dev/null || true
  fi
}

trap cleanup EXIT INT TERM

ros2 component standalone astra_camera astra_camera::OBCameraNodeFactory \
  -n camera \
  --node-namespace /camera \
  -p color_width:=640 \
  -p color_height:=480 \
  -p color_fps:=30 \
  -p enable_color:=false \
  -p ir_width:=640 \
  -p ir_height:=480 \
  -p ir_fps:=30 \
  -p enable_ir:=true \
  -p depth_width:=640 \
  -p depth_height:=480 \
  -p depth_fps:=30 \
  -p enable_depth:=true \
  -p depth_align:=false \
  -p serial_number:="" \
  -p number_of_devices:=1 \
  -p depth_scale:=1 \
  -p publish_tf:=true \
  -p tf_publish_rate:=10.0 \
  -p reconnect_timeout:=6.0 &
CAM_PID=$!

sleep 5

ros2 component standalone astra_camera astra_camera::PointCloudXyzNode \
  -n point_cloud_xyz \
  --node-namespace /camera &
PC1_PID=$!

ros2 component standalone astra_camera astra_camera::PointCloudXyzrgbNode \
  -n point_cloud_xyzrgb \
  --node-namespace /camera &
PC2_PID=$!

wait "${CAM_PID}"
