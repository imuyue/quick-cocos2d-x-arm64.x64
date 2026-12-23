#include "AppDelegate.h"
#include "ConfigParser.h"
#include <jni.h>
#include <android/log.h>

#define LOG_TAG "QuickPlayer"
#define LOGD(...) __android_log_print(ANDROID_LOG_DEBUG, LOG_TAG, __VA_ARGS__)

// Must have C linkage: Cocos2dxActivity calls this via a weak C symbol.
extern "C" void cocos_android_app_init(JNIEnv* env, jobject thiz) {
    (void)env;
    (void)thiz;
    LOGD("cocos_android_app_init");
    new AppDelegate();
}

extern "C" {
bool Java_org_cocos2dx_lua_AppActivity_nativeIsLandScape(JNIEnv*, jobject) {
    return ConfigParser::getInstance()->isLanscape();
}

bool Java_org_cocos2dx_lua_AppActivity_nativeIsDebug(JNIEnv*, jobject) {
#if (COCOS2D_DEBUG > 0)
    return true;
#else
    return false;
#endif
}
}
