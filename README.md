# Hackintosh: Huawei MateBook D14 2024 (i5-13420H) — macOS Tahoe 26.7.1

OpenCore EFI for the **Huawei MateBook D14 2024** with the Intel UHD iGPU, running **macOS Tahoe 26.7.1 (25G241)**
with working **GPU acceleration**, dual-booting with Windows 11.

> Built on the [D14 2024/2025 EFI by tsy0281-sketch](https://github.com/tsy0281-sketch/Huawei-MateBook-D14-2024-and-2025-EFI-for-macOS26)
> and the [D16 2024 EFI by olaf11071107](https://github.com/olaf11071107/Hackintosh-Huawei-Matebook-D16-2024-iGPU-i5-13th-Gen).
> What this repo adds: a touchpad that no longer drops out, a working Bluetooth fix, the native Wi-Fi menu
> (ForbiddenItlwm) and the brightness slider together in one tested config.

## Hardware

| Part | Model |
|---|---|
| CPU | Intel Core i5-13420H (Raptor Lake-P, 4P+4E) |
| iGPU | Intel UHD Graphics `8086:A7A8`, 48 EU |
| Wi-Fi / BT | Intel AX201 CNVi `8086:51F1` / USB `8087:0026` |
| Audio | Senary SN6140 |
| Touchpad | FocalTech BLTP7840, I2C HID on `8086:51E8` (`\_SB.PC00.I2C0.TPDX`, address `0x2C`) |
| Bootloader | OpenCore 1.0.8, SMBIOS `MacBookPro16,2` |

## Status

| Feature | Status | Notes |
|---|---|---|
| GPU acceleration (Metal) | Works | NootedGreen in EFI + in-OS stack, see [Graphics](#graphics-acceleration) |
| Brightness slider + Fn keys | Works | WhateverGreen 1.7.2 + `SSDT-PNLF`, `SSDT-HWFN`, `ngreenblmax=17741` |
| Wi-Fi (native menu) | Works | ForbiddenItlwm 0.7.0-beta.3 (Tahoe). Router must use WPA2-AES, not WPA/WPA2 TKIP mixed |
| Bluetooth | Works | Needs the BlueToolFixup NVRAM keys, see [Bluetooth](#bluetooth) |
| Bluetooth audio | Works on 5 GHz Wi-Fi | Stutters when Wi-Fi is on 2.4 GHz (shared antenna) |
| Speakers | Works | SN6140-patched AppleALC 1.9.6 + SimpleHDA 1.0.1, `alcid=15` |
| Touchpad | Works | Polling mode + patched VoodooI2C, see [Touchpad](#touchpad) |
| Keyboard, battery, USB, App Store | Works | |
| 3.5 mm headphone jack | Not working | Detected, no sound. Use Bluetooth or a USB-C audio adapter |
| HDMI / USB-C display out | Not working | No hotplug events; ports are Type-C (TC) ports the backported driver can't drive |
| Sleep | Not working | Never wakes. Keep it disabled |
| AirDrop / Handoff | Not tested | `BTLEAdvFixup` + `-btleadv` hang the boot on this machine, so they are left out |
| Fingerprint | Not supported | |

**Do not update macOS past 25G241.** The graphics stack is tied to this build.

## Repository layout

```
EFI/              OpenCore EFI (copy to the ESP / OpenCore partition)
acpi/             Decompiled sources of the SSDTs in EFI/OC/ACPI
patches/          VoodooI2C touchpad patch (source of the bundled kexts)
```

## Before you boot

1. **Generate your own SMBIOS.** `config.plist` → `PlatformInfo` → `Generic` contains placeholders
   (`SystemSerialNumber`, `MLB`, `SystemUUID`, `ROM`). Generate a `MacBookPro16,2` set with
   [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS); use your Wi-Fi MAC for `ROM`.
2. **BIOS:** disable Secure Boot.
3. **Windows dual boot:** turn off Windows *Device Encryption* before creating partitions. Otherwise new
   partitions get BitLocker-encrypted silently and the firmware can't boot OpenCore. Check with `manage-bde -status`.
4. `boot-args` contain `itlwm_cc=RU` (Wi-Fi country code). Change it to your country.

## Install

The EFI can live on the Windows ESP or on a separate FAT32 partition (this setup uses a separate ~2 GB
`OPENCORE` partition and leaves the Windows ESP untouched).

1. Copy `EFI` to a USB stick or the OpenCore partition, add the macOS 26 recovery (`com.apple.recovery.boot`).
2. Boot it via **F12**. For a separate partition add a firmware boot entry from Windows (admin PowerShell):
   ```
   bcdedit /copy "{bootmgr}" /d "OpenCore"
   bcdedit /set "{GUID}" path \EFI\OC\OpenCore.efi
   bcdedit /set "{GUID}" device partition=X:
   bcdedit /set "{fwbootmgr}" displayorder "{GUID}" /addlast
   ```
   (`{GUID}` comes from the first command, `X:` is the letter of the OpenCore partition.)
3. Install macOS 26.7.1. The touchpad does not work in recovery, use a USB mouse.
4. After the first boot, install the [graphics stack](#graphics-acceleration).

**Reset NVRAM** in OpenCore wipes the BIOS boot entries. `ResetNvramEntry.efi` is configured with
`--preserve-boot` to avoid this.

## Graphics acceleration

The EFI alone gives an 8 MB framebuffer without acceleration. Full acceleration needs:

1. `NootedGreen.kext` from the D14 reference EFI (already in this EFI). The NootedGreen built by the X1 Carbon
   project panics on this machine at `IntelAccelerator::start`, so don't replace it.
2. The in-OS Tiger Lake driver stack from
   [Hackintosh-X1Carbon-G11-IrisXe-Tahoe](https://github.com/dssoftx/Hackintosh-X1Carbon-G11-IrisXe-Tahoe):
   run its `install.sh` (needs internet and Xcode Command Line Tools; `csr-active-config` is already `130A0000`).
3. WhateverGreen 1.7.2 loads right after Lilu (for the brightness slider only).

Do not combine NootedGreen with WhateverXe.

## Touchpad

The touchpad interrupt never reaches VoodooGPIO on this board, so it runs in polling mode
(`-vi2c-force-polling` + `SSDT-TPDX`). With stock VoodooI2C the bus floods with
`lost arbitration` errors and the touchpad dies until reboot (a known issue in the D14/D16 EFIs).

This EFI ships a patched VoodooI2C (master + [recovery patch](patches/)) with the SDA hold time raised to
300 ns. With it the touchpad stays alive. Kernel log lines are prefixed `VI2CFIX`.

## Bluetooth

BlueToolFixup 2.7+ only accepts the Intel controller when these NVRAM keys exist
(`NVRAM` → `Add` and `Delete` → `7C436110-AB2A-4BBB-A880-FE41995C9F82`):

| Key | Type | Value |
|---|---|---|
| `bluetoothExternalDongleFailed` | Data | `00` |
| `bluetoothInternalControllerInfo` | Data | 14 zero bytes |

Without them `system_profiler SPBluetoothDataType` shows `Address: NULL`.

## Boot arguments

| Argument | Purpose |
|---|---|
| `ngreen-*`, `-ngreen*`, `ngreenSched=4`, `ngreenV142=3`, `gfxrst=1`, `-allow3d`, `-disablegfxfirmware` | NootedGreen graphics |
| `ngreenblmax=17741` | Backlight maximum for this panel |
| `-vi2c-force-polling` | Touchpad polling mode |
| `alcid=15` | AppleALC layout for SN6140 |
| `-ibtcompatbeta` | IntelBluetoothFirmware on macOS 26 |
| `itlwm_cc=RU -noht40 -novht` | Wi-Fi country code and channel width options (carried over from itlwm) |
| `amfi_get_out_of_my_way=1` | Relaxes AMFI (kept from the base config) |
| `-v keepsyms=1 debug=0x100 msgbuf=1048576` | Verbose boot and debugging; remove `-v` for a quiet boot |

## Power

Disable sleep (it never wakes):

```
sudo pmset -a sleep 0 hibernatemode 0 standby 0 autopoweroff 0
```

## Troubleshooting

- **Screen blacks out randomly:** check for a magnetic case — it triggers the lid sensor.
- **Wi-Fi drops every 10–15 s:** set the router to WPA2-PSK AES only.
- **Hang at `EXITBS:START`:** this config already has `DevirtualiseMmio` + `MmioWhitelist`,
  `UpdateSMBIOSMode=Custom`, `ReleaseUsbOwnership`.

## Credits

- **OpenCore**, **Lilu**, **VirtualSMC**, **AppleALC**, **WhateverGreen**, **BrcmPatchRAM / BlueToolFixup**, **RestrictEvents**, **NVMeFix**, **BrightnessKeys** — Acidanthera and contributors
- **NootedGreen** — StezzaPilot; Raptor Lake / X1 Carbon port and in-OS stack by [dssoftx](https://github.com/dssoftx/Hackintosh-X1Carbon-G11-IrisXe-Tahoe)
- **D14 base EFI** (NootedGreen build, SSDTs, audio) — [tsy0281-sketch](https://github.com/tsy0281-sketch/Huawei-MateBook-D14-2024-and-2025-EFI-for-macOS26)
- **D16 research** (TPDX / HWFN, SN6140, HDMI notes) — [olaf11071107](https://github.com/olaf11071107/Hackintosh-Huawei-Matebook-D16-2024-iGPU-i5-13th-Gen)
- **ForbiddenItlwm** — [retropineaple](https://github.com/retropineaple/ForbiddenItlwm); **itlwm / IntelBluetoothFirmware** — [OpenIntelWireless](https://github.com/OpenIntelWireless)
- **VoodooI2C / VoodooPS2** — their authors; **SimpleHDA** — [laobamac](https://github.com/laobamac/SimpleHDA); **USBToolBox** — dhinakg; **SSDTTime / GenSMBIOS** — CorpNewt

Bundled kexts and the bootloader keep their own licenses (mostly GPL-2.0 / BSD / APSL). Shared as-is, **no warranty**.
Keep a USB stick with a working EFI before you touch the internal ESP.
