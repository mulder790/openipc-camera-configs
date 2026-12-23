# Гайды

Все адреса, пароли, MAC и серийные номера заменены на плейсхолдеры (`<CAM_IP>`, `<TFTP_IP>`, `<GATEWAY>`, `<ROOT_PASSWORD>`). Подставляйте значения своего устройства. Бэкапы и стоковые прошивки в репозиторий не входят.

| № | Гайд | Платформа |
|---|---|---|
| 01 | [UART + TFTP: базовый метод](01-uart-tftp-basics.md) | общий |
| 02 | [Dahua IPC-HDPW1231FP-AS → OpenIPC](02-ambarella-s3l-imx307.md) | Ambarella S3L / IMX307 |
| 03 | [Electra EL-IPC-20G / SR340 → OpenIPC](03-sigmastar-ssc325de-sr340.md) | SigmaStar SSC325DE / SC2239 |
| 04 | [Hikvision DS-2CD2345F-IS → OpenIPC](04-hisilicon-hi3516a-ov4689.md) | Hi3516A / OV4689 |
| 05 | [Ростелеком IPC2322EBR5-P-C](05-hisilicon-hi3516cv300.md) | Hi3516CV300 / IMX307 |
| 06 | [Uniview IPC8232SWC-WE: отвязка](06-uniview-ipc8232swc-we.md) | Hi3516EV300 |
| 07 | [Dahua DH-IPC-K35S: разбор ревизий](07-dahua-dh-ipc-k35s.md) | S2L / SSC325 |
| 08 | [UXiQ R1: проверка совместимости](08-uxiq-smart-camera-r1.md) | XM / Anyka |

## Общие правила

1. Перед любой записью во флеш снимите полный бэкап **своего экземпляра** (UART/TFTP+SD или программатор) и сохраните `printenv`, наклейку с MAC/ID, версию загрузчика и лог загрузки.
2. Питание во время `flashcp` / `nand write` не должно пропадать.
3. EULA Majestic принимает только владелец лично через WebUI; root-пароль задаёт также владелец. Автоматически принимать EULA и публиковать пароли нельзя.
4. Каждой камере — уникальный IP. Не подключайте свежепрошитую камеру с шаблонным IP к общей сети до смены адреса.
5. Не трогайте загрузчик и разделы `backup`/`recovery`, если задача — только замена rootfs/ядра.
