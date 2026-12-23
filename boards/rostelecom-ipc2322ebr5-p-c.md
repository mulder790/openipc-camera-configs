# Ростелеком IPC2322EBR5-P-C (Hi3516CV300)

Проверено на OpenIPC Buildroot 2024.02.10, Linux 3.18.20-hi3516cv300, majestic Ultimate, сенсор `imx307_i2c` (1920×1080). Встречаются ревизии с разными NAND и U-Boot.

## Железо

| Параметр | Значение |
|---|---|
| SoC | HiSilicon Hi3516CV300 |
| Сенсор | `imx307_i2c`, 1920×1080 |
| U-Boot | 2022.10 (OpenIPC), стоковый 2010.06-svn / 2010.06 (зависит от партии) |
| Flash | SPI NAND 128 МиБ (встречались `W25N01GV`, `TC58CVG0S3H` `0x98 0xc2`) |
| PHY | RTL8201, `mdio_intf=rmii`, `phyaddru=3`, `phyaddrd=3` |
| U-Boot env (OpenIPC) | `ethaddr=<MAC>`, `sensor=imx307_i2c`, `osmem=32M`, `mdio_intf=rmii` |

## GPIO / padmux

- **ALARM IN: GPIO55 / pad3**, mux `0x1204000c` → для чтения перевести pad3 в gpio (`mux=0`, по умолчанию `pwm2`). Замкнут = 1, разомкнут = 0.
- **Это не выход ИК**: управление GPIO55/pad3 `out low/high` подсветку не гасит. Регистры PWM `0x12130000` активны (`0x40/0x44 = 0x1D4C` = 400 Гц при 3 МГц, совпадает с `backlightPwmFreq=400`), но `/dev/pwm` нет, `clk_pwm enable_cnt=0`. Кандидаты ИК-выхода: `pad1=GPIO53=pwm0`, `pad2=GPIO54=pwm1` (pad3 исключён).

## Состояние на паузе

`nightMode`: `backlight=off`, `irLightPwmChannel=none`, `whiteLightPwmChannel=none`, `backlightInvert=false`, `irCut=auto`; GPIO40/55 unexported; pad3 = gpio input.

## Конфиг и гайд

- [`../configs/hisilicon-hi3516cv300/majestic-imx307.yaml`](../configs/hisilicon-hi3516cv300/majestic-imx307.yaml)
- [`../docs/05-hisilicon-hi3516cv300.md`](../docs/05-hisilicon-hi3516cv300.md)
