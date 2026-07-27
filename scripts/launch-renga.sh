#!/usr/bin/env bash
# Launch Renga Professional via Flatpak Bottles with project env.
set -euo pipefail

BOTTLES_DATA="${BOTTLES_DATA:-$HOME/.var/app/com.usebottles.bottles/data/bottles}"
BOTTLE_NAME="${BOTTLE_NAME:-Renga}"
BOTTLE="${BOTTLE:-$BOTTLES_DATA/bottles/$BOTTLE_NAME}"

export DXVK_CONFIG_FILE="${DXVK_CONFIG_FILE:-$BOTTLE/dxvk.conf}"

FLATPAK_ENV=(--env=DXVK_CONFIG_FILE="$DXVK_CONFIG_FILE")

# Broadwell / Iris 6100: Flatpak HASVK ICD. Set RENGA_USE_HASVK=no on modern GPUs.
if [[ "${RENGA_USE_HASVK:-yes}" != "no" ]]; then
  export VK_ICD_FILENAMES="${VK_ICD_FILENAMES:-/usr/share/vulkan/icd.d/intel_hasvk_icd.x86_64.json}"
  export VK_DRIVER_FILES="${VK_DRIVER_FILES:-/usr/share/vulkan/icd.d/intel_hasvk_icd.x86_64.json}"
  FLATPAK_ENV+=(--env=VK_ICD_FILENAMES="$VK_ICD_FILENAMES")
  FLATPAK_ENV+=(--env=VK_DRIVER_FILES="$VK_DRIVER_FILES")
fi

exec flatpak run \
  "${FLATPAK_ENV[@]}" \
  --command=bottles-cli com.usebottles.bottles run -b "$BOTTLE_NAME" -p "Renga Professional" "$@"
