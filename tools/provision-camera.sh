#!/bin/sh
# provision-camera.sh — задать статический IP и DNS уже прошитой камере через /overlay.
# Запуск на камере (root): sh provision-camera.sh NEW_IP [GATEWAY] [NETMASK]
# После запуска: sync; reboot
set -eu

IP=${1:?usage: provision-camera.sh NEW_IP [GATEWAY] [NETMASK]}
GW=${2:-192.168.1.1}
NM=${3:-255.255.255.0}

if ! grep -q ' /overlay ' /proc/mounts 2>/dev/null; then
    echo "ERROR: /overlay не смонтирован" >&2
    exit 1
fi

mkdir -p /overlay/etc/network/interfaces.d
cat > /overlay/etc/network/interfaces.d/eth0 <<EOF
iface eth0 inet static
    address $IP
    netmask $NM
    gateway $GW
    hwaddress ether \$(get_mac eth0)
EOF

cat > /overlay/etc/resolv.conf <<EOF
nameserver $GW
nameserver 8.8.8.8
EOF

sync
echo "OK: eth0 -> $IP/$NM gw $GW; DNS -> $GW, 8.8.8.8"
echo "Выполните: reboot -d 2  (или sync; echo b > /proc/sysrq-trigger)"
