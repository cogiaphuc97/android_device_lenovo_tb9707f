#
# SPDX-License-Identifier: Apache-2.0
#
# Removes Google apps that this Wi-Fi-only tablet does not use, without
# forking vendor/gms. Listing this module in PRODUCT_PACKAGES makes the
# build skip every package in LOCAL_OVERRIDES_PACKAGES.

LOCAL_PATH := $(call my-dir)

include $(CLEAR_VARS)
LOCAL_MODULE := RemovePackages
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_TAGS := optional
LOCAL_OVERRIDES_PACKAGES := \
    AdaptiveVPNPrebuilt-111042 \
    AmbientStreaming \
    CarrierLocation \
    CarrierMetrics \
    CbrsNetworkMonitor \
    EmergencyInfoGoogleNoUi \
    GoogleFeedback \
    KidsSupervisionStub \
    PrebuiltBugle \
    PrebuiltGoogleAdservicesTvp \
    PrebuiltGoogleTelemetryTvp \
    RelationshipsPrebuilt-301 \
    SoundAmplifierPrebuilt_v4.91.886631805 \
    SwitchAccessPrebuilt_1.17.0.877181440 \
    VoiceAccessPrebuilt
LOCAL_UNINSTALLABLE_MODULE := true
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_SRC_FILES := /dev/null
include $(BUILD_PREBUILT)
