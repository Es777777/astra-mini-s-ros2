#!/usr/bin/env bash
set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cleanup() {
  if [ -n "${RVIZ_PID:-}" ] && kill -0 "${RVIZ_PID}" 2>/dev/null; then
    kill "${RVIZ_PID}" 2>/dev/null || true
  fi
  if [ -n "${CAM_PID:-}" ] && kill -0 "${CAM_PID}" 2>/dev/null; then
    kill "${CAM_PID}" 2>/dev/null || true
  fi
}

trap cleanup EXIT INT TERM

"${SCRIPT_DIR}/start_astra_camera.sh" &
CAM_PID=$!

sleep 8

"${SCRIPT_DIR}/start_astra_rviz.sh" &
RVIZ_PID=$!

wait "${RVIZ_PID}"
