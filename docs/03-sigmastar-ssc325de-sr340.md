# 03. Electra EL-IPC-20G / Ростелеком SR340 (SSC325DE, SC2239) → OpenIPC

Паспорт платы: [`../boards/electra-el-ipc-20g-sr340.md`](../boards/electra-el-ipc-20g-sr340.md).  
Конфиги: [`../configs/sigmastar-ssc325de/`](../configs/sigmastar-ssc325de/).

## Схема

UART + TFTP, без снятия флеша программатором (решение владельца: родная прошивка не бэкапилась, операция необратимая). Для повторения **сначала снимите собственный бэкап**.

## Перехват U-Boot и запись (SigmaStar #)

Стоковый U-Boot 2015 с `bootdelay=0`. С подачи питания слать `Ctrl+C`, `Enter`, `Space`, `q` каждые ~60 мс; не останавливаться на `IPL` (появляется ~0,5 с до U-Boot).

```sh
setenv ipaddr <CAM_IP>
setenv serverip <TFTP_IP>
setenv netmask 255.255.255.0
ping <TFTP_IP>

tftpboot 0x21000000 <UBOOT_SSC325DE_NAND_BIN>
crc32 0x21000000 0x200000     # сверить с CRC32 вашего образа

tftpboot 0x22000000 <ROOTFS_UBI_SSC325DE>
crc32 0x22000000 0x780000     # сверить с CRC32 вашего образа

nand bad                      # 0 bad blocks
nand erase 0x0 0x240000
nand write 0x21000000 0x0 0x200000
nand erase 0x240000 0x7DC0000
nand write 0x22000000 0x240000 0x780000
reset
```

`saveenv` не выполнять. UART: J5 `pin3=GND`, `pin4=+3.3V` (pin4 нельзя подключать к TX адаптера). После загрузки задать `set_mac <MAC>` и `fw_setenv sensor sc2239`, затем reboot.

## Авто-профиль Majestic

Конфиг [`majestic-sr340.json`](../configs/sigmastar-ssc325de/majestic-sr340.json) применяется одним POST на `/api/v1/config` с HTTP Basic-авторизацией владельца (пароль не указывается в примерах):

```sh
curl -u root:<ROOT_PASSWORD> -X POST -H 'Content-Type: application/json' \
  --data-binary @configs/sigmastar-ssc325de/majestic-sr340.json \
  http://<CAM_IP>/api/v1/config
```

Состав профиля: PIR GPIO 4, динамик GPIO 63, `audio.enabled: true` (opus в RTSP), ИК GPIO 52 (`backlight: "off"`), ИК-фильтр GPIO 13/12, чёткость `jpeg.qfactor=92`, `video0.bitrate=4096`, `minQp=10`, `maxQp=30`, `noiseLevel=2`. Дефолт WebUI `speakerPin: 64` для этой платы **неверен** (GPIO 64 = USB VBUS power-enable).

## Фикс вспышки ИК на старте

PAD52 до инициализации в `SR_PDN_MODE_2`; при сбросе padmux на ~25-й секунде GPIO 52 защёлкивается в 1 даже при `backlight: "off"`. Установить:

- `configs/sigmastar-ssc325de/S39sr340-gpio` → `/etc/init.d/S39sr340-gpio` (unexport → export → out → 0 для GPIO 7 и 52 + сторож 60 × 0,5 с)
- `configs/sigmastar-ssc325de/rc.local` → `/etc/rc.local` (после apply-профиля, `sleep 2`)

**`gpio4` (PIR) не делать `unexport`** — majestic держит открытый fd.

## Русский WebUI и откат

`lang="ru"` по умолчанию, переведены меню и системные сообщения; уведомление «Your camera software is 1 build behind» отключается заглушкой `/var/www/a/update-check.js` с сохранением оригинала `.orig`. Откат:

```sh
for f in /var/www/a/update-check.js /var/www/cgi-bin/p/pages.cgi \
         /var/www/cgi-bin/p/header.cgi /var/www/login.html; do
    cp "$f.orig" "$f"
done
```

## Проверка

- RTSP `stream0` — HEVC 1920×1080 30 fps + `opus`, `/image.jpg` 1920×1080
- GPIO 7/52 = `out 0`, `light_enabled 0`, `backlightInvert: false`
- `/play_audio` принимает mp3 и ogg/opus (WAV → HTTP 501)
- 7 пост-проверок (PIR, динамик, вывод звука, микрофон, день/подсветка, индикатор)
- Резкость `/image.jpg` после профиля вырастает примерно в 2–2,7 раза (по `lap_var`)
