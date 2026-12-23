# Build FreeType 2.5.3 from bundled source (supports all NDK ABIs including arm64-v8a and x86_64).
_LOCAL_DIR := $(call my-dir)
FREETYPE_ROOT := $(abspath $(_LOCAL_DIR)/../../../android-src/freetype2)
LOCAL_PATH := $(FREETYPE_ROOT)
include $(CLEAR_VARS)
LOCAL_MODULE := cocos_freetype2_static
LOCAL_MODULE_FILENAME := freetype2
# FreeType 2.5.3 ships an obsolete aflatin2.c beside the active autofit
# sources; it targets a different internal API and must not be compiled.
LOCAL_SRC_FILES := $(filter-out \
    src/autofit/autofit.c src/autofit/aflatin2.c \
    src/base/ftbase.c src/base/ftmac.c \
    src/bdf/bdf.c src/cache/ftcache.c src/cff/cff.c \
    src/cid/type1cid.c src/gxvalid/gxvalid.c src/otvalid/otvalid.c \
    src/pcf/pcf.c src/pfr/pfr.c src/psaux/psaux.c \
    src/pshinter/pshinter.c src/psnames/psnames.c src/raster/raster.c \
    src/sfnt/sfnt.c src/smooth/smooth.c src/truetype/truetype.c \
    src/type1/type1.c src/type42/type42.c \
    src/bzip2/%.c src/gzip/%.c src/tools/%.c, \
    $(patsubst $(FREETYPE_ROOT)/%,%,$(wildcard $(FREETYPE_ROOT)/src/*/*.c))) \
    src/gzip/ftgzip.c
LOCAL_EXPORT_C_INCLUDES := $(FREETYPE_ROOT)/include
LOCAL_C_INCLUDES := $(FREETYPE_ROOT)/include
LOCAL_CFLAGS := -DFT2_BUILD_LIBRARY
include $(BUILD_STATIC_LIBRARY)
