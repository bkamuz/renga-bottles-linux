#!/usr/bin/env bash
# Download official Renga Professional ZIP (user accepts Renga license separately).
# Does not install; only fetches the vendor archive.
set -euo pipefail

OUT_DIR="${OUT_DIR:-$HOME/Downloads}"
# Official English download page lists this ZIP; override if URL changes.
RENGA_ZIP_URL="${RENGA_ZIP_URL:-https://dl.rengabim.com/RengaProfessional.zip}"
OUT_FILE="$OUT_DIR/RengaProfessional.zip"

mkdir -p "$OUT_DIR"
echo "Downloading Renga Professional installer archive..."
echo "Source: $RENGA_ZIP_URL"
echo "You are responsible for complying with Renga Software license terms."
curl -L --fail --progress-bar -o "$OUT_FILE" "$RENGA_ZIP_URL"
ls -lh "$OUT_FILE"
echo
echo "Extract and run the MSI inside your Bottles Renga bottle, for example:"
echo "  unzip -d \"$OUT_DIR/RengaInstall\" \"$OUT_FILE\""
echo "  flatpak run --command=bottles-cli com.usebottles.bottles run -b Renga -e \"\$OUT_DIR/RengaInstall/x64/\"*.msi"
echo "(Adjust path to the MSI after unzip; layout may vary by version.)"
