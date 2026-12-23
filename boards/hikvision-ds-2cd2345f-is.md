# Hikvision DS-2CD2345F-IS (Hi3516A / OV4689 / NAND)

Проверено на двух экземплярах: OpenIPC Linux 4.9.37, стоковый U-Boot, русский WebUI.

## Железо

| Параметр | Значение |
|---|---|
| SoC | HiSilicon Hi3516A |
| Сенсор | OV4689, 4 МП (2592×1520), `isp.sensorConfig: /etc/sensors/ov4689_i2c_4M.ini` |
| Flash | NAND (U-Boot + rootfs UBIFS) |
| Стоковый `bootcmd` | `hi_gpio $(hi_gpios); nand read 0x82000000 0x200000 0x400000; bootm 0x82000000; ...` |
| Стоковый `hi_gpios` | `142!:ir 130 131` (учитывать при поиске ИК-пинов) |

## Проверенные GPIO (OpenIPC)

| GPIO | Функция |
|---|---|
| 105 / 104 | IR-cut: ночь `105=1, 104=0`, день `105=0, 104=1` |
| 114 | ИК-подсветка: `light_enabled=1` → `gpio114=1` |

Датчик освещённости отсутствует: `lightMonitor: false`. Переключение день/ночь — вручную через API (`/night/on`, `/night/off`, `/night/light`, `/night/ircut`) или скриптом `checkexp.sh` по метрике `isp_again` + `/etc/init.d/S99rc.local`.

## Конфиг и гайд

- [`../configs/hisilicon-hi3516a/majestic-ov4689.yaml`](../configs/hisilicon-hi3516a/majestic-ov4689.yaml)
- [`../docs/04-hisilicon-hi3516a-ov4689.md`](../docs/04-hisilicon-hi3516a-ov4689.md)

## Проверка после загрузки

- `/image.jpg` — 200, ~97 КиБ
- RTSP `stream=0` — HEVC 2592×1520 + `opus` 48000 Гц 2 канала
- `/audio.pcm` — 200; конфиг в `/overlay/root/etc/majestic.yaml` переживает перезагрузку
