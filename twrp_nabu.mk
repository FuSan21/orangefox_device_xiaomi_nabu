#
# Copyright (C) 2026 The OrangeFox Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

PRODUCT_RELEASE_NAME := nabu
DEVICE_PATH := device/xiaomi/nabu

# Base product
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)

# TWRP/OrangeFox common product config
$(call inherit-product, vendor/twrp/config/common.mk)

# Device
$(call inherit-product, $(DEVICE_PATH)/device.mk)

PRODUCT_DEVICE := nabu
PRODUCT_NAME := twrp_nabu
PRODUCT_BRAND := Xiaomi
PRODUCT_MODEL := Xiaomi Pad 5
PRODUCT_MANUFACTURER := Xiaomi
