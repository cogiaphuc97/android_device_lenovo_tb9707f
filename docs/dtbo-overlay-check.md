# dtbo overlay check (T-5, AC-11)

Date: 2026-12-13. Tools: `system/libufdt/utils/src/mkdtboimg.py`, `dtc` from the build
host tools, `fdtoverlay` / `fdtget` from the host (device-tree-compiler).

## Images

| Name | Source | Entries |
|---|---|---|
| prebuilt | `prebuilt/dtbo.img` (in this tree) | 13 |
| stock 418 | `dtbo_b` from the stock dump (slot `_b`, ZUI 15.0.418) | 13 |
| ROM | `IMAGES/dtbo.img` of the signed build (prebuilt plus AVB footer) | 13 |

## Base DTB

The device reports `qcom,msm-id = <0x164 0x20001>` and
`qcom,board-id = <0x2010008 0x0>` (`/proc/device-tree`, read on the ROM).
Of the 3 DTBs the kernel build produces under
`obj/KERNEL_OBJ/arch/arm64/boot/dts/vendor/qcom/`, only `kona-v2.1.dtb`
has msm-id `0x164 0x20001`, so it is the base. It has a `__symbols__` node.
The board-id lives in the overlays (entry 7: `0x10008 0x0`).

## fdtoverlay results

`fdtoverlay -i kona-v2.1.dtb -o /dev/null <entry>` for every entry:

| Set | Pass | Exit codes, entries 0-12 |
|---|---|---|
| prebuilt (control) | 13/13 | 0 0 0 0 0 0 0 0 0 0 0 0 0 |
| stock 418 | 13/13 | 0 0 0 0 0 0 0 0 0 0 0 0 0 |
| ROM | 13/13 | 0 0 0 0 0 0 0 0 0 0 0 0 0 |

No errors were printed.

## dts diff

Each entry was decompiled with `dtc -I dtb -O dts` and compared with the
stock 418 entry, ignoring `phandle` lines. For all 13 entries, both the
prebuilt and the ROM dtbo differ from stock 418 in one line only:

```
< qcom,dsi-supported-dfps-list = <0x78 0x3c 0x1e>;   (prebuilt / ROM: 120, 60, 30 Hz)
> qcom,dsi-supported-dfps-list = <0x78 0x3c>;        (stock 418: 120, 60 Hz)
```

This is the intended panel edit (`dtbo-prebuilt.mk`). The prebuilt dtbo is
therefore the stock 418 dtbo plus the 30 Hz mode; no separate 418 rebuild
is needed.

## Charger nodes (input to H-3)

The `smb1396` / `qcom,div2-cp-*` and other charger nodes are identical
between the stock 418 dtbo and the ROM dtbo. The dtbo is ruled out as the
cause of the PPS charging problem.
