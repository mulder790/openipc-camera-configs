# Конфиги по платформам

Все конфиги обезличены: адреса, пароли, MAC и серийные номера заменены на плейсхолдеры `<...>`. Перед применением подставьте значения своего устройства.

- [`ambarella-s3l/`](ambarella-s3l/) — Dahua IPC-HDPW1231FP-AS (IMX307): ночной режим Majestic, статический `eth0`, `resolv.conf`
- [`sigmastar-ssc325de/`](sigmastar-ssc325de/) — Electra EL-IPC-20G / Ростелеком SR340: авто-профиль Majestic (JSON для `/api/v1/config`), `rc.local` и `S39sr340-gpio` для GPIO 7/52
- [`hisilicon-hi3516a/`](hisilicon-hi3516a/) — Hikvision DS-2CD2345F-IS (OV4689): аудио, ночной режим, `isp.sensorConfig`
- [`hisilicon-hi3516cv300/`](hisilicon-hi3516cv300/) — Ростелеком IPC2322EBR5-P-C: состояние ночного режима и заметка по GPIO55/pad3

Путь установки на камере: `/overlay/etc/majestic.yaml` (или `/etc/majestic.yaml` до создания overlay), сетевые файлы — `/overlay/etc/network/interfaces.d/eth0` и `/overlay/etc/resolv.conf`. Изменения в `/overlay` переживают перезагрузку и сбрасываются factory reset / перепрошивкой.
