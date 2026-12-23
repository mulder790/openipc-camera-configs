#!/bin/sh
# set-rootfs-ip.sh — перепаковать rootfs.squashfs с уникальным IP камеры.
# Запускать на хосте сборки от root (нужны root-права для сохранения uid/gid).
# usage: set-rootfs-ip.sh SRC.squashfs OUT.squashfs IP [GATEWAY] [NETMASK]
set -eu

SRC=${1:?usage: set-rootfs-ip.sh SRC.squashfs OUT.squashfs IP [GATEWAY] [NETMASK]}
OUT=${2:?usage: set-rootfs-ip.sh SRC.squashfs OUT.squashfs IP [GATEWAY] [NETMASK]}
IP=${3:?usage: set-rootfs-ip.sh SRC.squashfs OUT.squashfs IP [GATEWAY] [NETMASK]}
GW=${4:-192.168.1.1}
NM=${5:-255.255.255.0}

if [ "$(id -u)" != "0" ]; then
    echo "ERROR: запускать от root (иначе потеряются владельцы файлов в squashfs)" >&2
    exit 1
fi

UNSQ=${UNSQ:-unsquashfs}
MKSQ=${MKSQ:-mksquashfs}
command -v "$UNSQ" >/dev/null 2>&1 || { echo "ERROR: нет $UNSQ (задайте UNSQ=...)" >&2; exit 1; }
command -v "$MKSQ" >/dev/null 2>&1 || { echo "ERROR: нет $MKSQ (задайте MKSQ=...)" >&2; exit 1; }

case "$IP" in
    *[!0-9.]*|'') echo "ERROR: некорректный IP: $IP" >&2; exit 1 ;;
esac

TMP=$(mktemp -d /tmp/rootfs-ip.XXXXXX)
trap 'rm -rf "$TMP"' EXIT

"$UNSQ" -d "$TMP/root" "$SRC" >/dev/null

cat > "$TMP/root/etc/network/interfaces.d/eth0" <<EOF
iface eth0 inet static
    address $IP
    netmask $NM
    gateway $GW
    hwaddress ether \$(get_mac eth0)
EOF

cat > "$TMP/root/etc/resolv.conf" <<EOF
nameserver $GW
nameserver 8.8.8.8
EOF

# убрать AppleDouble-мусор, если он попал в образ
find "$TMP/root" -name '._*' -delete 2>/dev/null || true

"$MKSQ" "$TMP/root" "$OUT" -noappend -processors "$(nproc)" -b 128K -comp xz >/dev/null

SIZE=$(wc -c < "$OUT")
if [ "$SIZE" -gt 14680064 ]; then
    echo "ERROR: образ $SIZE Б больше mtd6 (14 МиБ)" >&2
    exit 1
fi
echo "OK: $OUT ($SIZE Б, IP $IP/$NM gw $GW)"
md5sum "$OUT"
