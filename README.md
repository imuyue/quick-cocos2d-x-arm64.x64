# quick-cocos2d-x-x64

[English](README_EN.md) | 中文

quick-cocos2d-x-x64 是在 Quick-Cocos2d-x（基于 [Quick-Cocos2dx-Community 3.3](https://github.com/u0u0/Quick-Cocos2dx-Community)）之上适配的 **64 位（Windows x64 与 Android ARM64）** 版本，底层基于 Cocos2d-x 3.x，使用 Lua 5.1.5 运行时。

它保留了 Quick-Cocos2d-x 的核心 Lua 框架、player 模拟器、UI 控件库和示例，新增了完整的 Windows x64 Visual Studio 工程与 Android `arm64-v8a` 工程支持，并且**不内置任何项目专用密钥**：既可以直接运行未加密的 Lua 项目，也可以使用你自己的 XXTEA 密钥加密脚本后发布。

**原生 64 位：** Windows 端 `libcocos2d.dll` 与模拟器 `player3.exe` 以 x64（AMD64）编译运行；Android 端支持 `arm64-v8a`（同时兼容 `x86_64` 和 `armeabi-v7a`）。全平台使用标准 Lua 5.1.5，摆脱 32 位进程的内存限制。

**开箱即编译：** 常用 x64 第三方依赖已随仓库放在 `external/x64-deps` 中，无需额外安装 vcpkg，安装 Visual Studio 2022 即可一键构建。

**完整的 Quick 框架：** 保留 Quick 的 Lua 面向对象框架、`ui` 控件库、CCSLoader（Cocos Studio UI）、Spine、Box2D / Chipmunk 物理、WebSocket 和 LuaSocket 网络支持。

**自主可控的脚本加密：** 引擎默认不设置任何 XXTEA 密钥，按标准方式读取未加密脚本和资源；需要保护代码时，使用 `compile_scripts` 配合你自己的密钥打包即可。

- 上游社区版仓库 [https://github.com/u0u0/Quick-Cocos2dx-Community](https://github.com/u0u0/Quick-Cocos2dx-Community)
- 原版 Quick-Cocos2d-x [https://github.com/chukong/quick-cocos2d-x](https://github.com/chukong/quick-cocos2d-x)
- 当前仓库 Issues [https://github.com/imuyue/quick-cocos2d-x-x64/issues](https://github.com/imuyue/quick-cocos2d-x-x64/issues)

~


## 快速开始

- 克隆或下载本仓库源码（Windows 10 / 11 64 位）
- （可选）运行根目录下的 `setup_win.bat` 设置环境变量 `QUICK_COCOS2DX_ROOT`
- 在根目录执行 `build-x64.bat` 编译 x64 引擎，然后运行 `quick/player/proj.x64/Release.x64/player3.exe`

也可以使用 Visual Studio 2022（需安装“使用 C++ 的桌面开发”工作负载，含 MSVC v143 工具集）打开 `quick/player/proj.x64/player.sln`，选择 `Release | x64` 编译运行。

如果需要兼容老设备的 **32 位 Windows（Win32）** 程序，根目录也提供了 `build-win32.bat` 脚本（或直接打开 `quick/player/proj.win32/player.sln` 选 `Release | Win32`），已适配 MSVC v143 工具集和 32 位第三方预编译库，输出在 `quick/player/proj.win32/Release.win32/player3.exe`。

编译后无需手动设置环境变量即可启动 `player3.exe`（程序会依次查找环境变量 `QUICK_COCOS2DX_ROOT`、`QUICK_V3_ROOT`、命令行 `-quick` 参数，并从 exe 所在目录向上自动定位引擎根目录）。

![](docs/res/player_screenshot.png)

在欢迎界面点击“示例”可以运行内置示例。也可以直接用命令行运行指定示例，例如 2048：

```bat
cd quick\player\proj.x64\Release.x64
player3.exe -workdir "..\..\..\..\quick\samples\2048" -file "src\main.lua" -size 800x600 -disable-console
```

~


## 更进一步

- [设置 quick-cocos2d-x-x64 在 Windows 下的编译环境](docs/howto/setup_development_environment_on_windows/zh.html)
- [编译 Android 工程（ARM64 / arm64-v8a）](docs/howto/compile-android/zh.md)
- [如何使用 proj.x64 工程](docs/howto/use-project-win-x64/zh.html)
- [创建工程](docs/howto/create-project/zh.md)
- [player 使用说明](docs/howto/player-user-manual/zh.html)
- [用 CCSLoader 读取 Cocos Studio 输出的场景/UI 文件](docs/howto/use-ccsloader/zh.html)
- [使用 bindings-generator 导出自定义 C++ 类](docs/howto/use-bindings-generator/zh.md)
- [对 Lua 字节码进行加密](docs/howto/encrypt-lua-code/zh.md)
- [Quick 事件参考](docs/howto/events-in-quick/zh.md)
- [API 文档](docs/api/index.html)

~


## 命令行启动参数

`player3.exe` 支持以下常用参数：

- `-workdir <目录>`：指定项目根目录（默认也是存档可写目录）。
- `-file <路径>`：指定入口 Lua 脚本（默认 `$(PROJDIR)/src/main.lua`）。
- `-writable <目录>`：单独指定存档、`UserDefault` 等可写文件输出目录。
- `-package.path <路径>`：自定义 Lua `package.path`（支持 `$(PROJDIR)` 占位符）。
- `-size <宽>x<高>`：指定窗口尺寸，例如 `-size 1280x720`。
- `-landscape` / `-portrait`：切换横屏或竖屏预设尺寸。
- `-scale <倍数>`：窗口缩放倍率。
- `-console` / `-disable-console`：显示或隐藏调试控制台窗口。
- `-quick <路径>`：手动指定引擎根目录。

~


## 脚本加密说明（XXTEA）

本引擎**不包含任何内置密钥**。如果你希望发布时加密 Lua 脚本，可以在 `quick/bin` 目录下使用 `compile_scripts.bat` 配合你自己的密钥打包，具体参数和 C++ 设置方法见 [对 Lua 字节码进行加密](docs/howto/encrypt-lua-code/zh.md)。

**注意**：引擎不会自动解密经过外部加密的图片、Plist 或音频文件。若素材本身已加密，请先还原为标准资源格式后再运行。

~


## Android ARM64 打包

引擎支持打包 **ARM64（`arm64-v8a`）**、**x86 32 位（`x86`）**、x86 64 位（`x86_64`）以及 **ARMv7（`armeabi-v7a`）** 的 Android APK。

使用根目录的一键打包脚本 `build-android.bat`，它会自动调用 NDK `ndk-build` 编译原生库、SDK Build Tools（`aapt2`、`d8`、`zipalign`、`apksigner`）和 JDK 完成资源打包、对齐与签名，**无需安装或配置 Ant、Gradle**：

```bat
rem 默认打包 arm64-v8a
build-android.bat -Project "D:\MyGame" -PackageName "com.example.mygame"

rem 打包 32 位 x86（适用于部分安卓模拟器 / x86 设备）
build-android.bat -Project "D:\MyGame" -Abi "x86" -PackageName "com.example.mygame"

rem 同时打包多个 ABI（或传入 -Abi all 打包 arm64-v8a,armeabi-v7a,x86,x86_64）
build-android.bat -Project "D:\MyGame" -Abi "arm64-v8a,x86" -PackageName "com.example.mygame"
```

- 环境要求：**NDK r21e**（推荐，需支持 `arm64-v8a` 的版本）、**Android SDK Build Tools**（如 35.0.0，含 `android.jar`）、**JDK 17**。
- 通过环境变量 `ANDROID_NDK_ROOT` / `NDK_ROOT` 和 `ANDROID_HOME` / `ANDROID_SDK_ROOT` 指定工具路径，也可用 `-NdkRoot`、`-SdkRoot` 参数显式传入。
- 签名：默认使用 `~/.android/debug.keystore`（不存在会自动生成）。发布正式包请传 `-Keystore`、`-KeystorePassword`、`-KeyAlias`、`-KeyPassword` 指定自己的签名证书。
- 输出位置：默认输出到 `<项目目录>/dist/` 下。详细说明见 [编译 Android 工程](docs/howto/compile-android/zh.md)。

~


## 开源协议

遵循原项目开源协议：Cocos2d-x、Quick-Cocos2d-x 及 Quick-Cocos2dx-Community 均采用 MIT 协议（第三方组件遵循各自许可证，详见 `licenses/` 目录）。
