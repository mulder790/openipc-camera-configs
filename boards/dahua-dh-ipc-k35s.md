# Dahua DH-IPC-K35S (две разные платы под одним именем)

Под одним названием встречаются минимум две аппаратные ревизии с разным SoC. **Перед любой прошивкой определять SoC по UART-логу / плате.**

## Ревизия A — Ambarella S2L

| Параметр | Значение |
|---|---|
| SoC | Ambarella S2L, Cortex-A9 («Ambarella S2LM Kiwi Board») |
| Flash | 32 МиБ SPI NOR |
| UART | 3,3 В TTL, 115200 8N1; разъём J4: `1=3V3`, `2=TXD`, `3=RXD`, `4=GND` |
| OpenIPC | S2L в проекте в статусе «Not yet» (research) — поддержки нет |
| bootargs | `console=ttyS0,115200 mem=110M root=/dev/mtdblock5 rootfstype=squashfs init=/linuxrc` |
| Стоковый образ | 2 секции: `mtd4` (Kernel, ARM zImage) и `mtd6` (web, squashfs 4.0 xz); нет `romfs`/`mtd5`, U-Boot, `hwid`, `partition`, `config`, `product` |

Восстановление только стоковым образом: прошивка по тегам разделов `mtd4`/`mtd6`, не по адресам файла; при убитом загрузчике или rootfs нужен полный дамп рабочего экземпляра.

## Ревизия B — SigmaStar SSC325 (предположение)

По данным каталога OpenIPC для второй платы под этим именем предполагается SigmaStar SSC325; требуется подтверждение по железу (`ipcinfo`, UART-лог).

## Программатор

Для чипов в корпусе WSON8 прищепка SOP8 не цепляется — нужен программатор (например T48) с зондом. Для NAND без ECC и карты плохих блоков дамп будет с дырками и восстановление невозможно.

## Гайд

[`../docs/07-dahua-dh-ipc-k35s.md`](../docs/07-dahua-dh-ipc-k35s.md)
