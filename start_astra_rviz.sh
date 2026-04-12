#!/usr/bin/env bash
set -eo pipefail

SCRIPT_DIR="/home/koji/astra_ws"

source /opt/ros/humble/setup.bash
source "${SCRIPT_DIR}/install/setup.bash"

exec rviz2 -d "${SCRIPT_DIR}/src/astra_camera/rviz/pointcloud.rviz"
