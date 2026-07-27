#!/usr/bin/env bash
# Apply project configs to an existing Bottles bottle named Renga.
# Installs DXVK 2.4.1 DLLs, copies dxvk.conf / Settings.ini, patches bottle.yml.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BOTTLES_DATA="${BOTTLES_DATA:-$HOME/.var/app/com.usebottles.bottles/data/bottles}"
BOTTLE_NAME="${BOTTLE_NAME:-Renga}"
BOTTLE="$BOTTLES_DATA/bottles/$BOTTLE_NAME"
DXVK_VER="dxvk-2.4.1"
RUNNER_NAME="lutris-GE-Proton8-26-x86_64"
USE_HASVK="${USE_HASVK:-auto}"  # auto|yes|no

[[ -d "$BOTTLE" ]] || {
  echo "ERROR: bottle not found: $BOTTLE" >&2
  echo "Create an Application bottle named '$BOTTLE_NAME' in Bottles first." >&2
  exit 1
}
[[ -d "$BOTTLES_DATA/dxvk/$DXVK_VER" ]] || {
  echo "ERROR: $DXVK_VER missing. Run scripts/install-components.sh first." >&2
  exit 1
}
[[ -d "$BOTTLES_DATA/runners/$RUNNER_NAME" ]] || {
  echo "ERROR: runner $RUNNER_NAME missing. Run scripts/install-components.sh first." >&2
  exit 1
}

# Detect Broadwell / need HASVK
need_hasvk=0
case "$USE_HASVK" in
  yes) need_hasvk=1 ;;
  no) need_hasvk=0 ;;
  auto)
    if vulkaninfo --summary 2>/dev/null | grep -qiE 'Iris.*6100|Broadwell|BDW'; then
      need_hasvk=1
    elif [[ -e /sys/class/drm/card0/device/device ]]; then
      # Heuristic: leave HASVK on by default for safety on old Intel; user can USE_HASVK=no
      if lspci 2>/dev/null | grep -qi 'Iris.*6100\|HD Graphics 5500\|HD Graphics 6000'; then
        need_hasvk=1
      fi
    fi
    ;;
esac

echo "Bottle: $BOTTLE"
echo "HASVK: $need_hasvk (USE_HASVK=$USE_HASVK)"

# Copy dxvk.conf next to bottle
cp -a "$REPO_ROOT/configs/dxvk.conf" "$BOTTLE/dxvk.conf"

# Install DXVK DLLs into prefix
cp -a "$BOTTLES_DATA/dxvk/$DXVK_VER/x64/"*.dll "$BOTTLE/drive_c/windows/system32/"
cp -a "$BOTTLES_DATA/dxvk/$DXVK_VER/x32/"*.dll "$BOTTLE/drive_c/windows/syswow64/"

# Settings.ini (create AppData dirs if Renga already ran once)
SETTINGS_DIR="$BOTTLE/drive_c/users/steamuser/AppData/Local/Renga Software/Renga Professional"
if [[ -d "$SETTINGS_DIR" ]] || [[ -d "$BOTTLE/drive_c/Program Files/Renga Professional" ]]; then
  mkdir -p "$SETTINGS_DIR"
  cp -a "$REPO_ROOT/configs/Settings.ini" "$SETTINGS_DIR/Settings.ini"
  echo "Wrote Settings.ini"
else
  echo "NOTE: Renga not installed yet; skip Settings.ini (re-run after install)."
fi

# Build bottle.yml from template
TMP="$(mktemp)"
sed "s|__BOTTLE_ROOT__|$BOTTLE|g" "$REPO_ROOT/configs/bottle.yml.template" > "$TMP"

if [[ "$need_hasvk" -eq 0 ]]; then
  # Strip HASVK ICD lines; keep DXVK_CONFIG_FILE
  python3 - "$TMP" <<'PY'
import sys
from pathlib import Path
p = Path(sys.argv[1])
lines = p.read_text().splitlines(True)
out = []
skip_keys = ("VK_ICD_FILENAMES:", "VK_DRIVER_FILES:")
for line in lines:
    if any(k in line for k in skip_keys):
        continue
    out.append(line)
p.write_text("".join(out))
PY
fi

# Preserve Creation_Date / External_Programs path quirks if bottle.yml exists:
# Prefer merging key fields into existing yml rather than full overwrite when possible.
if [[ -f "$BOTTLE/bottle.yml" ]]; then
  cp -a "$BOTTLE/bottle.yml" "$BOTTLE/bottle.yml.bak-setup"
  python3 - "$BOTTLE/bottle.yml" "$TMP" "$BOTTLE/dxvk.conf" "$need_hasvk" <<'PY'
import re, sys
from pathlib import Path
yml_path = Path(sys.argv[1])
template = Path(sys.argv[2]).read_text()
dxvk_conf = sys.argv[3]
need_hasvk = sys.argv[4] == "1"
text = yml_path.read_text()

def set_top(key, value, text):
    if re.search(rf'(?m)^{re.escape(key)}:', text):
        return re.sub(rf'(?m)^{re.escape(key)}:.*$', f'{key}: {value}', text, count=1)
    return text

text = set_top("DXVK", "dxvk-2.4.1", text)
text = set_top("Runner", "lutris-GE-Proton8-26-x86_64", text)

# Parameters
text = re.sub(r'(?m)^(\s*custom_dpi:\s*).*$', r'\g<1>96', text, count=1)
text = re.sub(r'(?m)^(\s*mouse_warp:\s*).*$', r'\g<1>false', text, count=1)
text = re.sub(r'(?m)^(\s*sync:\s*).*$', r'\g<1>esync', text, count=1)
text = re.sub(r'(?m)^(\s*dxvk:\s*)false\b', r'\g<1>true', text)
text = re.sub(r'(?m)^(\s*vkd3d:\s*)true\b', r'\g<1>false', text)

# Environment_Variables block: ensure DXVK_CONFIG_FILE and optional HASVK
env_block = [
    f"    DXVK_CONFIG_FILE: {dxvk_conf}\n",
]
if need_hasvk:
    env_block = [
        "    VK_ICD_FILENAMES: /usr/share/vulkan/icd.d/intel_hasvk_icd.x86_64.json\n",
        "    VK_DRIVER_FILES: /usr/share/vulkan/icd.d/intel_hasvk_icd.x86_64.json\n",
    ] + env_block

if re.search(r'(?m)^Environment_Variables:\s*\{\}\s*$', text):
    text = re.sub(
        r'(?m)^Environment_Variables:\s*\{\}\s*$',
        "Environment_Variables:\n" + "".join(env_block),
        text,
        count=1,
    )
elif re.search(r'(?m)^Environment_Variables:\s*$', text):
    # Replace indented keys until next top-level key
    parts = re.split(r'(?m)^(Environment_Variables:\s*\n)', text, maxsplit=1)
    if len(parts) == 3:
        head, mid, rest = parts
        # drop old env lines
        rest_lines = rest.splitlines(True)
        i = 0
        while i < len(rest_lines) and (rest_lines[i].startswith(" ") or rest_lines[i].startswith("\t")):
            i += 1
        rest = "".join(env_block) + "".join(rest_lines[i:])
        text = head + mid + rest
else:
    # Insert after Environment:
    text = re.sub(
        r'(?m)^(Environment:.*\n)',
        r'\1Environment_Variables:\n' + "".join(env_block),
        text,
        count=1,
    )

yml_path.write_text(text)
print("Patched existing bottle.yml (backup: bottle.yml.bak-setup)")
PY
else
  cp -a "$TMP" "$BOTTLE/bottle.yml"
  echo "Wrote new bottle.yml from template"
fi
rm -f "$TMP"

# Install launch helper
LAUNCH="$HOME/bin/renga"
mkdir -p "$HOME/bin"
cp -a "$REPO_ROOT/scripts/launch-renga.sh" "$LAUNCH"
chmod +x "$LAUNCH"
# Rewrite default DXVK_CONFIG_FILE in launcher for this bottle
sed -i "s|__BOTTLE_ROOT__|$BOTTLE|g" "$LAUNCH" 2>/dev/null || true
# launch-renga.sh uses env default; also install symlink
ln -sfn "$LAUNCH" "$HOME/.local/bin/renga" 2>/dev/null || true

echo
echo "Applied configs to bottle '$BOTTLE_NAME'."
echo "Recommended deps (download Microsoft bits via winetricks — not shipped here):"
echo "  vcrun2022, corefonts, tahoma"
echo "Launch: $LAUNCH   or: scripts/launch-renga.sh"
