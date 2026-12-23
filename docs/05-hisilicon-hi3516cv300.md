# 05. Ростелеком IPC2322EBR5-P-C (Hi3516CV300 / IMX307)

Паспорт платы: [`../boards/rostelecom-ipc2322ebr5-p-c.md`](../boards/rostelecom-ipc2322ebr5-p-c.md).  
Конфиг: [`../configs/hisilicon-hi3516cv300/majestic-imx307.yaml`](../configs/hisilicon-hi3516cv300/majestic-imx307.yaml).

## Проверено

OpenIPC Buildroot 2024.02.10, Linux 3.18.20-hi3516cv300, majestic Ultimate, `imx307_i2c` 1920×1080, U-Boot 2022.10; прошивка U-Boot + `rootfs.ubifs.hi3516cv300` через UART + TFTP (`nand bad` перед записью, проверка CRC32). SSH/видео работают.

## ALARM IN (GPIO55 / pad3)

- Подтверждено физически: замкнут = 1, разомкнут = 0; проверено замыканием и loopback `alarm_out → alarm_in`.
- По умолчанию в OpenIPC pad3 в `mux=pwm2` → GPIO55 не читается; для alarm in переведён в `gpio` (`mux=0`, `0x1204000c`).
- **Не является выходом ИК**: `out low/high` на GPIO55 подсветку не гасит.

## ИК-подсветка (открытый вопрос)

`majestic` при `irLightPwmChannel=pwm2` влияет на кадр, но прямое управление GPIO55/pad3 нет. Регистры PWM `0x12130000` активны (`0x40/0x44 = 0x1D4C` = 400 Гц при 3 МГц, совпадает с `backlightPwmFreq=400`), `/dev/pwm` нет, `clk_pwm enable_cnt=0`.

План расследования:
1. Сравнить дампы PWM `0x12130000` при «свет выкл/вкл» под majestic, найти меняющийся канал.
2. Сопоставить с pad (`pad1=GPIO53=pwm0`, `pad2=GPIO54=pwm1`; pad3 исключён) и проверить `devmem` duty 0/100% по кадру.
3. Зафиксировать выключение на reboot; разрулить конфликт pad3 (`alarm in` vs `pwm2`).

## Зафиксированное состояние на паузе

`nightMode`: `backlight=off`, `irLightPwmChannel=none`, `whiteLightPwmChannel=none`, `backlightInvert=false`, `irCut=auto`; GPIO40/55 unexported; pad3 = gpio input. Вторая камера этой модели встретилась с другой SPI NAND (`TC58CVG0S3H`, `0x98 0xc2`) и U-Boot 2010.06-svn — перед прошивкой сверять ревизию.
