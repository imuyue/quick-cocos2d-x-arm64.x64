# Build Chipmunk 7.0.1 from bundled source (supports all NDK ABIs including arm64-v8a and x86_64).
_LOCAL_DIR := $(call my-dir)
CHIPMUNK_ROOT := $(abspath $(_LOCAL_DIR)/../../../android-src/chipmunk)
LOCAL_PATH := $(CHIPMUNK_ROOT)
include $(CLEAR_VARS)
LOCAL_MODULE := cocos_chipmunk_static
LOCAL_MODULE_FILENAME := chipmunk
LOCAL_SRC_FILES := $(filter-out src/cpHastySpace.c,$(patsubst $(CHIPMUNK_ROOT)/%,%,$(wildcard $(CHIPMUNK_ROOT)/src/*.c)))
LOCAL_EXPORT_C_INCLUDES := $(CHIPMUNK_ROOT)/include $(CHIPMUNK_ROOT)/src
LOCAL_C_INCLUDES := $(CHIPMUNK_ROOT)/include $(CHIPMUNK_ROOT)/src
LOCAL_CFLAGS := -DCP_USE_CGTYPES=0 -DCP_USE_CGPOINTS=0 -DCHIPMUNK_FFI=0
include $(BUILD_STATIC_LIBRARY)
