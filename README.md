# Renga Professional на Linux (рецепт Bottles)

Воспроизводимая связка **Bottles + Wine-GE + DXVK** для [Renga BIM](https://rengabim.com/) в Linux.
Проверено на **Intel Iris 6100 (Broadwell)**.

В репозитории только **скрипты и конфиги**. Здесь **нет**:

- установщиков Renga (MSI / ZIP);
- Visual C++ Runtime и шрифтов Microsoft;
- полного дампа Wine-bottle.

Всё перечисленное скачивается отдельно, по своим лицензиям.

## Проверенный стек

| Компонент | Версия / настройка |
|-----------|-------------------|
| Bottles | Flatpak `com.usebottles.bottles` |
| Runner | **Wine-GE 8-26** (`lutris-GE-Proton8-26-x86_64`) |
| DXVK | **2.4.1** (на Iris не используйте 3.x — нужны возможности Vulkan 1.3) |
| Vulkan ICD (Iris 6100) | Mesa **HASVK** `intel_hasvk_icd.x86_64.json` (путь внутри Flatpak) |
| DXVK | `dxgi.presentFromCpu = True` (входит в `configs/dxvk.conf`) |
| Wine sync | `esync` |
| Масштаб рабочего стола | **100%** (HiDPI / 200% часто ломает панели UI) |

## Быстрый старт

```bash
git clone https://github.com/bkamuz/renga-bottles-linux.git
cd renga-bottles-linux
chmod +x scripts/*.sh

# 1) Flatpak Bottles
flatpak install -y flathub com.usebottles.bottles
flatpak override --user --filesystem=home com.usebottles.bottles

# 2) Открытый runner + DXVK в каталоги данных Bottles
./scripts/install-components.sh

# 3) В GUI Bottles создайте bottle: Application, имя "Renga", Windows 10

# 4) Скачайте Renga (официальный ZIP — лицензия / trial у вендора)
./scripts/download-renga.sh
# Распакуйте и установите MSI в bottle (Bottles → Run executable или bottles-cli)

# 5) Зависимости через winetricks в bottle (качаются с серверов Microsoft):
#    vcrun2022, corefonts, tahoma

# 6) Примените рецепт (DLL DXVK, dxvk.conf, bottle.yml, Settings.ini, лаунчер)
./scripts/apply-bottle-config.sh

# 7) Запуск
./scripts/launch-renga.sh
# или: cp scripts/launch-renga.sh ~/bin/renga && chmod +x ~/bin/renga
```

На **современных GPU** (не Broadwell):

```bash
USE_HASVK=no ./scripts/apply-bottle-config.sh
RENGA_USE_HASVK=no ./scripts/launch-renga.sh
```

## Лицензии

- **Этот репозиторий:** MIT (см. [LICENSE](LICENSE)) — только наши скрипты и конфиги.
- **Renga:** коммерческий продукт Renga Software / ASCON. Установщик и лицензию берите у вендора. Без лицензии обычно включается **Reduced Functionality Mode**; Guardant из Wine часто недоступен.
- **vcrun / шрифты:** подтягивает winetricks с Microsoft; здесь не распространяются.

## Советы по хосту

1. Масштаб интерфейса Linux — **100%**. Дробный или 200% в тестах портил панели.
2. В Renga оставьте аппаратное ускорение включённым (`EnableHardwareRenderingAcceleration=true`).
3. Не меняйте `configs/dxvk.conf` без необходимости: настройки подобраны под стабильную работу на слабом Intel.

## Структура

```
configs/   dxvk.conf, Settings.ini, bottle.yml.template
scripts/   install-components, download-renga, apply-bottle-config, launch-renga
docs/      TROUBLESHOOTING.md
```

## Отказ от ответственности

Неофициальный community-рецепт. Renga ориентирована на Windows; совместимость с Wine — best effort и может ломаться на новых версиях. Для продакшена надёжнее Windows или VM.

---

# Renga Professional on Linux (Bottles recipe)

Reproducible **Bottles + Wine-GE + DXVK** setup for [Renga BIM](https://rengabim.com/) on Linux.
Validated on **Intel Iris 6100 (Broadwell)**.

This repository ships **scripts and configs only**. It does **not** include:

- Renga installers / MSI / ZIP
- Microsoft Visual C++ runtimes or fonts
- A full Wine bottle dump

Download those separately under their own licenses.

## Known-good stack

| Component | Version / setting |
|-----------|-------------------|
| Bottles | Flatpak `com.usebottles.bottles` |
| Runner | **Wine-GE 8-26** (`lutris-GE-Proton8-26-x86_64`) |
| DXVK | **2.4.1** (avoid 3.x on Iris — needs Vulkan 1.3 features) |
| Vulkan ICD (Iris 6100) | Mesa **HASVK** `intel_hasvk_icd.x86_64.json` (Flatpak path) |
| DXVK | `dxgi.presentFromCpu = True` (in `configs/dxvk.conf`) |
| Wine sync | `esync` |
| Host display | **UI scale 100%** (HiDPI scale often breaks panels) |

## Quick start

```bash
git clone https://github.com/bkamuz/renga-bottles-linux.git
cd renga-bottles-linux
chmod +x scripts/*.sh

# 1) Flatpak Bottles
flatpak install -y flathub com.usebottles.bottles
flatpak override --user --filesystem=home com.usebottles.bottles

# 2) Open-source runner + DXVK into Bottles data dirs
./scripts/install-components.sh

# 3) Create bottle in Bottles GUI: Application, name "Renga", Windows 10

# 4) Download Renga (official ZIP — your license / trial)
./scripts/download-renga.sh
# Unzip and install the MSI into the bottle (Bottles → Run executable, or bottles-cli)

# 5) Dependencies (winetricks inside the bottle; downloads Microsoft packages)
#    vcrun2022, corefonts, tahoma

# 6) Apply this recipe (DXVK DLLs, dxvk.conf, bottle.yml, Settings.ini, launcher)
./scripts/apply-bottle-config.sh

# 7) Run
./scripts/launch-renga.sh
# or: cp scripts/launch-renga.sh ~/bin/renga && chmod +x ~/bin/renga
```

On **modern GPUs** (not Broadwell):

```bash
USE_HASVK=no ./scripts/apply-bottle-config.sh
RENGA_USE_HASVK=no ./scripts/launch-renga.sh
```

## License notes

- **This repo:** MIT (see [LICENSE](LICENSE)) — our scripts/configs only.
- **Renga:** commercial product of Renga Software / ASCON. Get the installer and license from the vendor. Without a license you typically get **Reduced Functionality Mode**; Guardant often fails under Wine.
- **vcrun / fonts:** fetched by winetricks from Microsoft; not redistributed here.

## Host tips

1. Set desktop **scale to 100%**. Fractional / 200% scale caused UI panel artifacts in testing.
2. Keep hardware rendering enabled in Renga (`EnableHardwareRenderingAcceleration=true`).
3. Leave `configs/dxvk.conf` as shipped unless you know you need to change it.

## Layout

```
configs/   dxvk.conf, Settings.ini, bottle.yml.template
scripts/   install-components, download-renga, apply-bottle-config, launch-renga
docs/      TROUBLESHOOTING.md
```

## Disclaimer

Unofficial community recipe. Renga is Windows-oriented CAD/BIM software; Wine compatibility is best-effort and may regress with new builds. Prefer a Windows machine or VM for production work.
