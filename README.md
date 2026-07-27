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

## Быстрый старт (одна команда)

Интерактивно (будет спрашивать подтверждения):

```bash
git clone https://github.com/bkamuz/renga-bottles-linux.git
cd renga-bottles-linux
./install.sh
```

Всё сразу без вопросов (`-y` / `--yes` / `--all`):

```bash
git clone https://github.com/bkamuz/renga-bottles-linux.git
cd renga-bottles-linux
./install.sh -y
```

Или одной строкой без предварительного clone:

```bash
curl -fsSL https://raw.githubusercontent.com/bkamuz/renga-bottles-linux/main/install.sh | bash -s -- -y
```

Скрипт ставит Bottles (если нужно), Wine-GE, DXVK, создаёт bottle, качает официальный ZIP Renga, ставит MSI и winetricks-зависимости, применяет рецепт и ставит команду `renga` в `~/bin`.

После установки:

```bash
renga
```

Полезные флаги: `--hasvk=no` (современный GPU), `--skip-renga`, `--skip-deps`, `--launch`.

Пошаговая ручная установка — в `scripts/` (`install-components.sh`, `download-renga.sh`, `apply-bottle-config.sh`, `launch-renga.sh`).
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
install.sh   единый установщик (-y / интерактив)
configs/     dxvk.conf, Settings.ini, bottle.yml.template
scripts/     шаги по отдельности + launch-renga
docs/        TROUBLESHOOTING.md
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

## Quick start (one command)

Interactive prompts:

```bash
git clone https://github.com/bkamuz/renga-bottles-linux.git
cd renga-bottles-linux
./install.sh
```

Non-interactive (`-y` / `--yes` / `--all`):

```bash
git clone https://github.com/bkamuz/renga-bottles-linux.git
cd renga-bottles-linux
./install.sh -y
```

One-liner (clones the repo for you):

```bash
curl -fsSL https://raw.githubusercontent.com/bkamuz/renga-bottles-linux/main/install.sh | bash -s -- -y
```

The script installs Bottles if needed, Wine-GE, DXVK, creates the bottle, downloads the official Renga ZIP, runs the MSI and winetricks deps, applies the recipe, and installs `~/bin/renga`.

Then:

```bash
renga
```

Flags: `--hasvk=no` (modern GPU), `--skip-renga`, `--skip-deps`, `--launch`.

Step-by-step scripts remain under `scripts/`.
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
install.sh   one-shot installer (-y / interactive)
configs/     dxvk.conf, Settings.ini, bottle.yml.template
scripts/     individual steps + launch-renga
docs/        TROUBLESHOOTING.md
```

## Disclaimer

Unofficial community recipe. Renga is Windows-oriented CAD/BIM software; Wine compatibility is best-effort and may regress with new builds. Prefer a Windows machine or VM for production work.
