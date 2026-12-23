PNG_ROOT := $(APP_PROJECT_PATH)/../third_party/libpng-1.6.10
LOCAL_PATH := $(PNG_ROOT)

include $(CLEAR_VARS)
LOCAL_MODULE := cocos_png_static
LOCAL_MODULE_FILENAME := png
LOCAL_SRC_FILES := png.c pngerror.c pngget.c pngmem.c pngpread.c pngread.c pngrio.c pngrtran.c pngrutil.c pngset.c pngtrans.c pngwio.c pngwrite.c pngwtran.c pngwutil.c
LOCAL_EXPORT_C_INCLUDES := $(PNG_ROOT) $(COCOS2DX_ROOT)/external/png/include/android
LOCAL_C_INCLUDES := $(PNG_ROOT) $(COCOS2DX_ROOT)/external/png/include/android
LOCAL_CFLAGS := -DPNG_ARM_NEON_OPT=0 -DPNG_NO_MMX_CODE
include $(BUILD_STATIC_LIBRARY)
