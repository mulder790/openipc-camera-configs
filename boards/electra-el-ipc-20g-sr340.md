# Electra EL-IPC-20G / Ростелеком SR340 (SigmaStar SSC325DE)

Проверено на OpenIPC 2.6.12.20 (bd87cd7), majestic `master+d2d5a6e`, сенсор `sc2239`.

## Железо

| Параметр | Значение |
|---|---|
| SoC | SigmaStar SSC325DE |
| Сенсор | SmartSens SC2239 (OpenIPC: `sc2239`, модуль `sensor_sc2239_parl`) |
| Flash | SPI NAND 128 МиБ, `MID=0xC8 DID=0x21`, страница 2048, OOB 64, блок 128 КиБ |
| Загрузчик (сток) | U-Boot 2015, `bootdelay=0`, промпт `SigmaStar #` |
| UART | 3.3 В TTL, 115200 8N1, разъём J5: `pin3=GND`, `pin4=+3.3V` (**не подключать pin4 к TX адаптера**) |
| Сеть | RTL8201 / rmii, temporary `ipaddr=<CAM_IP>`, `serverip=<TFTP_IP>` без `saveenv` |

## Проверенные GPIO

| GPIO | Функция | Параметры Majestic |
|---|---|---|
| 4 | PIR BS612, выход `REL`, active high (импульс 1 на 2–7 с) | `doorbell.buttonPin: 4`, `buttonActiveLow: false` |
| 63 | Усилитель динамика, active high | `audio.speakerPin: 63`, `outputEnabled: true` |
| 52 | ИК-подсветка, active high (выкл.) | `nightMode.backlightPin: 52`, `backlight: "off"` |
| 13 / 12 | Двухкатушечный ИК-фильтр: 13 = ночь, 12 = день | `irCutPin1: 13`, `irCutPin2: 12`, `irCut: "off"` |
| 7 | Индикатор день/ночь, `out 0` = день | фиксируется в `/etc/rc.local` |
| 64 | USB VBUS power-enable (не динамик!) | дефолт WebUI `speakerPin: 64` для этой платы неверен |

Микрофон отдельного GPIO не имеет: `audio.enabled: true`, дорожка `opus` в RTSP. `/play_audio` принимает mp3 и ogg/opus (WAV → HTTP 501). **`gpio4` не делать `unexport`** — majestic слушает этот fd.

## Особенности загрузки

- Стоковый U-Boot с `bootdelay=0`: перехват — долбёж `Ctrl+C` / `Enter` / `Space` / `q` каждые ~60 мс с момента подачи питания. Не останавливаться на маркере `IPL` (появляется ~0,5 с до U-Boot и снимает сторож слишком рано).
- PAD52 до инициализации в `SR_PDN_MODE_2`; при сбросе padmux на ~25-й секунде GPIO 52 может защёлкнуться в 1 даже при `backlight: "off"`. Лечится `S39sr340-gpio` + `/etc/rc.local` (unexport → export → out → 0).
- Первое применение конфига может дать kernel BUG `MI_VIF_IMPL_DisableChnPort / Case 1 BUG ON!!!` — после reboot пайплайн поднимается нормально.

## Конфиги и гайд

- [`../configs/sigmastar-ssc325de/majestic-sr340.json`](../configs/sigmastar-ssc325de/majestic-sr340.json)
- [`../configs/sigmastar-ssc325de/rc.local`](../configs/sigmastar-ssc325de/rc.local), [`../configs/sigmastar-ssc325de/S39sr340-gpio`](../configs/sigmastar-ssc325de/S39sr340-gpio)
- [`../docs/03-sigmastar-ssc325de-sr340.md`](../docs/03-sigmastar-ssc325de-sr340.md)
