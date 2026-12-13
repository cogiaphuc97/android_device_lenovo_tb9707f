# TB-9707F test matrix, 2026-12-13

Build: Evolution X 17.0 (Android 17), `lineage_tb9707f-cp2a-userdebug`, SPL 2026-12-01,
kernel 4.19.325 (clang r563880c), release-key signed, rebuild batch 1 (dirty flash, slot _b).
Root: Magisk v31.1 patched onto the signed `boot.img`.

Status values:

- **PASS**: the check ran and met the criterion.
- **PARTIAL**: part of the criterion is met; the note says what is missing.
- **PENDING**: needs a hands-on test that has not been done yet.
- **FAIL**: the check ran and did not meet the criterion.
- **DEFERRED**: the user chose to test it later (2026-12-13); not a known failure.

Evidence logs are kept off-repo in `$SAFE/log/us017/` (file names given in the notes).

## Summary

| Criterion | Result |
|---|---|
| AC-13 hardware basics | PARTIAL: display, brightness, touch, Wi-Fi, speakers, mic, charging (USB), sensors pass; BT, headset, haptics feel, deep sleep deferred |
| AC-14 camera | PASS: 2 devices, photos and video with sound in Aperture; all video qualities reported OK by the user |
| AC-15 Dolby | PARTIAL: HAL live, toggle and EQ audibly change the sound; 5-min dropout run deferred |
| AC-16 side switch and perf profiles | PARTIAL: switch events and actions pass; performance profile applies; powersave cap check deferred |
| AC-18 performance (CPU) | PASS: Geekbench 7 ROM single 1168 / multi 3412 vs stock median 1138 / 3356.5 (1.026x / 1.017x) |
| AC-18 performance (GPU) | PASS: Geekbench 7 Android has OpenCL only, no Vulkan; ROM OpenCL 2035 vs stock median 2042 (0.997x), see `docs/tuning-diff.md` |
| AC-20 24-item checklist | 11 PASS, 1 PARTIAL, 12 DEFERRED, 0 FAIL |
| AC-21 Widevine | PARTIAL: L1 on the ROM; system ID and L1 test stream deferred |
| AC-22 root | PASS |

## AC-13: hardware basics

| Item | Result | Evidence |
|---|---|---|
| Refresh rate | PASS | 120 Hz while scrolling, 60 Hz static (`ac13-refresh.txt`). Modes 120/60/30 Hz exposed. |
| Brightness | PASS | `screen_brightness` 10/128/255 gives ktz8866 backlight 18/132/255, monotonic (`ac13-brightness.txt`). |
| Touch | PASS | `NVTCapacitiveTouchScreen` present; used for all hands-on tests. |
| Wi-Fi | PASS | 5 GHz HE 80 MHz, 1200.9 Mbit/s link; 100 MB download completed in 39 s (`ac13-wifi.txt`). |
| Bluetooth A2DP | DEFERRED | Stack up, A2DP service present, no headphones connected yet. |
| Speakers | PASS | User: sound OK on video playback. |
| Microphone | PASS | Aperture video has an AAC audio track; user confirmed the recorded sound is OK. |
| Wired headset | DEFERRED | No headset tested. |
| Charging (non-PPS) | PASS | `status: 2` on USB. Wall and PPS charging are covered by US-018. |
| Sensors | PASS | Sensor list populated; auto-rotate works (user). |
| Haptics | PARTIAL | 1 vibrator AIDL ID (`vibratorIds = [0]`), same as stock `vibrators.txt`. Whether both motors are felt is not yet confirmed. |
| Deep sleep | DEFERRED | Tablet has stayed on USB; needs 1 h screen-off on battery. |

## AC-14: camera (Aperture)

| Item | Result | Evidence |
|---|---|---|
| Camera devices | PASS | `Number of camera devices: 2` (back, front). |
| Photos | PASS | Aperture photos saved (2 JPEGs, 15:50). |
| Video 1080p | PASS | `2026-12-13-18-01-31-629.mp4`, 1920x1080, 10.9 s, plays back. Recorded with the Aperture fix. |
| Video 480p / 720p / 4K | PASS | Preview streams at each quality with matching preview size, no errors or crash (`aperture6-480p.txt`). User reports recording works at all qualities; no files were kept to inspect. |
| Front video | PASS | User report. |

Aperture video fix: in video mode the preview now uses the same aspect ratio as the video stream.
Before this, CameraX cropped the video through a GPU stage and CamX rejected the stream pair
("Unsupported set of inputs/outputs provided"). Patch: `patches/packages_apps_Aperture.patch`.
It is in the tree but not yet in a flashed build; the tested APK was installed as an app update.

## AC-15: Dolby

| Item | Result | Evidence |
|---|---|---|
| HAL | PASS | `vendor.dolby.hardware.dms@2.0::IDms/default` declared; `com.dolby.daxservice` installed. |
| Toggle and EQ | PASS | User: toggling Dolby and the EQ in Legion Extras changes the sound. |
| No dropouts in 5 min | DEFERRED | Not run. |

Note: there is no "Dolby Atmos" indicator anywhere in the UI while it is on. This is cosmetic.

## AC-16: side switch and performance profiles

| Item | Result | Evidence |
|---|---|---|
| Switch events | PASS | `game_mode_switcher` sends KEY_F13 / KEY_F14 (`us017/us017/sideswitch.txt`). |
| Mapped action | PASS | User: side switch works. |
| Performance profile | PASS | With `performance`: policy7 min 1190400 kHz (default lower), GPU `min_pwrlevel` 4, as in `powerhint.json` PROFILE_PERFORMANCE (`ac16-perf2.txt`). |
| Powersave profile | DEFERRED | Must be set from Legion Extras or the tile: the app applies it through the power HAL. Setting the value with `settings put` alone does not apply it, so the earlier read in `ac16-perf.txt` showed no cap. Expected caps: policy0 1516800, policy4 1766400, policy7 1862400 kHz. |

## AC-20: 24-item checklist

| # | Item | Result | Note |
|---|---|---|---|
| 1 | 60/120 Hz, adaptive to 30 Hz | PASS | 120/60 Hz switching observed; the 30 Hz mode is exposed but was not observed in use. |
| 2 | Brightness and auto brightness | PARTIAL | Manual brightness passes; auto brightness not tested. |
| 3 | LiveDisplay | DEFERRED | `lineagelivedisplay` and `IPictureAdjustment` services running. |
| 4 | Touch | PASS | |
| 5 | Pen | DEFERRED | `NVTCapacitivePen` input device present. |
| 6 | Double tap to wake | DEFERRED | Setting is on (`double_tap_to_wake=1`). |
| 7 | Wi-Fi | PASS | |
| 8 | BT A2DP incl. LDAC and SBC XQ | DEFERRED | |
| 9 | SSC sensors | PASS | |
| 10 | Dual haptics | DEFERRED | One AIDL ID, as on stock; feel test pending. |
| 11 | Speakers | PASS | |
| 12 | Microphones | PASS | Video recording with sound. |
| 13 | Headset with mic | DEFERRED | |
| 14 | Dolby | PASS | |
| 15 | Rear and front camera | PASS | Photos and video, both cameras. |
| 16 | Charging | PASS | USB. |
| 17 | Charging limit | DEFERRED | `charge_current_limit` node present. |
| 18 | Bypass charging | DEFERRED | `bypass_charging` node present, currently 0. |
| 19 | Deep sleep | DEFERRED | |
| 20 | Side switch | PASS | |
| 21 | Perf profiles | PASS | Profiles switch; see AC-16 for the powersave cap check. |
| 22 | Stats overlay | DEFERRED | |
| 23 | Color calibration wheel | DEFERRED | |
| 24 | BT per-headphone profiles | DEFERRED | |

Also verified on this build (not AC-20 items): face unlock (ParanoidSense) works; the Glimpse
gallery opens photos; the setup wizard rotates (`ro.setupwizard.rotation_locked=false`).

## AC-21: Widevine

| Item | Result | Evidence |
|---|---|---|
| Stock baseline before unlock | Recorded | L1, system ID 23577, OEMCrypto API 16, HDCP 2.3 (`$SAFE/baseline/widevine.txt`). |
| Stock after unlock | Recorded | L1. |
| ROM HAL | PASS | `drm@1.3::IDrmFactory/widevine` running; `/vendor/lib64/liboemcrypto.so` present. |
| ROM security level | PASS | User: DRM Info shows L1. |
| ROM system ID and L1 stream | DEFERRED | System ID not read yet; ExoPlayer Widevine HD stream not played. |

## AC-22: root

| Item | Result | Evidence |
|---|---|---|
| `su -c id` | PASS | `uid=0(root) gid=0(root) groups=0(root) context=u:r:magisk:s0` |
| SELinux | PASS | `Enforcing` |
| Rollback image | PASS | Unpatched signed `boot.img` and its hash kept in `$SAFE/magisk/`. |

## Open issues found during US-017

- Recovery: `--wipe_data` crashes, and the recovery screen stays black. Installs go through fastbootd instead.
- The ADB link drops to `offline` or `unauthorized` many times a session; `adb reconnect` fixes it, sometimes with a new authorization tap.
  The USB drop during setup was caused by the default USB mode being "USB tethering"; resetting it fixed the hard drop.
- Userdebug build: AC-12 permissive-domain check fails only because of userdebug domains. A user build is needed for release.
- PPS fast charging: US-018, release blocker.
