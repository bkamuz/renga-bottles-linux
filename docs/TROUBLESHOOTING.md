# Устранение неполадок / Troubleshooting

## RU

### Чёрный экран / DXVK не создаёт устройство (Iris 6100)

Принудительно включите HASVK внутри Flatpak:

```text
VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/intel_hasvk_icd.x86_64.json
VK_DRIVER_FILES=/usr/share/vulkan/icd.d/intel_hasvk_icd.x86_64.json
```

Хостовый путь `intel_hasvk_icd.json` (без `.x86_64`) внутри Flatpak часто **отсутствует**.

### Панели UI кривые / двоятся / дёргаются

Поставьте **масштаб интерфейса Linux на 100%**. Один только `custom_dpi` в bottle в тестах не помог.

### Лаги мыши / подтормаживания

В рецепте по умолчанию: `sync: esync`, `mouse_warp: false`, `dxgi.syncInterval = 0`, `CachedDrawingBufferCount=4`.

Если появится тиринг — в `dxvk.conf` поставьте `dxgi.syncInterval = 1`.

На слабой встроенной графике медленная работа ожидаема.

### Reduced Functionality Mode / License: None

Guardant Control Center из Wine часто недоступен. Для полной функциональности нужна нормальная схема лицензирования на Windows (ПК, VM или поддержка вендора).

### Ошибки gpedit / BrowseForGPO

Иногда нужна заглушка `gpedit.dll`, если установщик или приложение падают на `BrowseForGPO`.

### Откат настроек

- Снова скопируйте `configs/dxvk.conf` и выполните `apply-bottle-config.sh`.
- Переустановите DLL DXVK 2.4.1 из `~/.var/app/com.usebottles.bottles/data/bottles/dxvk/dxvk-2.4.1/`.
- Не переходите на DXVK 3.x на Iris 6100 без проверки.

### Проблемы с отрисовкой / DXVK

1. Убедитесь, что стоит DXVK **2.4.1**.
2. Проверьте, что [`configs/dxvk.conf`](../configs/dxvk.conf) подключён через `DXVK_CONFIG_FILE`.
3. В Renga должно быть `EnableHardwareRenderingAcceleration=true`.

---

## EN

### Black screen / DXVK fails to create device (Iris 6100)

Force HASVK inside Flatpak:

```text
VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/intel_hasvk_icd.x86_64.json
VK_DRIVER_FILES=/usr/share/vulkan/icd.d/intel_hasvk_icd.x86_64.json
```

Host path `intel_hasvk_icd.json` (without `.x86_64`) often **does not exist** inside the Flatpak sandbox.

### UI panels look broken / doubled / jittery

Set the **Linux desktop UI scale to 100%**. Bottle `custom_dpi` alone did not fix this in testing.

### Mouse lag / stutter

Recipe defaults: `sync: esync`, `mouse_warp: false`, `dxgi.syncInterval = 0`, `CachedDrawingBufferCount=4`.

If tearing appears, set `dxgi.syncInterval = 1` in `dxvk.conf`.

Weak integrated GPUs will still feel slow; this is expected.

### Reduced Functionality Mode / License: None

Guardant Control Center often cannot be reached from Wine. Use a real Windows license path for full features.

### Stub errors about gpedit / BrowseForGPO

Some installs need a stub `gpedit.dll` if the app fails on `BrowseForGPO`.

### Rollback

- Re-copy `configs/dxvk.conf` and re-run `apply-bottle-config.sh`.
- Reinstall DXVK 2.4.1 DLLs from `~/.var/app/com.usebottles.bottles/data/bottles/dxvk/dxvk-2.4.1/`.
- Avoid DXVK 3.x on Iris 6100 without testing.

### Rendering / DXVK issues

1. Confirm DXVK **2.4.1** is installed.
2. Confirm [`configs/dxvk.conf`](../configs/dxvk.conf) is used via `DXVK_CONFIG_FILE`.
3. Keep `EnableHardwareRenderingAcceleration=true` in Renga.
