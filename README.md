# Renga Professional on Linux (Bottles recipe)

Reproducible **Bottles + Wine-GE + DXVK** setup for [Renga BIM](https://rengabim.com/) on Linux.
Validated on **Intel Iris 6100 (Broadwell)** with interactive **wall preview during creation**.

This repository ships **scripts and configs only**. It does **not** include:

- Renga installers / MSI / ZIP
- Microsoft Visual C++ runtimes or fonts
- A full Wine bottle dump

You download those separately under their own licenses.

## Known-good stack

| Component | Version / setting |
|-----------|-------------------|
| Bottles | Flatpak `com.usebottles.bottles` |
| Runner | **Wine-GE 8-26** (`lutris-GE-Proton8-26-x86_64`) |
| DXVK | **2.4.1** (not 3.x on Iris — needs Vulkan 1.3 features) |
| Vulkan ICD (Iris 6100) | Mesa **HASVK** `intel_hasvk_icd.x86_64.json` (Flatpak path) |
| Critical DXVK option | `dxgi.presentFromCpu = True` |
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
# or install helper: cp scripts/launch-renga.sh ~/bin/renga && chmod +x ~/bin/renga
```

On **modern GPUs** (not Broadwell):

```bash
USE_HASVK=no ./scripts/apply-bottle-config.sh
RENGA_USE_HASVK=no ./scripts/launch-renga.sh
```

## License notes

- **This repo:** MIT (see [LICENSE](LICENSE)) — covers our scripts/configs only.
- **Renga:** commercial product of Renga Software / ASCON. Obtain installer and license from the vendor. Without a license you typically get **Reduced Functionality Mode**; Guardant licensing often fails under Wine.
- **vcrun / fonts:** fetched by winetricks from Microsoft; not redistributed here.

## Host tips

1. Set desktop **scale to 100%** (or match Wine DPI carefully). Fractional / 200% scale caused UI panel artifacts in testing.
2. Keep **hardware rendering** enabled in Renga (`EnableHardwareRenderingAcceleration=true`) for live geometry preview.
3. Do **not** remove `dxgi.presentFromCpu = True` unless you re-test wall-creation preview.

## Layout

```
configs/   dxvk.conf, Settings.ini, bottle.yml.template
scripts/   install-components, download-renga, apply-bottle-config, launch-renga
docs/      TROUBLESHOOTING.md
```

## Disclaimer

Unofficial community recipe. Renga is Windows-oriented CAD/BIM software; Wine compatibility is best-effort and may regress with new Renga or Wine builds. Prefer a Windows machine or VM for production work.
