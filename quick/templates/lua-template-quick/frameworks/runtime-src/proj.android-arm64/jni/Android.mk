LOCAL_PATH := $(call my-dir)

# Android NDK Makefile variables used by engine module conditions.
CC_USE_CURL := 0
CC_USE_CCSTUDIO := 1
CC_USE_CCBUILDER := 0
CC_USE_SPINE := 1
CC_USE_3D := 0
CC_USE_SQLITE := 0
CC_USE_PHYSICS := 0

# COCOS2DX_ROOT is passed by build-android.bat (or set it to your engine root).
ifndef COCOS2DX_ROOT
COCOS2DX_ROOT := $(abspath $(LOCAL_PATH)/../../../../../../..)
endif

$(call import-add-path,$(COCOS2DX_ROOT))
$(call import-add-path,$(COCOS2DX_ROOT)/cocos)
$(call import-add-path,$(COCOS2DX_ROOT)/external)
$(call import-add-path,$(COCOS2DX_ROOT)/quick/lib)
$(call import-add-path,$(COCOS2DX_ROOT)/quick/lib/quick-src)

SHARED_CLASSES := $(COCOS2DX_ROOT)/quick/templates/shared/frameworks/runtime-src/Classes
RUNTIME_CLASSES := $(COCOS2DX_ROOT)/quick/player/Classes/runtime

include $(CLEAR_VARS)
LOCAL_MODULE := cocos2dlua
LOCAL_SRC_FILES := \
    main.cpp \
    $(SHARED_CLASSES)/AppDelegate.cpp \
    $(SHARED_CLASSES)/ConfigParser.cpp \
    $(SHARED_CLASSES)/VisibleRect.cpp
LOCAL_C_INCLUDES := \
    $(LOCAL_PATH) \
    $(LOCAL_PATH)/runtime \
    $(RUNTIME_CLASSES) \
    $(SHARED_CLASSES) \
    $(COCOS2DX_ROOT)/cocos \
    $(COCOS2DX_ROOT)/cocos/scripting/lua-bindings/manual \
    $(COCOS2DX_ROOT)/external \
    $(COCOS2DX_ROOT)/external/protobuf-lite/src \
    $(COCOS2DX_ROOT)/external/lua/lua \
    $(COCOS2DX_ROOT)/external/lua/tolua \
    $(COCOS2DX_ROOT)/quick/lib/quick-src \
    $(COCOS2DX_ROOT)/quick/lib/quick-src/extra
LOCAL_STATIC_LIBRARIES := \
    cocos2d_lua_static \
    extra_static \
    lua_extensions_static \
    cocos_protobuf-lite_static
LOCAL_WHOLE_STATIC_LIBRARIES := cocos2dx_static
LOCAL_LDLIBS := -llog -landroid -lGLESv1_CM -lGLESv2 -lEGL -lz -latomic
include $(BUILD_SHARED_LIBRARY)

$(call import-module,protobuf-lite)
$(call import-module,cocos)
$(call import-module,scripting/lua-bindings/proj.android)
$(call import-module,lua_extensions)
$(call import-module,extra)
include $(NDK_ROOT)/sources/android/cpufeatures/Android.mk
