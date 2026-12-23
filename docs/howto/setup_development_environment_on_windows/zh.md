# 设置 quick-cocos2d-x-x64 在 Windows 下的编译环境

配置编译环境的基本步骤：

1. 下载 quick-cocos2d-x-x64 源代码
2. 安装 Visual Studio 2022（含 MSVC v143 与 Windows SDK）
3. 设置运行环境变量
4. 编译 x64 引擎并启动 player
5. （可选）编译 Android 工程所需的 Java SDK 与 Android NDK

## Step 1: 下载源代码

克隆或下载本仓库：

```
git clone https://github.com/imuyue/quick-cocos2d-x-x64.git
```

引擎根目录的放置建议：

- 路径中尽量**不要包含中文和空格**（特别是后续要编译 Android NDK 工程时，路径含中文或空格会导致构建失败）。
- 不需要放在某个特定磁盘分区，也不要放得太深导致路径超长。

~

## Step 2: 安装 Visual Studio 2022

从 [Visual Studio 官网](https://visualstudio.microsoft.com/zh-hans/downloads/) 下载并安装 **Visual Studio 2022 Community / Professional**，或者仅安装命令行构建用的 **Build Tools for Visual Studio 2022**。

安装时勾选工作负载 **“使用 C++ 的桌面开发”**，并确认包含以下组件：

- **MSVC v143 - VS 2022 C++ x64/x86 生成工具**
- **Windows 10 SDK**（或 Windows 11 SDK）

本仓库已经把常用的 x64 第三方依赖放在 `external/x64-deps` 中，**无需另外安装或配置 vcpkg**。

~

## Step 3: 设置运行环境

双击运行根目录下的 **setup_win.bat**，它会设置两个用户环境变量：

- `QUICK_COCOS2DX_ROOT`：原版 Quick 习惯使用的环境变量，同时兼容部分脚本。
- `QUICK_V3_ROOT`：本引擎命令行工具脚本（如 `create_project.bat`）使用。

设置成功后重新打开命令行窗口即可生效。

**注意**：运行 `player3.exe` 本身**不强制**要求先运行 `setup_win.bat`。只要从仓库目录内启动 `player3.exe`，程序会自动从 exe 所在目录向上查找到引擎根目录；你也可以在启动参数里传入 `-quick "引擎根目录路径\"` 显式指定。

~

## Step 4: 编译 x64 引擎并启动 player

### 方式一：一键脚本编译

在仓库根目录打开命令行窗口，执行：

```
rem 默认编译 Release|x64
build-x64.bat

rem 完整重新编译
build-x64.bat Release rebuild

rem 编译 Debug 版本
build-x64.bat Debug
```

脚本会自动查找本机的 MSBuild.exe（支持正式版和预览版 Visual Studio）。如果未能自动找到，可以先设置环境变量 `MSBUILD_EXE` 指向你的 `MSBuild.exe` 再执行脚本。

编译完成后，产物位于：

```
quick\player\proj.x64\Release.x64\player3.exe
quick\player\proj.x64\Release.x64\libcocos2d.dll
```

同时脚本会自动把运行所需的所有 x64 第三方 DLL 复制到同一目录，直接运行 `player3.exe` 即可看到欢迎界面并运行内置示例。

### 方式二：使用 Visual Studio 编译

1. 用 Visual Studio 2022 打开 `quick\player\proj.x64\player.sln`。
2. 顶部配置选择 `Release | x64`（或 `Debug | x64`）。
3. 菜单 **生成 -> 生成解决方案**。

~

## Step 5:（可选）Android 编译环境

`player3.exe` 和 x64 引擎编译**不需要** Java 或 Android NDK。只有当你需要编译 Android 包（`.so` / `.apk`）时才需要额外安装：

- **JDK 17**（配置 `JAVA_HOME`）
- **Android SDK**（含 Build Tools 与 `android.jar`，配置 `ANDROID_HOME`）
- **Android NDK**（推荐 **NDK r21e**，配置 `NDK_ROOT` 或 `ANDROID_NDK_ROOT`，支持 `arm64-v8a` / `armeabi-v7a` / `x86_64`）

配置好环境变量后，无需 Ant 或 Gradle，直接在仓库根目录执行 `build-android.bat` 即可打包出 APK，详见 [编译 Android 工程](../compile-android/zh.md)。

~

## 常见问题

- **提示 `MSB8020` 找不到 `v100` / `v120` 平台工具集**：说明你打开的是 `proj.win32` 下的旧工程。请使用 `quick\player\proj.x64\player.sln` 或根目录的 `build-x64.bat`。
- **提示缺少 `.dll` 文件**：请在 `quick\player\proj.x64\Release.x64\` 目录内直接运行 `player3.exe`，不要单独把 exe 拷贝到别的文件夹。若 DLL 不全，重新运行 `build-x64.bat Release` 会自动复制齐全。
- **启动后黑屏或加载脚本报错**：确认你的 Lua 脚本是普通 `.lua` 源码或标准 Lua 5.1 字节码。本引擎使用标准 Lua 5.1.5，不支持 LuaJIT 字节码。
