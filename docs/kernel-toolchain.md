# Kernel toolchain

Chosen: `TARGET_KERNEL_CLANG_VERSION := r563880c`
(`prebuilts/clang/host/linux-x86/clang-r563880c`, clang 21.0.0).

The tree pinned `r450784d`, which Evolution X `cnb` does not ship.

| Toolchain | Result |
|---|---|
| r563880c (clang 21) | `m bootimage`: 0 errors, 22500 warnings, 41 min (cold). `m recoveryimage`: OK. Boots on the tablet: the recovery built with it came up with adb (the recovery screen stays black, a separate display issue). |
| clang-r416183b (clang 12, `prebuilts/clang/kernel`) | First try failed in the config step (`clang: not found`, because `TARGET_KERNEL_CLANG_PATH :=` expanded `$(BUILD_TOP)` too early; use `=`). The retry was stopped before it finished: not needed once r563880c booted. |

## .config against stock

Stock is `/proc/config.gz` of ZUI 15.0.418 (4.19.157). Ignoring
compiler and version lines, 120 options are only in stock and
119 only in this kernel (4.19.325). Notable:

- `CONFIG_SHADOW_CALL_STACK=y` here (set in `kona-perf_defconfig`).
- `CONFIG_MODULE_SIG*` off here; stock signs and enforces modules.
- `CONFIG_INIT_STACK_ALL_ZERO=y` here, `INIT_STACK_NONE` on stock.

Kernel modules built for the stock kernel still load: `MODVERSIONS`
compares only the vermagic tail and the symbol CRCs.
