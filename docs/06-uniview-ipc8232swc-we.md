# 06. Uniview IPC8232SWC-WE: отвязка от Ростелеком

Паспорт платы: [`../boards/uniview-ipc8232swc-we.md`](../boards/uniview-ipc8232swc-we.md).  
Общий метод: [`01-uart-tftp-basics.md`](01-uart-tftp-basics.md).

## Разборка и UART

Снять переднюю панель, сдавив корпус с боков и подцепив панель за щель над RJ-45; открывать аккуратно, не оторвать шлейфы подсветки и микрофона. UART — JST 1,25 4p, 3,3 В TTL, 115200 8N1.

## Правка `manuinfo.txt`

- `DEVICE_SERIAL_NUMBER` — родной с QR-кода на пятке или ростелекомовский.
- `MAC_ADDRESS` — с пятки, формат `AABB-CCDD-0000` (в `config ethaddr` — `AA:BB:CC:DD:00:00`).
- `REGION_CODE`: `IN` — английский голос, `NONE` — китайский, `FF` — без голосовых сообщений.
- `ACTIVE_CODE` — по желанию: без него облако не работает, но отвязанной камере оно не нужно.

## Прошивка через U-Boot

Подать питание и сразу нажать любую кнопку; отпустить при появлении приглашения. Задать временные адреса и прошить родной `u-boot.bin`:

```sh
setenv serverip <TFTP_IP>
setenv ipaddr <CAM_IP>
mw.b 0x42000000 0xff 0x100000
tftp 0x42000000 u-boot.bin
nand erase 0 0x100000
nand write 0x42000000 0 0x100000
reset
```

После ребута снова прервать загрузку (`Ctrl+B`) и прошить полный комплект:

```sh
setenv serverip <TFTP_IP>
setenv ipaddr <CAM_IP>
update all
manuinfo manuinfo.txt
config ethaddr <MAC>
reset
```

После этого дефолтного IP нет — камера получает адрес по DHCP; найти её можно через EZTools или таблицу DHCP роутера. Логин стокового WebUI — `admin` / `<STOCK_PASSWORD>` (смена пароля при первом входе; пароль здесь не хранится).

> Бэкап через TFTP недоступен (приём только): сохраняйте дамп на microSD до записи, как описано в `01-uart-tftp-basics.md`.
