#
# Copyright (C) 2026 The OrangeFox Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/xiaomi/nabu

# ==================================================
# == Build ==
# ==================================================
ALLOW_MISSING_DEPENDENCIES := true
BUILD_BROKEN_DUP_RULES := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
BUILD_BROKEN_MISSING_REQUIRED_MODULES := true

# ==================================================
# == Architecture ==
# ==================================================
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a-dotprod
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_VARIANT := cortex-a76

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := cortex-a76

TARGET_SUPPORTS_64_BIT_APPS := true

# ==================================================
# == Platform ==
# ==================================================
TARGET_OTA_ASSERT_DEVICE := nabu
PRODUCT_PLATFORM := msmnile
TARGET_BOOTLOADER_BOARD_NAME := msmnile
TARGET_NO_BOOTLOADER := true
TARGET_USES_UEFI := true
BOARD_USES_QCOM_HARDWARE := true
TARGET_BOARD_PLATFORM := msmnile
TARGET_BOARD_PLATFORM_GPU := qcom-adreno640
QCOM_BOARD_PLATFORMS += msmnile

# ==================================================
# == Kernel (prebuilt) ==
# ==================================================
TARGET_FORCE_PREBUILT_KERNEL := true
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/kernel
BOARD_BOOT_HEADER_VERSION := 3
BOARD_KERNEL_IMAGE_NAME := Image
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
# No BOARD_KERNEL_CMDLINE: with recovery-as-boot and header v3 the build only
# passes "twrpfastboot=1"; the rest of the cmdline comes from vendor_boot.

# ==================================================
# == AVB ==
# ==================================================
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3
BOARD_AVB_BOOT_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_BOOT_ALGORITHM := SHA256_RSA4096
BOARD_AVB_BOOT_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_BOOT_ROLLBACK_INDEX_LOCATION := 4
# Put the AVB footer right after the image instead of padding the
# image with zeros up to the full 128 MiB boot partition size.
BOARD_AVB_BOOT_ADD_HASH_FOOTER_ARGS += --dynamic_partition_size

# ==================================================
# == Partitions ==
# ==================================================
BOARD_FLASH_BLOCK_SIZE := 262144
BOARD_BOOTIMAGE_PARTITION_SIZE := 134217728
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 100663296
BOARD_DTBOIMG_PARTITION_SIZE := 33554432

BOARD_SUPER_PARTITION_SIZE := 9126805504
BOARD_SUPER_PARTITION_GROUPS := qti_dynamic_partitions
BOARD_QTI_DYNAMIC_PARTITIONS_SIZE := 9122611200
BOARD_QTI_DYNAMIC_PARTITIONS_PARTITION_LIST := system product system_ext odm vendor

BOARD_ROOT_EXTRA_FOLDERS := bluetooth dsp firmware persist
BOARD_SUPPRESS_SECURE_ERASE := true

TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USES_PRODUCTIMAGE := true
BOARD_USES_SYSTEM_EXTIMAGE := true
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_ODM := odm

BOARD_USES_METADATA_PARTITION := true

# ==================================================
# == A/B (recovery lives in boot) ==
# ==================================================
AB_OTA_UPDATER := true
BOARD_USES_RECOVERY_AS_BOOT := true
AB_OTA_PARTITIONS += \
    boot \
    dtbo \
    odm \
    mi_ext \
    product \
    system \
    system_ext \
    vendor \
    vendor_boot \
    vbmeta \
    vbmeta_system

# ==================================================
# == Recovery ==
# ==================================================
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery/root/system/etc/recovery.fstab
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_RECOVERY_QCOM_RTC_FIX := true
TARGET_USES_LOGD := true
TARGET_USES_MKE2FS := true
BOARD_HAS_LARGE_FILESYSTEM := true
BOARD_HAS_NO_REAL_SDCARD := true
RECOVERY_SDCARD_ON_DATA := true
TARGET_SYSTEM_PROP += $(DEVICE_PATH)/system.prop

# Security patch / version spoofing (lets keymaster accept the ROM's keys)
PLATFORM_SECURITY_PATCH := 2099-12-31
VENDOR_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)
BOOT_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)
PLATFORM_VERSION := 99.87.36
PLATFORM_VERSION_LAST_STABLE := $(PLATFORM_VERSION)

# ==================================================
# == Crypto (FBE + metadata, keymaster 4.1 / qseecomd) ==
# ==================================================
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
BOARD_USES_QCOM_FBE_DECRYPTION := true

# ==================================================
# == TWRP ==
# ==================================================
TW_THEME := portrait_hdpi
TARGET_SCREEN_WIDTH := 1600
TARGET_SCREEN_HEIGHT := 2560
TW_BRIGHTNESS_PATH := "/sys/class/backlight/panel0-backlight/brightness"
TW_MAX_BRIGHTNESS := 2047
TW_DEFAULT_BRIGHTNESS := 869
TW_FRAMERATE := 120
TW_INPUT_BLACKLIST := "hbtp_vm"
TW_SCREEN_BLANK_ON_BOOT := true
TW_NO_SCREEN_BLANK := true
TW_EXCLUDE_DEFAULT_USB_INIT := true
TW_EXCLUDE_APEX := true
TW_EXCLUDE_TWRPAPP := true
TW_EXTRA_LANGUAGES := true
TW_HAS_MTP := true
TW_INCLUDE_NTFS_3G := true
TW_NO_EXFAT_FUSE := false
TW_INCLUDE_RESETPROP := true
TW_INCLUDE_LIBRESETPROP := true
TW_INCLUDE_REPACKTOOLS := true
TW_INCLUDE_FASTBOOTD := true
TW_HAS_EDL_MODE := true
TW_USE_TOOLBOX := true
TW_NO_HAPTICS := true
TWRP_INCLUDE_LOGCAT := true

# ==================================================
# == OrangeFox ==
# ==================================================
OF_MAINTAINER := FuSan21
OF_USE_DMCTL := 1
OF_ENABLE_LPTOOLS := 1
OF_ENABLE_ALL_PARTITION_TOOLS := 1
OF_QUICK_BACKUP_LIST := /boot;/dtbo;/vendor_boot;/data;
# Fox lays out its UI on a 1080px-wide grid: 2560 * 1080 / 1600 = 1728
OF_SCREEN_H := 1728
OF_STATUS_H := 80
OF_STATUS_INDENT_LEFT := 48
OF_STATUS_INDENT_RIGHT := 48
OF_CLOCK_POS := 1
OF_ALLOW_DISABLE_NAVBAR := 0
OF_DISABLE_MIUI_SPECIFIC_FEATURES := 1
OF_NO_TREBLE_COMPATIBILITY_CHECK := 1

# ==================================================
# == Ramdisk fix-ups (run after the recovery root is assembled) ==
# ==================================================
# 1. Drop files left behind by a previously built variant (shared out/ dir).
# 2. Append the variant's extra partitions (Windows/ESP or Linux/ESP) to twrp.flags.
# 3. The mod scripts use '#!/sbin/bash'; point it at the Fox bash.
# 4. Drop bootctrl's own rc and device-type VINTF fragment (in /system it breaks
#    the framework manifest); init.recovery.qcom.rc and nabu-bootctrl.xml replace them.
BOARD_RECOVERY_IMAGE_PREPARE += \
    rm -f $(TARGET_RECOVERY_ROOT_OUT)/system/etc/vintf/manifest/boot-service.qti.xml \
          $(TARGET_RECOVERY_ROOT_OUT)/system/etc/init/android.hardware.boot-service.qti.recovery.rc; \
    bash $(DEVICE_PATH)/variants/prune.sh $(TARGET_RECOVERY_ROOT_OUT) $(TARGET_RECOVERY_DEVICE_DIRS); \
    if [ -f $(TARGET_RECOVERY_ROOT_OUT)/system/etc/twrp.flags.variant ]; then \
        cat $(TARGET_RECOVERY_ROOT_OUT)/system/etc/twrp.flags.variant >> $(TARGET_RECOVERY_ROOT_OUT)/system/etc/twrp.flags; \
        rm -f $(TARGET_RECOVERY_ROOT_OUT)/system/etc/twrp.flags.variant; \
    fi; \
    mkdir -p $(TARGET_RECOVERY_ROOT_OUT)/sbin; \
    [ -e $(TARGET_RECOVERY_ROOT_OUT)/sbin/bash ] || ln -sf /system/bin/bash $(TARGET_RECOVERY_ROOT_OUT)/sbin/bash;
