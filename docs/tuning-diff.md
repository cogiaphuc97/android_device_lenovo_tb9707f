# Tuning diff: stock ZUI 15.0.418 vs this ROM (H-5, AC-18)

Date: 2026-12-13. Stock side: the 418 `vendor` image from the slot `_b`
super dump. ROM side: this tree, and live values read on the flashed ROM
(rebuild batch 1).

There is no runtime snapshot of rooted stock. `fastboot boot` is not
supported by the Lenovo bootloader, so stock could not be booted rooted
without a wipe. The comparison therefore uses the stock files, which is
what stock runs at boot.

## Summary

| Area | Stock 418 | ROM | Verdict |
|---|---|---|---|
| `init.qcom.post_boot.sh` | 6238 lines | identical | aligned |
| `init.qti.dcvs.sh` | present | identical | aligned |
| Power / boost HAL | QTI perf HAL `vendor.qti.hardware.perf@2.2` + `perfboostsconfig.xml`, Lenovo `vendor.lenovo.hardware.performance@1.0` | `android.hardware.power-service.lineage-libperfmgr` + `configs/powerhint.json` | justified (below) |
| Thermal | `thermal-engine` + `/vendor/etc/thermal-engine.conf` (stepped CPU/GPU caps from 74 °C) | `thermal-engine` with built-in defaults only (no conf); kernel step_wise caps at 95 °C | justified: user decision (below) |
| Thermal HAL | `android.hardware.thermal@2.0-service.qti` | `android.hardware.thermal-service.qti` (AIDL) | justified: same QTI implementation, AIDL version for Android 17 |

## Governor and scheduler

`init.qcom.post_boot.sh` and `init.qti.dcvs.sh` in `rootdir/bin` are
byte-identical to the stock 418 files, so every governor, scheduler,
bus-DCVS and memory tunable they set matches stock. Live values on the ROM:

| Tunable | Value |
|---|---|
| Governor, all policies | `schedutil`, up/down rate limit 0 |
| hispeed_freq policy0 / 4 / 7 | 1248000 / 1574400 / 1632000 kHz |
| max freq policy0 / 4 / 7 | 1804800 / 2419200 / 3187200 kHz (no cap) |
| `sched_upmigrate` / `sched_downmigrate` | 95 / 85 |
| `sched_group_upmigrate` / `downmigrate` | 100 / 85 |
| `sched_walt_rotate_big_tasks` | 1 |
| UFS I/O scheduler, read-ahead | `cfq`, 128 KB |
| `vm.swappiness`, zram | 100, 4 GiB |

The minimum frequencies in the capture (1075200 / 1286400 / 1190400 kHz) come
from the Legion Extras performance profile, which was active at the time.
They are the `PROFILE_PERFORMANCE` floors, not boot defaults.

## Power HAL and boosts

Stock drives boosts through the QTI perf HAL (resource opcodes in
`perfboostsconfig.xml`) plus Lenovo's own performance HAL. The ROM uses
LineageOS libperfmgr with `powerhint.json`, as the upstream tree does. The
QTI perf HAL is not shipped. Mixing both would give two daemons writing
the same sysfs nodes. libperfmgr is the maintained path on LineageOS 24.

The boost intent matches:

| Event | Stock (perfboostsconfig) | ROM (powerhint.json) | Justification |
|---|---|---|---|
| App launch | all clusters min and max to max, sched boost 1, 2 s | all clusters min and max to max, L3/LLCC/CPU-BW floors raised, GPU clock forced on, schedtune boost 30, 5 s | Same peak; longer window helps cold starts of the larger Android 17 apps. The window has a fixed end, so idle drain is not affected. |
| Scroll / touch | cluster minimum 1000 MHz each, sched boost 2 | INTERACTION: minimum 1171 / 1286 / 1190 MHz, CPU-BW and LLCC floors, schedtune boost 10 | Similar floors, set at the nearest OPP above 1 GHz. 120 Hz scrolling measured smooth (AC-13). |
| Camera | perf HAL camera hints | CAMERA_LAUNCH / SHOT boosts, STREAMING caps at 1958 / 1862 MHz | Upstream values; camera tests passed (AC-14). |
| Sustained performance | not defined | caps 1075 / 1478 / 1306 MHz, GPU level 1 | Android API; only used by apps that ask for it. |
| Power saver / battery saver | ZUI power modes | `LOW_POWER_*` and `PROFILE_POWERSAVE` caps | Upstream values; reachable from Legion Extras. |
| Performance profile | Lenovo performance HAL | `PROFILE_PERFORMANCE` floors via the IPowerExt extension | Verified on device: policy7 min 1190400, GPU `min_pwrlevel` 4. |

## Thermal

Stock `thermal-engine.conf` adds steady-state (`ss`) caps on top of the
built-in rules:

| Device | Trigger (set / clear) | Cap |
|---|---|---|
| cpu7 (prime) | 74/70, 78/74, 82/78, 86/82 °C | 2457600, 2265600, 2073600, 1862400 kHz |
| cpu4 (big) | 76/71, 81/76, 86/81, 91/86 °C | 2246400, 2054400, 1862400, 1670400 kHz |
| GPU | 76/71, 81/76, 86/81, 91/86 °C | 587, 525, 490, 441.6 MHz |

The ROM does not ship this file. `thermal-engine -o` on the ROM shows only
the built-in monitors and step_wise zones. CPU and GPU are mitigated at
95 °C (`pop-mem-step`, `gpuss-max-step`), and cores are isolated at the
critical trips.

**Decision (user, 2026-12-13): keep the ROM behaviour.** This trades heat
for sustained clocks. Long loads keep higher clocks until 95 °C, and the
tablet runs warmer. Short loads, such as Geekbench, are unaffected either
way. To restore stock behaviour, ship the stock file as
`vendor/etc/thermal-engine.conf`.

## AC-18 results

| Check | Result |
|---|---|
| Geekbench 7 CPU, balanced profile | ROM 1168 single / 3412 multi vs stock median 1138 / 3356.5 (Geekbench Browser, 8 Legion Y700 results) = 1.026x / 1.017x. PASS (≥ 0.90x). |
| Geekbench 7 GPU (OpenCL) | Geekbench 7 on Android has no Vulkan test, so OpenCL replaces it. ROM 2035 vs stock median 2042 (Geekbench Browser, 9 Legion Y700 results, 2017-2064; one spoofed SM7475 result with score 1 excluded) = 0.997x. PASS (≥ 0.90x). |
| Idle drain | Stock drain run dropped by the user (2026-12-12), so there is no stock reference. |
