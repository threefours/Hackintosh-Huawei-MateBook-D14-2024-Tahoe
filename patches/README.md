# VoodooI2C patch (touchpad recovery)

`voodooi2c-d14-recovery.patch` is a diff against upstream
[VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) `master` (commit `1b660b6`, VoodooI2CHID submodule included).
The kexts in `EFI/OC/Kexts/VoodooI2C.kext` and `VoodooI2CHID.kext` are built from it.

What it changes:

- **Controller (`VoodooI2CControllerDriver`)**: after a TX abort, especially `ARB_LOST` (`0x0f801000`),
  the DesignWare controller is re-initialised and the transfer retried once (as Linux does). Repeated
  failures trigger a rate-limited controller reset and bus recovery.
- **HID (`VoodooI2CHIDDevice`)**: the read buffer is zeroed and failed or invalid reads are dropped instead of
  being parsed as reports. After several failed reads in a row it runs bus recovery plus HID power-on and
  reset, then replays the cached client configuration (feature reports such as multitouch mode).
- **Diagnostics**: rate-limited `VI2CFIX` lines in the kernel log, including a `stats` line every 10 s.

On top of the patch, the bundled `VoodooI2C.kext` Info.plist sets `I2CSdaHoldTimeNs` to **300**
(upstream: 42) in the `VoodooI2CPCIAlderLakeController` personality (`8086:51E8`). This change made the
touchpad stop dropping out on this machine.

Read the log:

```
sudo dmesg | grep -iE "VI2CFIX|voodoo|TPDX|BLTP"
```

VoodooI2C is GPL-2.0; this patch is under the same license.
