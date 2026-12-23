@echo off
set "QUICK_COCOS2DX_ROOT=%~dp0"
set "QUICK_V3_ROOT=%~dp0"
set "SETX=setx"

ver | find "XP" > nul
if %ERRORLEVEL% == 0 (
    set "SETX=%~dp0quick\bin\win32\setx.exe"
)

echo.
echo config:
echo.

%SETX% QUICK_COCOS2DX_ROOT "%QUICK_COCOS2DX_ROOT%"
%SETX% QUICK_V3_ROOT "%QUICK_V3_ROOT%"

echo QUICK_COCOS2DX_ROOT = "%QUICK_COCOS2DX_ROOT%"
echo QUICK_V3_ROOT = "%QUICK_V3_ROOT%"
echo.

pause
