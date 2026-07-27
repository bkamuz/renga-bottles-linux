#!/usr/bin/env bash
# Единый установщик Renga через Bottles.
# Usage:
#   ./install.sh              # интерактивно
#   ./install.sh -y           # всё подтвердить (то же, что --yes / --all)
#   curl -fsSL https://raw.githubusercontent.com/bkamuz/renga-bottles-linux/main/install.sh | bash -s -- -y
set -euo pipefail

REPO_URL="${REPO_URL:-https://github.com/bkamuz/renga-bottles-linux.git}"
REPO_DIR="${REPO_DIR:-$HOME/renga-bottles-linux}"
BOTTLE_NAME="${BOTTLE_NAME:-Renga}"
BOTTLES_DATA="${BOTTLES_DATA:-$HOME/.var/app/com.usebottles.bottles/data/bottles}"
BOTTLE="$BOTTLES_DATA/bottles/$BOTTLE_NAME"
RUNNER_NAME="lutris-GE-Proton8-26-x86_64"
DXVK_VER="dxvk-2.4.1"
DOWNLOADS="${DOWNLOADS:-$HOME/Downloads}"
RENGA_ZIP_URL="${RENGA_ZIP_URL:-https://dl.rengabim.com/RengaProfessional.zip}"

YES=0
USE_HASVK="${USE_HASVK:-auto}"
SKIP_RENGA=0
SKIP_DEPS=0
LAUNCH_AFTER=0

usage() {
  cat <<'EOF'
Установка Renga Professional через Flatpak Bottles (рецепт renga-bottles-linux).

Usage: install.sh [options]

  -y, --yes, --all   Без вопросов: согласиться на все шаги
  --hasvk=auto|yes|no   Vulkan HASVK (Iris 6100 / Broadwell: auto или yes)
  --skip-renga       Не скачивать и не ставить MSI Renga
  --skip-deps        Не ставить vcrun2022/corefonts/tahoma через winetricks
  --launch           После установки запустить Renga
  -h, --help         Справка

Основной способ:
  curl -fsSL https://raw.githubusercontent.com/bkamuz/renga-bottles-linux/main/install.sh | bash -s -- -y

Дополнительно:
  git clone https://github.com/bkamuz/renga-bottles-linux.git
  cd renga-bottles-linux && ./install.sh        # интерактивно
  ./install.sh -y                               # локально без вопросов
EOF
}

log() { printf '==> %s\n' "$*"; }
warn() { printf 'WARN: %s\n' "$*" >&2; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

ask_yn() {
  # ask_yn "Question?" default_y_or_n
  local q="$1" def="${2:-y}" ans
  if [[ "$YES" -eq 1 ]]; then
    [[ "$def" == "y" ]] && return 0 || return 1
  fi
  local hint="[Y/n]"
  [[ "$def" == "n" ]] && hint="[y/N]"
  read -r -p "$q $hint " ans || true
  ans="${ans:-$def}"
  case "${ans,,}" in
    y|yes|д|да) return 0 ;;
    *) return 1 ;;
  esac
}

for arg in "$@"; do
  case "$arg" in
    -y|--yes|--all) YES=1 ;;
    --hasvk=*) USE_HASVK="${arg#*=}" ;;
    --skip-renga) SKIP_RENGA=1 ;;
    --skip-deps) SKIP_DEPS=1 ;;
    --launch) LAUNCH_AFTER=1 ;;
    -h|--help) usage; exit 0 ;;
    *) die "Unknown option: $arg (see --help)" ;;
  esac
done

# --- Resolve repo root (support curl | bash) ---
SCRIPT_PATH="${BASH_SOURCE[0]:-}"
if [[ -n "$SCRIPT_PATH" && -f "$SCRIPT_PATH" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"
else
  SCRIPT_DIR=""
fi

if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/scripts/install-components.sh" ]]; then
  REPO_ROOT="$SCRIPT_DIR"
elif [[ -f "$REPO_DIR/scripts/install-components.sh" ]]; then
  REPO_ROOT="$REPO_DIR"
else
  log "Клонирую репозиторий в $REPO_DIR ..."
  if [[ -d "$REPO_DIR/.git" ]]; then
    git -C "$REPO_DIR" pull --ff-only || true
  else
    git clone --depth 1 "$REPO_URL" "$REPO_DIR"
  fi
  REPO_ROOT="$REPO_DIR"
  # Re-exec from cloned tree so relative paths work
  exec bash "$REPO_ROOT/install.sh" "$@"
fi

chmod +x "$REPO_ROOT"/scripts/*.sh "$REPO_ROOT/install.sh" 2>/dev/null || true

log "Репозиторий: $REPO_ROOT"
log "Bottle: $BOTTLE_NAME  HASVK=$USE_HASVK  yes=$YES"

# --- Flatpak + Bottles ---
if ! command -v flatpak >/dev/null 2>&1; then
  die "Нужен flatpak. Установите: sudo apt install flatpak  (или пакет вашей ОС)"
fi

if ! flatpak info com.usebottles.bottles >/dev/null 2>&1; then
  if ask_yn "Установить Bottles из Flathub?" y; then
    log "Устанавливаю Bottles..."
    flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
    flatpak install -y --user flathub com.usebottles.bottles
  else
    die "Bottles не установлен"
  fi
fi

flatpak override --user --filesystem=home com.usebottles.bottles 2>/dev/null || true

bottles_cli() {
  flatpak run --command=bottles-cli com.usebottles.bottles "$@"
}

# --- Runner + DXVK ---
log "Устанавливаю Wine-GE 8-26 и DXVK 2.4.1..."
"$REPO_ROOT/scripts/install-components.sh"

# --- Create bottle ---
if [[ ! -d "$BOTTLE" ]]; then
  if ask_yn "Создать bottle «$BOTTLE_NAME» (Application)?" y; then
    log "Создаю bottle..."
    bottles_cli new \
      --bottle-name "$BOTTLE_NAME" \
      --environment application \
      --arch win64 \
      --runner "$RUNNER_NAME" \
      --dxvk "$DXVK_VER" || die "Не удалось создать bottle"
  else
    die "Bottle не существует: $BOTTLE"
  fi
else
  log "Bottle уже есть: $BOTTLE"
fi

# --- Download + install Renga ---
RENGA_EXE="$BOTTLE/drive_c/Program Files/Renga Professional/Renga.exe"
if [[ "$SKIP_RENGA" -eq 1 ]]; then
  log "Пропуск установки Renga (--skip-renga)"
elif [[ -f "$RENGA_EXE" ]]; then
  log "Renga уже установлена в bottle"
elif ask_yn "Скачать и установить Renga Professional (официальный ZIP, лицензия вендора)?" y; then
  mkdir -p "$DOWNLOADS"
  ZIP="$DOWNLOADS/RengaProfessional.zip"
  if [[ ! -f "$ZIP" ]]; then
    log "Скачиваю $RENGA_ZIP_URL ..."
    echo "Вы принимаете лицензию Renga Software / ASCON отдельно от этого скрипта."
    curl -L --fail --progress-bar -o "$ZIP" "$RENGA_ZIP_URL"
  else
    log "ZIP уже есть: $ZIP"
  fi
  EXTRACT="$DOWNLOADS/RengaInstall"
  rm -rf "$EXTRACT"
  mkdir -p "$EXTRACT"
  unzip -qo "$ZIP" -d "$EXTRACT"
  MSI="$(find "$EXTRACT" -iname '*.msi' | head -1 || true)"
  [[ -n "${MSI:-}" ]] || die "MSI не найден в архиве (проверьте структуру ZIP)"
  log "Устанавливаю MSI: $MSI"
  log "(окно установщика Wine может потребовать «Далее» вручную)"
  bottles_cli run -b "$BOTTLE_NAME" -e "$MSI" || warn "Установщик завершился с кодом $? — проверьте, появился ли Renga.exe"
  if [[ ! -f "$RENGA_EXE" ]]; then
    # Alternate user folder names
    if find "$BOTTLE/drive_c/Program Files" -iname 'Renga.exe' 2>/dev/null | grep -q .; then
      log "Renga.exe найден"
    else
      warn "Renga.exe не найден. Доустановите MSI из Bottles GUI, затем снова: ./install.sh -y --skip-renga"
    fi
  fi
else
  warn "Установка Renga пропущена"
fi

# Register program if exe exists but not in bottle programs
if [[ -f "$RENGA_EXE" ]]; then
  bottles_cli add -b "$BOTTLE_NAME" -n "Renga Professional" -p "C:\\Program Files\\Renga Professional\\Renga.exe" 2>/dev/null || true
fi

# --- winetricks deps ---
if [[ "$SKIP_DEPS" -eq 1 ]]; then
  log "Пропуск winetricks (--skip-deps)"
elif ask_yn "Установить vcrun2022, corefonts, tahoma через winetricks?" y; then
  log "winetricks (может занять несколько минут)..."
  WT="$BOTTLES_DATA/temp/winetricks"
  if [[ ! -f "$WT" ]]; then
    curl -L --fail -o "$WT" "https://raw.githubusercontent.com/Winetricks/winetricks/master/src/winetricks"
    chmod +x "$WT"
  fi
  flatpak run --command=bash com.usebottles.bottles -c "
    set -e
    export PATH=/var/data/bottles/runners/$RUNNER_NAME/bin:\$PATH
    export WINEPREFIX=/var/data/bottles/bottles/$BOTTLE_NAME
    export WINE=/var/data/bottles/runners/$RUNNER_NAME/bin/wine64
    bash /var/data/bottles/temp/winetricks -q vcrun2022 corefonts tahoma
  " || warn "winetricks завершился с ошибкой — при необходимости поставьте зависимости вручную"
fi

# --- Apply recipe ---
log "Применяю конфиги рецепта..."
USE_HASVK="$USE_HASVK" BOTTLE_NAME="$BOTTLE_NAME" "$REPO_ROOT/scripts/apply-bottle-config.sh"

# --- Launcher ---
mkdir -p "$HOME/bin" "$HOME/.local/bin"
cp -a "$REPO_ROOT/scripts/launch-renga.sh" "$HOME/bin/renga"
chmod +x "$HOME/bin/renga"
ln -sfn "$HOME/bin/renga" "$HOME/.local/bin/renga"
# Ensure PATH hint
case ":$PATH:" in
  *":$HOME/bin:"*|*:$HOME/.local/bin:*) ;;
  *) warn "Добавьте в PATH: export PATH=\"\$HOME/bin:\$HOME/.local/bin:\$PATH\"" ;;
esac

log "Готово."
echo
echo "Запуск:  renga"
echo "Или:     $REPO_ROOT/scripts/launch-renga.sh"
echo
echo "Масштаб UI Linux лучше 100%. Лицензию Renga оформляйте отдельно у вендора."

if [[ "$LAUNCH_AFTER" -eq 1 ]]; then
  log "Запускаю Renga..."
  exec "$HOME/bin/renga"
fi
