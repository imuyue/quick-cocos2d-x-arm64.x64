@echo off
rem Build native libcocos2dlua.so with ndk-build (expects COCOS2DX_ROOT and NDK_ROOT or ANDROID_NDK_ROOT).
setlocal
set "HERE=%~dp0"
set "NDK=%NDK_ROOT%"
if "%NDK%"=="" set "NDK=%ANDROID_NDK_ROOT%"
if "%NDK%"=="" (
    echo [ERROR] Please set NDK_ROOT or ANDROID_NDK_ROOT to your Android NDK r16+ / r21e directory.
    exit /b 1
)
call "%NDK%\ndk-build.cmd" -C "%HERE%" -j8 NDK_DEBUG=0 "COCOS2DX_ROOT=%COCOS2DX_ROOT%"
