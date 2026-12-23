CHIPMUNK_ROOT := $(APP_PROJECT_PATH)/../third_party/Chipmunk2D-Chipmunk-7.0.1
LOCAL_PATH := $(CHIPMUNK_ROOT)

include $(CLEAR_VARS)
LOCAL_MODULE := cocos_chipmunk_static
LOCAL_MODULE_FILENAME := chipmunk
LOCAL_SRC_FILES := $(filter-out src/cpHastySpace.c,$(patsubst $(CHIPMUNK_ROOT)/%,%,$(wildcard $(CHIPMUNK_ROOT)/src/*.c)))
LOCAL_EXPORT_C_INCLUDES := $(CHIPMUNK_ROOT)/include $(CHIPMUNK_ROOT)/src
LOCAL_C_INCLUDES := $(CHIPMUNK_ROOT)/include $(CHIPMUNK_ROOT)/src
LOCAL_CFLAGS := -DCP_USE_CGTYPES=0 -DCP_USE_CGPOINTS=0
include $(BUILD_STATIC_LIBRARY)
