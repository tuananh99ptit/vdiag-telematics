#!/usr/bin/env bash
set -euo pipefail

IFACE="${1:-vcan0}"

if [[ "${EUID}" -ne 0 ]]; then
  echo "Vui lòng chạy với sudo: sudo $0 [iface]" >&2
  exit 1
fi

if ! modprobe vcan; then
  echo "Lỗi nạp module vcan. Thử cài: sudo apt install linux-modules-extra-\$(uname -r)" >&2
  exit 1
fi

if ! ip link show "${IFACE}" >/dev/null 2>&1; then
  ip link add dev "${IFACE}" type vcan
fi

ip link set up "${IFACE}"
echo "Đã sẵn sàng interface: ${IFACE}"
ip -br link show "${IFACE}"
