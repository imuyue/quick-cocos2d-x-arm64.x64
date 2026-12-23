# Build libpng 1.6.10 from bundled source (supports all NDK ABIs including arm64-v8a and x86_64).
_LOCAL_DIR := $(call my-dir)
PNG_ROOT := $(abspath $(_LOCAL_DIR)/../../../android-src/libpng)
LOCAL_PATH := $(PNG_ROOT)
include $(CLEAR_VARS)
LOCAL_MODULE := cocos_png_static
LOCAL_MODULE_FILENAME := png
LOCAL_SRC_FILES := png.c pngerror.c pngget.c pngmem.c pngpread.c pngread.c pngrio.c pngrtran.c pngrutil.c pngset.c pngtrans.c pngwio.c pngwrite.c pngwtran.c pngwutil.c
LOCAL_EXPORT_C_INCLUDES := $(PNG_ROOT)
LOCAL_C_INCLUDES := $(PNG_ROOT)
LOCAL_CFLAGS := -DPNG_ARM_NEON_OPT=0 -DPNG_NO_MMX_CODE
include $(BUILD_STATIC_LIBRARY)
