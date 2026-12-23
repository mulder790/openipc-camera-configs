# Uniview IPC8232SWC-WE (Ростелеком, Hi3516EV300)

Стоковая прошивка Uniview, отвязка от облака через правку `manuinfo.txt` и U-Boot/TFTP.

| Параметр | Значение |
|---|---|
| SoC | HiSilicon Hi3516EV300 |
| Flash | NAND (встречается F50L1G41A 128 МиБ) |
| UART | 3,3 В TTL, 115200 8N1, JST 1,25 4p (под передней панелью) |
| Загрузчик | U-Boot, прерывание любой клавишей при старте; после перепрошивки загрузчика — `Ctrl+B` |
| Поиск в сети | EZTools (Uniview) после отвязки / DHCP |
| Логин стоковый | `admin` / `<STOCK_PASSWORD>` (смена пароля требуется при первом входе; в репозитории не хранится) |

## `manuinfo.txt`

Правятся `DEVICE_SERIAL_NUMBER` и `MAC_ADDRESS` (серийный — с QR-кода на пятке, MAC в формате `AABB-CCDD-0000`, в `config ethaddr` — `AA:BB:CC:DD:00:00`). `REGION_CODE`: `IN` — английский голос, `NONE` — китайский, `FF` — без голосовых сообщений. `ACTIVE_CODE` — по желанию: без него облако не работает, но отвязанной камере оно не нужно.

## Гайд

[`../docs/06-uniview-ipc8232swc-we.md`](../docs/06-uniview-ipc8232swc-we.md)
