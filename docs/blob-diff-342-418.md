# Blobs: ZUI 15.0.342 to 15.0.418

Source: the slot `_b` (active, 418) dynamic partitions of the stock
`super` dump, unpacked with `lpunpack --slot=1`. All five images pass
`e2fsck -n` and carry the fingerprint
`Lenovo/TB-9707F_PRC/TB-9707F:13/TKQ1.221013.002/15.0.418_240116`
(vendor security patch 2023-11-01). The image `system_b-cow` in the
same dump is a stale snapshot store; the 418 OTA merge had finished.

`extract-files.py` reads `vendor.img` and `system_ext.img`; the list has
no `odm`, `product` or `system` entries.

## Changed blobs

| File | Change |
|---|---|
| `vendor/firmware/a650_zap.b01`, `.elf`, `.mdt` | GPU zap shader |
| `vendor/lib64/hw/camera.qcom.so` | camera HAL |
| `vendor/lib64/libwvhidl.so` | Widevine HAL |
| `vendor/lib64/mediadrm/libwvdrmengine.so` | Widevine DRM engine |

Every other listed file is identical between 342 and 418.

## Pinned files (not taken from 418)

- The 15 Motorola DAX 3.6 files (`daxService.apk`, DAP effects, DMS
  libraries, `libdapparamstorage.so`), which are not stock.
- 4 kernel modules. Both the 418 copies and the kept copies are built
  for the stock kernel; the kept copies are known to load on this
  4.19.325 kernel (`MODVERSIONS` compares only the vermagic tail and the
  symbol CRCs):

| Module | 418 vermagic | 418 sha1 | kept sha1 |
|---|---|---|---|
| audio_cirrus_cs35l45.ko | 4.19.157-perf+ SMP preempt mod_unload modversions aarch64 | 516fc99f196f | 16278dd9b4b2 |
| audio_cirrus_wm_adsp.ko | 4.19.157-perf+ SMP preempt mod_unload modversions aarch64 | fc3f823c5d6f | b5726220a66e |
| lcd.ko | 4.19.157-perf+ SMP preempt mod_unload modversions aarch64 | 4bde3f3963f6 | b4a966dae924 |
| qca_cld3_qca6390.ko | 4.19.157-perf+ SMP preempt mod_unload modversions aarch64 | c219f6036a18 | b4ab84a5b8db |

## Generated makefiles

The current extract-utils rewrites `Android.bp` and `tb9707f-vendor.mk`
in a new layout. No module is removed. `init.qcom.sensors` and
`init.qti.chg_policy` become `sh_binary` modules instead of copy files.
`libstagefright_foundation-v33` and
`vendor.qti.hardware.camera.postproc@1.0` are no longer listed in
`PRODUCT_PACKAGES`; they are still installed as `shared_libs` of the
blobs that need them.
