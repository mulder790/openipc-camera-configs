# 04. Hikvision DS-2CD2345F-IS (Hi3516A, OV4689, NAND) → OpenIPC

Паспорт платы: [`../boards/hikvision-ds-2cd2345f-is.md`](../boards/hikvision-ds-2cd2345f-is.md).  
Конфиг: [`../configs/hisilicon-hi3516a/majestic-ov4689.yaml`](../configs/hisilicon-hi3516a/majestic-ov4689.yaml).

## Что проверено

Два экземпляра: OpenIPC Linux 4.9.37, стоковый U-Boot, OV4689 4 МП H.265 2592×1520, RTSP с аудио `opus`, русский WebUI, ночной режим GPIO 105/104 (IR-cut) и 114 (ИК-подсветка). Настройки пережили перезагрузку (конфиг в `/overlay/root/etc/majestic.yaml`).

## Конфиг Majestic

Фрагменты добавляются в `/overlay/root/etc/majestic.yaml` (сохраняя копию до правок):

```yaml
isp:
  sensorConfig: /etc/sensors/ov4689_i2c_4M.ini
audio:
  enabled: true
  volume: 100
  srate: 8000
  codec: opus
  outputEnabled: false
nightMode:
  irCut: auto
  backlight: auto
  irCutPin1: 105
  irCutPin2: 104
  backlightPin: 114
  colorToGray: true
  irCutSingleInvert: false
  lightMonitor: false
  lightSensorInvert: false
```

## Управление ночным режимом

Датчик освещённости отсутствует (`lightMonitor: false`), поэтому переключение вручную через API Majestic (Basic-авторизация владельца):

```sh
curl -u root:<ROOT_PASSWORD> http://<CAM_IP>/api/v1/night/on
curl -u root:<ROOT_PASSWORD> http://<CAM_IP>/api/v1/night/off
```

Метрики: `/metrics/night?value=night_enabled|ircut_enabled|light_enabled` (0/1), GPIO — `/sys/class/gpio/gpio104|105|114/value`. В дневном состоянии `105=0, 104=0, 114=0`; в ночном `105=1, 104=0, 114=1`.

Для автоматического переключения по экспозиции используется `checkexp.sh` (метрика `isp_again`) + `/etc/init.d/S99rc.local`. Учитывать стоковый `hi_gpios=142!:ir 130 131`.

## Проверка

- `/cgi-bin/live.cgi` — `lang="ru"`, подключён `/a/ru.js`
- `/image.jpg` — 200; RTSP `stream=0` — HEVC 2592×1520 + `opus` 48000 Гц 2 канала
- `/audio.pcm` — 200; щелчок IR-cut слышен, ИК-подсветка (850 нм) видна через камеру телефона
