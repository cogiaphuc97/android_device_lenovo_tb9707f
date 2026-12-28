# Evolution X / LineageOS device tree for the Lenovo Legion Y700 2022 (TB-9707F)

| | |
|---|---|
| SoC | Qualcomm SM8250-AC (Snapdragon 870, kona) |
| RAM / storage | 12 GB / UFS 3.1 |
| Display | 8.8" 2560x1600 120 Hz, NT36523 TDDI (dual-DSI C-PHY), KTZ8866 backlight |
| Audio | 2x CS35L45 (CSPL), WCD938x 3.5 mm jack, Dolby Atmos |
| Wi-Fi / BT | QCA6390 |
| Shipped with | ZUI 15 (Android 13, vendor Android 11) |

Target: `lineage_tb9707f` on Evolution X 17 (`cnb` branch), which is based on
LineageOS 24.0. The upstream LineageOS tree is
[Nioctris/android_device_lenovo_tb9707f](https://github.com/Nioctris/android_device_lenovo_tb9707f)
(`lineage-24.0`); `cnb` carries the Evolution X changes on top of it.

## Installation

Builds are signed with their own keys. Install from fastbootd: the recovery
cannot format data yet (see Known issues).

Before you start:

- An unlocked bootloader (`fastboot flashing unlock` wipes the tablet).
- Stock ZUI 15.0.418 on the active slot. The ROM uses the stock modem, DSP
  and bootloader firmware, and its vendor blobs come from 418.
- Installing wipes the tablet. Back up everything first.
- `adb` and `fastboot` (Android platform tools) on a computer.
- The images of a build: `boot`, `dtbo`, `recovery`, `vbmeta`,
  `vbmeta_system`, `odm`, `product`, `system`, `system_ext` and `vendor`
  (`IMAGES/` of the signed target files).

First installation:

1. Flash the ROM recovery to the active slot from the bootloader
   (Volume down + Power); it carries the fastbootd used below. The Lenovo
   bootloader has no `fastboot boot`. Then boot back to stock, enable USB
   debugging, and enter fastbootd with adb:

   ```bash
   fastboot getvar current-slot
   fastboot flash recovery recovery.img
   fastboot reboot
   # once stock has booted, with USB debugging on:
   adb reboot fastboot
   ```

   fastbootd shows a black screen with the backlight on;
   `fastboot getvar is-userspace` answers `yes` when it is ready.

2. In fastbootd, flash the images, then wipe data. If a virtual A/B snapshot
   is left over from a stock OTA, delete it first
   (`fastboot delete-logical-partition system_<slot>-cow`).

   ```bash
   fastboot flash boot boot.img
   fastboot flash dtbo dtbo.img
   fastboot flash vbmeta vbmeta.img
   fastboot flash vbmeta_system vbmeta_system.img
   for p in odm product system system_ext vendor; do fastboot flash $p $p.img; done
   fastboot erase userdata
   fastboot erase metadata
   fastboot reboot
   ```

   The first boot formats `/data` and `/metadata` and takes a few minutes.
   Google apps are built in (Evolution X Pixel set).

3. Optional root: patch `boot.img` with the Magisk app on the tablet, then
   flash the patched image to `boot` from fastbootd. Keep the unpatched
   image to undo it.

Updates: flash the new images the same way from fastbootd, without the two
`erase` commands; data is kept. A build signed with other keys needs a data
wipe.

Going back to stock: flash the stock ZUI 15.0.418 package with the Lenovo
tools (or QFIL). Relock the bootloader only after stock is fully back;
relocking with a custom build on it bricks the tablet.

Notes:

- Verified boot stays off (the bootloader stays unlocked): the Lenovo
  bootloader does not accept custom AVB keys.
- Play Integrity passes neither DEVICE nor STRONG with an unlocked
  bootloader; some banking apps and Netflix in Play Store may refuse to work.
  Widevine stays L1.
- HDR10/HLG/HDR10+ video plays with tone mapping for the 500-nit panel, as
  on stock.

## Sources

```xml
<!-- .repo/local_manifests/tb9707f.xml, on top of the Evolution X cnb manifest -->
<manifest>
  <remote name="mine" fetch="https://github.com/cogiaphuc97" />
  <project path="device/lenovo/tb9707f" name="android_device_lenovo_tb9707f" remote="mine" revision="cnb" />
  <project path="kernel/lenovo/sm8250" name="android_kernel_lenovo_sm8250" remote="mine" revision="cnb" />
  <project path="vendor/lenovo/tb9707f" name="proprietary_vendor_lenovo_tb9707f" remote="mine" revision="cnb" />
  <!-- Face unlock: the Camera2 fork of FaceUnlock (see below) -->
  <remote name="nioctris" fetch="https://github.com/Nioctris" />
  <remove-project name="packages_apps_FaceUnlock" />
  <project path="packages/apps/FaceUnlock" name="android_packages_apps_FaceUnlock" remote="nioctris" revision="17-tb9707f" clone-depth="1" />
</manifest>
```

The `cnb` device and kernel repositories are based on the Nioctris
`lineage-24.0` repositories. The vendor repository with Lenovo's files is
private; extract the files from your own tablet or stock firmware instead.

The kernel is a fork of
[Sparxikle/android_kernel_lenovo_sm8250](https://github.com/Sparxikle/android_kernel_lenovo_sm8250)
(`vendor/kona-perf_defconfig` + `vendor/lenovo/tb9707f.config`), built with
Clang r563880c; see `docs/kernel-toolchain.md`.

Proprietary files come from ZUI 15.0.418 (`docs/blob-diff-342-418.md`).
The Dolby DAX set and 4 kernel modules are pinned, not taken from stock;
see the vendor README before running `extract-files.py`.

## Build

A few projects need local fixes (missing includes, `vendor_available`
for libraries the stock blobs link against, recovery on the split DSI panel,
a framework NPE, Bluetooth SBC XQ and dual SBC offload, the Aperture video
preview). Undo them with `patches/reset.sh` before every `repo sync`, and
apply them again after it. `patches/BASE.lock` lists the project HEADs they
were checked against.

```bash
device/lenovo/tb9707f/patches/reset.sh
repo sync
device/lenovo/tb9707f/patches/apply.sh
source build/envsetup.sh
lunch lineage_tb9707f-cp2a-userdebug
m evolution
```

`cp2a` is the release configuration (stable flags, the current security
patch level). Builds are signed with private keys kept outside the
repositories: build `m target-files-package otatools`, then
`sign_target_files_apks -o -d <keys> ...` (each APEX needs its own key, see
`META/apexkeys.txt`), `ota_from_target_files -k <keys>/releasekey ...` and
`img_from_target_files` for the fastboot images. `daxService` is signed with
the platform key, so it is re-signed with the rest.

### Google apps and face unlock

Google apps are part of every build. Face unlock is on in this branch.

- Google apps: Evolution X builds with `WITH_GMS=true` and its
  `vendor/gms` tablet set (Pixel Launcher, SystemUI and Settings). Photos
  and ARCore are turned off in `lineage_tb9707f.mk`, and the
  `RemovePackages` module drops 15 apps a Wi-Fi tablet does not need.
- Gallery: Glimpse, since Google Photos is not built in.
- Face unlock: ParanoidSense (front camera, weak Class 2 biometric, cannot
  authorize payments). The Evolution X FaceUnlock app uses Camera1, which
  gets no frames from this CamX HAL, so the manifest replaces it with the
  Nioctris fork, which captures with Camera2. `TB9707F_FACE_SENSE := true`
  in `lineage_tb9707f.mk` turns it on; without the fork, set it to false:

```xml
<remove-project name="packages_apps_FaceUnlock" />
<project path="packages/apps/FaceUnlock" name="android_packages_apps_FaceUnlock" remote="nioctris" revision="17-tb9707f" clone-depth="1" />
```

## Boot and partitions

- Stock ABL, boot image header v2, no `vendor_boot` / `init_boot`.
- A/B, dynamic partitions in the stock `super` (`system`, `system_ext`,
  `product`, `vendor`, `odm`).
- The ABL-selected dtbo is the stock ZUI 418 one with a 30 Hz panel mode
  added (`prebuilt/dtbo.img`, `docs/dtbo-overlay-check.md`).
- The precompiled SELinux policy lives in `odm`: flash `odm` together with
  `vendor` after sepolicy changes.

## Status

Working (tested on 2026-12-13, see `docs/test-matrix-2026-12-13.md`; items
listed there as deferred are not tested on this build yet):

- Display 60/120 Hz and adaptive refresh (down to 30 Hz on static content),
  brightness and auto-brightness, LiveDisplay picture adjustment and color
  calibration
- Touch (stock Novatek firmware), pen input, double-tap to wake
- Wi-Fi, Bluetooth (A2DP offload including LDAC, SBC XQ), sensors (SSC:
  accelerometer, gyro, compass, light, proximity), dual haptic motors
- Speakers (CS35L45, stock gain and speaker protection), built-in
  microphones, 3.5 mm headset with microphone, Dolby Atmos
- Rear camera (photo, video), front camera, face unlock
- Charging, charging limit, bypass charging, deep sleep; the battery level
  comes from the pack's BQ27541 gauge, as on stock
- Side switch (see Legion Extras below)

Legion Extras (LenovoParts; launcher app, also in Settings and quick settings):

- Power: live charger, battery and charge pump readings, battery health,
  bypass charging, fast charging and a charging power cap
- Performance profiles (power saving, balanced, performance) with live CPU,
  GPU, temperature and memory readings
- Power and load charts keep recording in the background (last 10 minutes)
- Display: refresh rate, refresh rate counter, color calibration wheel with
  saturation and a lock, test images
- Overlay over all apps (also a quick settings tile): real frame
  rate of the app in front, CPU, GPU and memory load, charger power and
  signed battery power, each with a short graph; per-row colors, compact
  mode, update rate and corner
- Dolby Atmos: profiles, intelligent and graphic equalizer, virtualization,
  dialogue enhancer, volume leveler (also in Settings > Sound and as the
  audio effect panel of music players)
- Bluetooth audio: codec quality and per-headphone profiles
- Side switch action: silent mode, Do not disturb, performance profile, game
  mode (performance, Do not disturb, 120 Hz, overlay, bypass charging),
  microphone off or rotation lock; switching back restores the previous state

Performance matches stock: Geekbench 7 CPU and OpenCL scores are within
3% of the stock median (`docs/tuning-diff.md`). The CPU and GPU are only
throttled at 95 °C; the stock thermal-engine steps them down from 74 °C.

Known issues:

- USB-PD fast charging (PPS through the SMB1396 charge pumps) is not fixed:
  the pumps can trip their input current limit at full current. The dtbo
  and the `hvdcp_opti` daemon are ruled out; the kernel current limit is
  next. This blocks a release.
- Recovery: the screen stays black, and Format data crashes. Install and
  update from fastbootd instead.
- Display output over USB-C: the monitor is detected and works, but DP AUX
  only comes up on some plug-ins (the stock ROM is more reliable).
- WGP pens: pen pressure and the axis scale are not calibrated yet.
- Headset button thresholds need calibration.
- Builds are `userdebug`; a release needs a `user` build.

## Tools

`patches/build_soong.patch` only limits soong's memory use (GOMEMLIMIT
14 GiB, for a 24 GB WSL2 host); skip it on hosts with plenty of RAM.

`tools/copy-partitions/` is the source of the copy-partitions zip (step 2
of the installation): zip `META-INF` and sign it with the release key
(`signapk -w`).

`tools/ram-test/` holds the early kernel bring-up tools (U-Boot RAM boot with
a diagnostic initramfs). The Lineage build does not use them.
