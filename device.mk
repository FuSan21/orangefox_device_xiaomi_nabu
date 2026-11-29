#
# Copyright (C) 2026 The OrangeFox Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/xiaomi/nabu

# ==================================================
# == Build variant (windows / linux / normal) ==
# ==================================================
# Picked from FOX_VARIANT (exported by vendorsetup.sh or CI).
# Each variant adds its own tools on top of the common ramdisk from
# variants/<name>/recovery/root (copied after recovery/root, so it wins).
# windows + linux also share variants/dualboot (nabu-tools, GUI pages,
# partitioning binaries and the stock GPT backup).
NABU_VARIANT := $(strip $(FOX_VARIANT))
ifeq ($(filter windows linux normal,$(NABU_VARIANT)),)
    $(warning nabu: FOX_VARIANT='$(FOX_VARIANT)' is not windows/linux/normal, using 'windows')
    NABU_VARIANT := windows
endif
ifneq ($(filter windows linux,$(NABU_VARIANT)),)
    TARGET_RECOVERY_DEVICE_DIRS += $(LOCAL_PATH)/variants/dualboot
endif
TARGET_RECOVERY_DEVICE_DIRS += $(LOCAL_PATH)/variants/$(NABU_VARIANT)

# ==================================================
# == Product Inheritance ==
# ==================================================
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/developer_gsi_keys.mk)

PRODUCT_SHIPPING_API_LEVEL := 30
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH)

# ==================================================
# == A/B ==
# ==================================================
PRODUCT_PACKAGES += \
    update_engine \
    update_engine_sideload \
    update_verifier

PRODUCT_PACKAGES_DEBUG += \
    bootctl \
    update_engine_client

# ==================================================
# == Fastbootd ==
# ==================================================
PRODUCT_PACKAGES += \
    android.hardware.fastboot@1.1-impl-mock \
    fastbootd

# ==================================================
# == Qualcomm FBE decryption (device/qcom/twrp-common) ==
# ==================================================
PRODUCT_PACKAGES += \
    qcom_decrypt \
    qcom_decrypt_fbe

TARGET_RECOVERY_DEVICE_MODULES += \
    libion \
    libandroidicu

RECOVERY_LIBRARY_SOURCE_FILES += \
    $(TARGET_OUT_SHARED_LIBRARIES)/libion.so
