# Troubleshooting

## No wall / geometry preview while drawing

1. Confirm DXVK **2.4.1** is installed in the bottle (`d3d11.dll` from dxvk-2.4.1).
2. Confirm [`configs/dxvk.conf`](../configs/dxvk.conf) has `dxgi.presentFromCpu = True` and `DXVK_CONFIG_FILE` points at it.
3. Renga `EnableHardwareRenderingAcceleration` must be **true**.
4. Do not use DXVK 3.x on Iris 6100 / GPUs without Vulkan 1.3 `descriptorIndexing`.

## Black screen / DXVK fails to create device (Iris 6100)

Force HASVK inside Flatpak:

```text
VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/intel_hasvk_icd.x86_64.json
VK_DRIVER_FILES=/usr/share/vulkan/icd.d/intel_hasvk_icd.x86_64.json
```

Host path `intel_hasvk_icd.json` (without `.x86_64`) often **does not exist** inside the Flatpak sandbox.

## UI panels look broken / doubled / jittery

Set the **Linux desktop UI scale to 100%**. Bottle `custom_dpi` alone did not fix this in testing; host scale did.

## Mouse lag / stutter when creating walls

Recipe defaults: `sync: esync`, `mouse_warp: false`, `dxgi.syncInterval = 0`, `CachedDrawingBufferCount=4`.

If tearing appears, set `dxgi.syncInterval = 1` in `dxvk.conf`.

Weak integrated GPUs will still feel slow; this is expected.

## Reduced Functionality Mode / License: None

Guardant Control Center often cannot be reached from Wine. Use a real Windows license path (Windows PC, VM, or vendor-supported licensing) for full features.

## Stub errors about gpedit / BrowseForGPO

Some installs need a stub `gpedit.dll`. Create an empty DLL or use a known Wine stub if the installer/app fails on `BrowseForGPO`.

## Rollback ideas

- Re-copy `configs/dxvk.conf` and re-run `apply-bottle-config.sh`.
- Reinstall DXVK 2.4.1 DLLs from `~/.var/app/com.usebottles.bottles/data/bottles/dxvk/dxvk-2.4.1/`.
- Avoid jumping to DXVK 3.x or disabling `presentFromCpu` without a smoke test of wall preview.
