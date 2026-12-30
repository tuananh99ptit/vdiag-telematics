#!/usr/bin/env bash
set -euo pipefail

ACTION="${1:-up}"
NS_NAME="ecu_ns"
HOST_IF="veth0"
NS_IF="veth1"
HOST_IP="10.10.10.1/24"
NS_IP="10.10.10.2/24"

if [[ "${EUID}" -ne 0 ]]; then
  echo "Vui lòng chạy với sudo: sudo $0 [up|down]" >&2
  exit 1
fi

case "${ACTION}" in
  down)
    ip link del "${HOST_IF}" 2>/dev/null || true
    ip netns del "${NS_NAME}" 2>/dev/null || true
    echo "Đã dọn dẹp ${NS_NAME} và ${HOST_IF}/${NS_IF}."
    ;;
  up)
    if ! ip netns list | awk '{print $1}' | grep -qx "${NS_NAME}"; then
      ip netns add "${NS_NAME}"
    fi

    if ! ip link show "${HOST_IF}" >/dev/null 2>&1; then
      ip link add "${HOST_IF}" type veth peer name "${NS_IF}"
      ip link set "${NS_IF}" netns "${NS_NAME}"
    fi

    ip addr replace "${HOST_IP}" dev "${HOST_IF}"
    ip link set "${HOST_IF}" up

    ip netns exec "${NS_NAME}" ip link set lo up
    ip netns exec "${NS_NAME}" ip addr replace "${NS_IP}" dev "${NS_IF}"
    ip netns exec "${NS_NAME}" ip link set "${NS_IF}" up

    echo "DoIP netns sẵn sàng: host=${HOST_IF}(${HOST_IP}) <-> ${NS_NAME}:${NS_IF}(${NS_IP})"
    ;;
  *)
    echo "Cách dùng: sudo $0 [up|down]" >&2
    exit 1
    ;;
esac
