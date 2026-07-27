#!/usr/bin/env bash
# Download Wine-GE 8-26 and DXVK 2.4.1 into Flatpak Bottles data dirs.
# Does NOT download Renga or Microsoft runtimes.
set -euo pipefail

BOTTLES_DATA="${BOTTLES_DATA:-$HOME/.var/app/com.usebottles.bottles/data/bottles}"
RUNNER_NAME="lutris-GE-Proton8-26-x86_64"
DXVK_VER="dxvk-2.4.1"
DXVK_TAG="v2.4.1"

# GloriousEggroll Wine-GE release used by Bottles/Lutris naming
WINE_GE_URL="${WINE_GE_URL:-https://github.com/GloriousEggroll/wine-ge-custom/releases/download/GE-Proton8-26/wine-lutris-GE-Proton8-26-x86_64.tar.xz}"
DXVK_URL="${DXVK_URL:-https://github.com/doitsujin/dxvk/releases/download/${DXVK_TAG}/${DXVK_VER}.tar.gz}"

mkdir -p "$BOTTLES_DATA/runners" "$BOTTLES_DATA/dxvk" "$BOTTLES_DATA/temp"
cd "$BOTTLES_DATA/temp"

if [[ ! -d "$BOTTLES_DATA/runners/$RUNNER_NAME" ]]; then
  echo "Downloading Wine-GE 8-26..."
  curl -L --fail --progress-bar -o wine-ge.tar.xz "$WINE_GE_URL"
  echo "Extracting runner..."
  tar -xJf wine-ge.tar.xz -C "$BOTTLES_DATA/runners/"
  # Normalize folder name if tarball uses a different top-level name
  if [[ ! -d "$BOTTLES_DATA/runners/$RUNNER_NAME" ]]; then
    found="$(find "$BOTTLES_DATA/runners" -maxdepth 1 -type d -name '*GE-Proton8-26*' | head -1 || true)"
    if [[ -n "${found:-}" && "$found" != "$BOTTLES_DATA/runners/$RUNNER_NAME" ]]; then
      mv "$found" "$BOTTLES_DATA/runners/$RUNNER_NAME"
    fi
  fi
  [[ -d "$BOTTLES_DATA/runners/$RUNNER_NAME" ]] || {
    echo "ERROR: runner folder $RUNNER_NAME not found after extract" >&2
    ls -la "$BOTTLES_DATA/runners/" >&2
    exit 1
  }
  echo "Runner OK: $BOTTLES_DATA/runners/$RUNNER_NAME"
else
  echo "Runner already present: $RUNNER_NAME"
fi

if [[ ! -d "$BOTTLES_DATA/dxvk/$DXVK_VER" ]]; then
  echo "Downloading $DXVK_VER..."
  curl -L --fail --progress-bar -o "${DXVK_VER}.tar.gz" "$DXVK_URL"
  tar -xzf "${DXVK_VER}.tar.gz" -C "$BOTTLES_DATA/dxvk/"
  # Official tarball extracts to dxvk-2.4.1/ with x32 x64
  [[ -d "$BOTTLES_DATA/dxvk/$DXVK_VER/x64" ]] || {
    echo "ERROR: unexpected DXVK layout" >&2
    ls -la "$BOTTLES_DATA/dxvk/" >&2
    exit 1
  }
  echo "DXVK OK: $BOTTLES_DATA/dxvk/$DXVK_VER"
else
  echo "DXVK already present: $DXVK_VER"
fi

echo
echo "Done. Next:"
echo "  1. Create an Application bottle named Renga in Bottles (Windows 10)."
echo "  2. Install Renga via scripts/download-renga.sh + MSI in the bottle."
echo "  3. Run scripts/apply-bottle-config.sh"
