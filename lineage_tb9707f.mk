#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)

# Evolution X. vendor/lineage and vendor/gms read these with ?=, so they
# are set here in the top product makefile, which is evaluated in full
# before any inherited makefile.
# Evolution X's FaceUnlock uses Camera1, which gets no frames from this
# camera HAL. Face unlock comes from ParanoidSense instead, built from the
# Nioctris Camera2 fork of packages/apps/FaceUnlock (README, local manifest).
TARGET_FACE_UNLOCK_SUPPORTED := false
TB9707F_FACE_SENSE := true
# vendor/pixel-style picks the setup wizard orientation from
# PRODUCT_CHARACTERISTICS, which an inherited makefile cannot see; this
# global copy keeps the setup wizard free to rotate (patches/).
TARGET_PIXEL_STYLE_CHARACTERISTICS := tablet
TARGET_SUPPORTS_QUICK_TAP := false
# Google apps: the Evolution X Pixel set, without Photos and ARCore.
TARGET_INCLUDE_PHOTOS := false
TARGET_INCLUDE_STOCK_ARCORE := false
TARGET_INCLUDE_LIVE_WALLPAPERS := true

# Inherit common Lineage tablet Wi-Fi-only configuration.
$(call inherit-product, vendor/lineage/config/common_full_tablet_wifionly.mk)

# Inherit from the Y700 device tree.
$(call inherit-product, device/lenovo/tb9707f/device.mk)

PRODUCT_NAME := lineage_tb9707f
PRODUCT_DEVICE := tb9707f
PRODUCT_MANUFACTURER := Lenovo
PRODUCT_BRAND := Lenovo
PRODUCT_MODEL := TB-9707F
PRODUCT_CHARACTERISTICS := tablet

TARGET_SCREEN_WIDTH := 1600
TARGET_SCREEN_HEIGHT := 2560

PRODUCT_SHIPPING_API_LEVEL := 30
PRODUCT_GMS_CLIENTID_BASE := android-lenovo

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildFingerprint=Lenovo/TB-9707F_PRC/TB-9707F:13/TKQ1.221013.002/15.0.418_240116:user/release-keys
