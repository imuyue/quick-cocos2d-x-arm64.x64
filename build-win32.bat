@echo off
setlocal EnableExtensions

rem ==========================================================================
rem  quick-cocos2d-x-x64  one-click Win32 (32-bit desktop) build script
rem  Usage:
rem    build-win32.bat              -> Release Win32 build
rem    build-win32.bat Debug        -> Debug Win32 build
rem    build-win32.bat Release rebuild -> clean + rebuild
rem ==========================================================================

set "ENGINE_ROOT=%~dp0"
set "CONFIG=%~1"
if "%CONFIG%"=="" set "CONFIG=Release"
set "TARGET=Build"
if /i "%~2"=="rebuild" set "TARGET=Rebuild"
if /i "%~2"=="clean" set "TARGET=Clean"

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
set "MSBUILD="

if defined MSBUILD_EXE if exist "%MSBUILD_EXE%" set "MSBUILD=%MSBUILD_EXE%"

if not defined MSBUILD if exist "%VSWHERE%" (
    for /f "usebackq delims=" %%i in (`"%VSWHERE%" -latest -prerelease -products * -requires Microsoft.Component.VC.Tools.x86.x64 -property installationPath`) do (
        if exist "%%i\MSBuild\Current\Bin\MSBuild.exe" set "MSBUILD=%%i\MSBuild\Current\Bin\MSBuild.exe"
    )
)

if not defined MSBUILD if exist "%ProgramFiles%\Microsoft Visual Studio\18\Insiders\MSBuild\Current\Bin\MSBuild.exe" (
    set "MSBUILD=%ProgramFiles%\Microsoft Visual Studio\18\Insiders\MSBuild\Current\Bin\MSBuild.exe"
)
if not defined MSBUILD if exist "%ProgramFiles%\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe" (
    set "MSBUILD=%ProgramFiles%\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe"
)
if not defined MSBUILD if exist "%ProgramFiles%\Microsoft Visual Studio\2022\Professional\MSBuild\Current\Bin\MSBuild.exe" (
    set "MSBUILD=%ProgramFiles%\Microsoft Visual Studio\2022\Professional\MSBuild\Current\Bin\MSBuild.exe"
)
if not defined MSBUILD if exist "%ProgramFiles(x86)%\Microsoft Visual Studio\2022\BuildTools\MSBuild\Current\Bin\MSBuild.exe" (
    set "MSBUILD=%ProgramFiles(x86)%\Microsoft Visual Studio\2022\BuildTools\MSBuild\Current\Bin\MSBuild.exe"
)

if not defined MSBUILD (
    echo [ERROR] MSBuild with C++ toolchain was not found.
    echo         Set MSBUILD_EXE environment variable to your MSBuild.exe path.
    exit /b 1
)

set "SLN=%ENGINE_ROOT%quick\player\proj.win32\player.sln"
echo [INFO] Engine   : %ENGINE_ROOT%
echo [INFO] MSBuild  : %MSBUILD%
echo [INFO] Target   : %TARGET% ^| %CONFIG%^|Win32 ^| v143

"%MSBUILD%" "%SLN%" /t:%TARGET% /m /nologo /v:m /p:Configuration=%CONFIG% /p:Platform=Win32 /p:PlatformToolset=v143
if errorlevel 1 (
    echo [ERROR] Build failed.
    exit /b 1
)

if /i not "%TARGET%"=="Clean" (
    echo [OK] Output: %ENGINE_ROOT%quick\player\proj.win32\%CONFIG%.win32\player3.exe
)
exit /b 0
