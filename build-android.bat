@echo off
setlocal
set "ENGINE_ROOT=%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%ENGINE_ROOT%tools\build-android.ps1" %*
