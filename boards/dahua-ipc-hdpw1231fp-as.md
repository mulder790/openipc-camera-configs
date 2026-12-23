# Dahua IPC-HDPW1231FP-AS (Ambarella S3L / Sony IMX307)

Проверено на OpenIPC 2.6.12.23 ultimate (Buildroot 2024.02.10), Majestic Lite, русский WebUI.

## Железо

| Параметр | Значение |
|---|---|
| SoC | Ambarella S3L (Olive Board), ARMv7, Linux 3.10.104, ~104 МиБ RAM |
| Сенсор | Sony IMX307, 4-lane LVDS, I²C `0x1a`, reset GPIO 107 (`vinrst-gpios` в DTS) |
| Flash | 32 МиБ SPI NOR, ID `0x001940EF`, Amboot v3.0 |
| UART | 115200 8N1, `console=ttyS0,115200` |
| Стоковая прошивка | v2.12.9-b252431, `tagged_platform=ambaS3L-dahua-nor` |

## Разметка SPI NOR (из bootargs / DTS)

| Раздел | MTD | Размер | Назначение |
|---|---|---|---|
| `bst` | mtd0 | 64 КиБ | bootstrap |
| `bld` | mtd1 | 256 КиБ | загрузчик |
| `ptb` | mtd2 | 256 КиБ | таблица разделов |
| `tech` | mtd3 | 256 КиБ | технические/сервисные данные |
| `kernel` | mtd4 | 6144 КиБ | ядро + DTB (OpenIPC) |
| `backup` | mtd5 | 6144 КиБ | стоковый recovery — **не трогать** |
| `rootfs` | mtd6 | 14336 КиБ | squashfs rootfs (OpenIPC) |
| `rootfs_data` | mtd7 | 4096 КиБ | JFFS2-overlay (`/overlay`) |

`bootargs`: `mem=110M console=ttyS0,115200 panic=20 root=/dev/mtdblock6 rootfstype=squashfs init=/init mtdparts=amba_spinor:64K(bst),256K(bld),256K(ptb),256K(tech),6144K(kernel),6144K(backup),14336K(rootfs),4096K(rootfs_data)`

## Ethernet RMII в DTB

`amb,pinmux-ids = <0x102F 0x1030 0x1031 0x1032 0x1033 0x1034 0x1035 0x1036>` — задаётся в DTS, без runtime `devmem`. Пример DTS для этой платы лежит в [`docs/02-ambarella-s3l-imx307.md`](../docs/02-ambarella-s3l-imx307.md).

## Конфиги

- [`../configs/ambarella-s3l/majestic-night.yaml`](../configs/ambarella-s3l/majestic-night.yaml) — IR-cut GPIO 113/111, подсветка GPIO 5, ADC-датчик света
- [`../configs/ambarella-s3l/eth0.example`](../configs/ambarella-s3l/eth0.example) — статический `eth0`, MAC из `/etc/ethaddr`
- `/etc/sensor = imx307_lvds` — fallback для `load_ambarella` и WebUI (`SENSOR unknown`)

## Проверка после загрузки

- `lsmod`: `imx307`, `iav`, `hw_timer`, `imgproc`, `vout`, `dsp`
- `/image.jpg` 1920×1080, RTSP `stream0` HEVC 1920×1080@30
- Первый старт после прошивки — до ~100–180 с (пауза после `Starting mdev...` не является зависанием)
