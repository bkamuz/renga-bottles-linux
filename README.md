# Renga Professional на Linux (Bottles)

Инструкция по запуску [Renga](https://rengabim.com/) в Linux через **Bottles**, **Wine-GE** и **DXVK**.
Проверено на **Intel Iris 6100 (Broadwell)**.

В репозитории только **скрипты и настройки**. Здесь **нет**:

- установщиков Renga (архив MSI / ZIP);
- библиотек Visual C++ и шрифтов Microsoft;
- готового окружения Wine целиком.

Всё перечисленное скачивается отдельно, по своим лицензиям.

## Проверенный набор

| Компонент | Версия / настройка |
|-----------|-------------------|
| Bottles | Flatpak `com.usebottles.bottles` |
| Среда Wine | **Wine-GE 8-26** (`lutris-GE-Proton8-26-x86_64`) |
| DXVK | **2.4.1** (на Iris не используйте 3.x — нужны возможности Vulkan 1.3) |
| Драйвер Vulkan (Iris 6100) | Mesa **HASVK** `intel_hasvk_icd.x86_64.json` (путь внутри Flatpak) |
| DXVK | `dxgi.presentFromCpu = True` (в файле `configs/dxvk.conf`) |
| Синхронизация Wine | `esync` |
| Масштаб рабочего стола | **100%** (увеличенный масштаб, например 200%, часто ломает панели) |

## Быстрый старт

Основной способ — одна строка (скачивает проект и ставит всё без вопросов):

```bash
curl -fsSL https://raw.githubusercontent.com/bkamuz/renga-bottles-linux/main/install.sh | bash -s -- -y
```

Скрипт ставит Bottles (если нужно), Wine-GE, DXVK, создаёт окружение, скачивает официальный архив Renga, ставит установщик и зависимости через winetricks, применяет настройки и добавляет команду `renga` в `~/bin`.

После установки:

```bash
renga
```

### Дополнительно

С подтверждениями на каждом шаге:

```bash
git clone https://github.com/bkamuz/renga-bottles-linux.git
cd renga-bottles-linux
./install.sh
```

Локально без вопросов (если проект уже скачан):

```bash
./install.sh -y
```

Параметры: `--hasvk=no` (современная видеокарта), `--skip-renga`, `--skip-deps`, `--launch`.

Отдельные шаги — в каталоге `scripts/` (`install-components.sh`, `download-renga.sh`, `apply-bottle-config.sh`, `launch-renga.sh`).

## Лицензии

- **Этот репозиторий:** MIT (см. [LICENSE](LICENSE)) — только наши скрипты и настройки.
- **Renga:** коммерческий продукт Renga Software / ASCON. Установщик берите у разработчика.
- **vcrun / шрифты:** скачивает winetricks с серверов Microsoft; здесь не распространяются.

> [!WARNING]
> **Guardant** (лицензирование Renga) в этой установке **не тестировался**. Работа с ключами и службой Guardant через Wine пока не проверена.

## Советы по системе

1. Масштаб интерфейса Linux — **100%**. Дробный или 200% в тестах портил панели.
2. В Renga оставьте аппаратное ускорение включённым (`EnableHardwareRenderingAcceleration=true`).
3. Не меняйте `configs/dxvk.conf` без необходимости: настройки подобраны под стабильную работу на слабом Intel.

## Структура

```
install.sh   единый установщик (-y или с вопросами)
configs/     dxvk.conf, Settings.ini, bottle.yml.template
scripts/     отдельные шаги и запуск
docs/        TROUBLESHOOTING.md
```

## Отказ от ответственности

Неофициальная инструкция. Renga рассчитана на Windows; работа через Wine — без гарантий и может ломаться на новых версиях. Для серьёзной работы надёжнее Windows или виртуальная машина.

---

# Renga Professional on Linux (Bottles)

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

Primary — one line (clones the repo and installs everything non-interactively):

```bash
curl -fsSL https://raw.githubusercontent.com/bkamuz/renga-bottles-linux/main/install.sh | bash -s -- -y
```

The script installs Bottles if needed, Wine-GE, DXVK, creates the bottle, downloads the official Renga ZIP, runs the MSI and winetricks deps, applies the configs, and installs `~/bin/renga`.

Then:

```bash
renga
```

### Additional

Interactive prompts:

```bash
git clone https://github.com/bkamuz/renga-bottles-linux.git
cd renga-bottles-linux
./install.sh
```

Local non-interactive (repo already cloned):

```bash
./install.sh -y
```

Flags: `--hasvk=no` (modern GPU), `--skip-renga`, `--skip-deps`, `--launch`.

Step-by-step scripts remain under `scripts/`.
## License notes

- **This repo:** MIT (see [LICENSE](LICENSE)) — our scripts/configs only.
- **Renga:** commercial product of Renga Software / ASCON. Get the installer from the vendor.
- **vcrun / fonts:** fetched by winetricks from Microsoft; not redistributed here.

> [!WARNING]
> **Guardant** (Renga licensing) has **not been tested** with this setup. Key / Control Center behaviour under Wine is unverified.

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

Unofficial guide. Renga is Windows-oriented CAD/BIM software; Wine compatibility is best-effort and may regress with new builds. Prefer a Windows machine or VM for production work.
