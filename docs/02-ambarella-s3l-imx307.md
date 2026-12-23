# 02. Dahua IPC-HDPW1231FP-AS (Ambarella S3L / IMX307) → OpenIPC

Паспорт платы: [`../boards/dahua-ipc-hdpw1231fp-as.md`](../boards/dahua-ipc-hdpw1231fp-as.md).  
Конфиги: [`../configs/ambarella-s3l/`](../configs/ambarella-s3l/).

## Что проверено

OpenIPC 2.6.12.23 ultimate (Buildroot 2024.02.10), Linux 3.10.104 (ветка `ambarella-s3l`), combined `zImage+DTB`, Majestic Lite + русский WebUI, собственный `imx307.ko`, `/etc/sensor=imx307_lvds`, RTSP HEVC 1920×1080@30, `/image.jpg` 1920×1080. Ядро и rootfs одинаковы для всех экземпляров этой модели; IP и MAC уникальны на каждую камеру.

## Подготовка

1. Снять полный бэкап своего экземпляра (32 МиБ SPI NOR) и сохранить `printenv`, MAC, серийный номер. **Раздел `mtd5` (`backup`) не стирать и не писать.**
2. Собрать ядро с DTB под эту плату: Ethernet RMII в DTS задаётся `amb,pinmux-ids = <0x102F 0x1030 0x1031 0x1032 0x1033 0x1034 0x1035 0x1036>` (без runtime `devmem`); в `bootargs` — `root=/dev/mtdblock6`, `mtdparts=amba_spinor:64K(bst),256K(bld),256K(ptb),256K(tech),6144K(kernel),6144K(backup),14336K(rootfs),4096K(rootfs_data)`.
3. В rootfs: `imx307.ko`, `/etc/sensor=imx307_lvds`, патч `/usr/bin/load_ambarella` (добавить `imx307` в `sensor_module()`, fallback чтения сенсора из `/etc/sensor`, т.к. `fw_printenv -n sensor` даёт «No valid U-Boot environment found»), фикс WebUI `SENSOR unknown` (fallback на `/etc/sensor` в `cgi-bin/p/common.cgi`).
4. Присвоить уникальный IP: `tools/set-rootfs-ip.sh <SRC>.squashfs <OUT>.squashfs <CAM_IP> <GATEWAY> 255.255.255.0` (перепаковка с сохранением uid/gid и setuid busybox; итоговый образ должен быть ≤ 14 МиБ для `mtd6`).

## Прошивка

Передача файлов на камеру (`scp`/`sftp` на камере нет): `cat file | ssh root@<CAM_IP> 'cat > /tmp/file'`.

```sh
flashcp -v /tmp/kernel.bin /dev/mtd4
flashcp -v /tmp/rootfs.bin /dev/mtd6
sync; echo b > /proc/sysrq-trigger
```

Только `mtd4` (kernel) и `mtd6` (rootfs). `mtd0–mtd3`, `mtd5` не трогать.

## Настройка после первой загрузки

1. В `/setup.html` владелец лично принимает EULA и задаёт root-пароль.
2. Сетевые файлы (при необходимости) — `tools/provision-camera.sh <CAM_IP> <GATEWAY> 255.255.255.0` или шаблоны из `configs/ambarella-s3l/`.
3. Ночной режим: `configs/ambarella-s3l/majestic-night.yaml` → `/overlay/etc/majestic.yaml` (пины IR-cut 113/111, подсветка 5, ADC; на другой ревизии сверять пины).
4. Русский WebUI: `tools/install-webui-ru.sh` с рядом лежащей папкой `var/www` (файлы локализации в этот репозиторий не включены).

## Чек-лист после перезагрузки

```sh
lsmod                       # imx307, iav, hw_timer, imgproc, vout, dsp
cat /etc/sensor             # imx307_lvds
cat /overlay/etc/ethaddr    # уникальный MAC камеры
```

- `/image.jpg` — 1920×1080
- RTSP `stream0` — HEVC 1920×1080@30
- WebUI: `lang="ru"`, `Sensor=imx307_lvds`, без плашки обновления
- Первый старт после прошивки занимает ~100–180 с (пауза после `Starting mdev...` — не зависание)
