#
# Copyright (C) 2026 The OrangeFox Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

NABU_PATH := device/xiaomi/nabu

# ==================================================
# == Build variant (windows / linux / normal) ==
# ==================================================
# Picked from FOX_VARIANT (exported by vendorsetup.sh or CI).
# Ramdisk overlays are copied in order, later ones win:
#   recovery/root                 common to every variant
#   variants/dualboot             windows + linux (nabu-tools, GUI pages, partition tools)
#   variants/<variant>            variant specific
# Setting TARGET_RECOVERY_DEVICE_DIRS replaces the default device dir, so the
# device dir itself has to be listed first. Use := so paths expand right now.
NABU_VARIANT := $(strip $(FOX_VARIANT))
ifeq ($(filter windows linux normal,$(NABU_VARIANT)),)
    $(warning nabu: FOX_VARIANT='$(FOX_VARIANT)' is not windows/linux/normal, using 'windows')
    NABU_VARIANT := windows
endif
NABU_RECOVERY_DIRS := $(NABU_PATH)
ifneq ($(filter windows linux,$(NABU_VARIANT)),)
    NABU_RECOVERY_DIRS += $(NABU_PATH)/variants/dualboot
endif
NABU_RECOVERY_DIRS += $(NABU_PATH)/variants/$(NABU_VARIANT)
TARGET_RECOVERY_DEVICE_DIRS := $(strip $(TARGET_RECOVERY_DEVICE_DIRS) $(NABU_RECOVERY_DIRS))

# ==================================================
# == Product Inheritance ==
# ==================================================
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/developer_gsi_keys.mk)

PRODUCT_SHIPPING_API_LEVEL := 30
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_SOONG_NAMESPACES += $(NABU_PATH)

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

# Boot control HAL (slot switching, update_engine). The ROM's vendor HIDL impl
# can't load against the A16 recovery's libbase, so build the AIDL one from
# hardware/qcom-caf/bootctrl (see manifest/nabu.xml). Service: nabu-bootctl in
# init.recovery.qcom.rc; VINTF: recovery/root/.../nabu-bootctrl.xml.
PRODUCT_SOONG_NAMESPACES += hardware/qcom-caf/bootctrl
PRODUCT_PACKAGES += \
    android.hardware.boot-service.qti.recovery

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
