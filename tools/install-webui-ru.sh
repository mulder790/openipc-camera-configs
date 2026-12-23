#!/bin/sh
# install-webui-ru.sh — установка русской локализации WebUI OpenIPC.
# Запуск на камере (root):  sh install-webui-ru.sh
#   файлы кладутся в /var/www (на overlayfs уходят в /overlay/var/www, переживают ребут).
# Офлайн-подготовка rootfs:  sh install-webui-ru.sh /path/to/rootfs
# Ожидает файлы в ./var/www рядом со скриптом (не входят в этот репозиторий).
set -eu

HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SRC="$HERE/var/www"

if [ $# -ge 1 ] && [ -n "$1" ]; then
    DST="$1/var/www"
else
    DST="/var/www"
    if ! grep -q ' overlayfs ' /proc/mounts 2>/dev/null; then
        echo "WARN: overlayfs не найден — изменения в $DST могут не сохраниться после перезагрузки" >&2
    fi
fi

FILES="a/ru.js cgi-bin/j/locale.cgi cgi-bin/p/common.cgi cgi-bin/p/footer.cgi cgi-bin/p/header.cgi cgi-bin/p/pages.cgi login.html"

for f in $FILES; do
    [ -f "$SRC/$f" ] || { echo "MISSING: $SRC/$f" >&2; exit 1; }
    mkdir -p "$DST/$(dirname "$f")"
    cp -f "$SRC/$f" "$DST/$f"
done

chmod 644 "$DST/a/ru.js" "$DST/login.html"
chmod 755 "$DST/cgi-bin/j/locale.cgi" "$DST/cgi-bin/p/common.cgi" "$DST/cgi-bin/p/footer.cgi" \
          "$DST/cgi-bin/p/header.cgi" "$DST/cgi-bin/p/pages.cgi"
chown root:root "$DST/a/ru.js" "$DST/login.html" "$DST/cgi-bin/j/locale.cgi" \
      "$DST/cgi-bin/p/common.cgi" "$DST/cgi-bin/p/footer.cgi" "$DST/cgi-bin/p/header.cgi" \
      "$DST/cgi-bin/p/pages.cgi" 2>/dev/null || true
find "$DST" -name '._*' -delete 2>/dev/null || true
sync 2>/dev/null || true

echo "Installed WebUI RU files into $DST:"
for f in $FILES; do
    md5sum "$DST/$f"
done
echo "OK. Перезагрузка не требуется (обновите страницу WebUI)."
