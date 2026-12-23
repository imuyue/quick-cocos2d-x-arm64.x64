# 编译 Android 工程（支持 ARM64 / arm64-v8a）

本引擎支持打包 **ARM64（`arm64-v8a`）**、**ARMv7（`armeabi-v7a`）**、**x86 32 位（`x86`，适用于 Intel 安卓模拟器与 x86 设备）** 以及 **x86 64 位（`x86_64`）** 的 Android APK。原生层使用标准 **Lua 5.1.5** 和 **libc++（`c++_static`）**，最低系统版本为 **Android 5.0（API 21）**。

引擎根目录提供了一键打包脚本 **`build-android.bat`**（内部调用 `tools/build-android.ps1`）。它直接在命令行完成原生库编译、资源编译、dex 生成、APK 打包对齐与签名，**不需要安装或配置 Ant、Gradle，也不需要 Eclipse ADT**。

~

## 环境要求

开始编译前，请准备以下工具（注意路径中不要包含中文和空格）：

1. **Android NDK**（推荐 **NDK r21e**；任何支持 `arm64-v8a` 与 `libc++` 的 NDK r16+ 理论上均可，但本文以 NDK r21e 实测）
   - 不支持老旧的 NDK r9d（没有 `arm64-v8a` 工具链）。
   - 配置方式（任选其一）：
     - 设置环境变量 `NDK_ROOT` 或 `ANDROID_NDK_ROOT` 指向 NDK 根目录。
     - 或者在运行脚本时传入 `-NdkRoot "你的NDK路径"`。
2. **Android SDK**（需包含 Build Tools 和 Platform）
   - 推荐 Build Tools 30+ / 35.0.0（脚本自动使用包含 `aapt2.exe` 的最高版本）。
   - 至少安装一个 Android Platform（例如 `platforms/android-35/android.jar`，脚本自动选取最高版本）。
   - 配置方式：设置环境变量 `ANDROID_HOME` 或 `ANDROID_SDK_ROOT`，或运行时传入 `-SdkRoot "你的SDK路径"`。
3. **JDK 17**（或其他 64 位 JDK，用于 `javac` 与 `keytool`）
   - 脚本会优先尝试查找 `JAVA_HOME` 或常见 JDK 安装目录。

PowerShell 临时设置环境变量示例：

```powershell
$env:ANDROID_NDK_ROOT = "D:\Android\android-ndk-r21e"
$env:ANDROID_HOME = "D:\Android\Sdk"
$env:JAVA_HOME = "C:\Program Files\Java\jdk-17"
```

~

## 一键编译打包

### 1. 准备项目目录

确保你的项目目录包含 `src/main.lua`，例如：

```text
MyGame/
├── src/
│   ├── main.lua
│   └── config.lua      # 可选：若存在，脚本会读取 CONFIG_SCREEN_ORIENTATION / WIDTH / HEIGHT
├── res/                # 可选：图片、音频等资源
└── config.json         # 可选：若包含合法的 init_cfg，则直接使用你的 config.json
```

引擎在打包时会自动把 `quick/framework` 和 `quick/cocos` 的 Lua 框架文件复制进 APK 的 `assets/src/`，无需手动拷贝。项目脚本中依然使用平时的写法（如 `require("framework.init")`、`require("cocos.init")`）。

### 2. 执行打包脚本

在引擎根目录打开 PowerShell 或 CMD，执行 `build-android.bat`（它是 `tools/build-android.ps1` 的包装器，因此后面的参数用 PowerShell 风格 `-参数名 值` 传递）：

```bat
rem 1. 默认打包 arm64-v8a（64 位 ARM 手机）
build-android.bat -Project "D:\Projects\MyGame" -PackageName "com.example.mygame"

rem 2. 指定多个 ABI（例如同时兼容 ARM64 和老款 32 位 ARM 手机）
build-android.bat -Project "D:\Projects\MyGame" -Abi "arm64-v8a,armeabi-v7a" -PackageName "com.example.mygame"

rem 3. 打包全部支持的 ABI（arm64-v8a + armeabi-v7a + x86 + x86_64）
build-android.bat -Project "D:\Projects\MyGame" -Abi all -PackageName "com.example.mygame"

rem 4. 打包 32 位 x86 模拟器包
build-android.bat -Project "D:\Projects\MyGame" -Abi "x86" -PackageName "com.example.mygame"

rem 5. 使用内置示例 2048 快速测试
build-android.bat -Project "quick\samples\2048" -PackageName "com.example.g2048" -AppName "2048"
```

常用参数说明：

- `-Project`（必填）：Lua 项目目录（含 `src` 和 `res`）。
- `-Abi`：目标架构，逗号分隔（`arm64-v8a`、`armeabi-v7a`、`x86`、`x86_64`），或填 `all`（包含全部 4 种 ABI）。默认为 `arm64-v8a`。
- `-PackageName`：Android 包名（例如 `com.example.mygame`）。默认 `com.quickx64.app`。
- `-AppName`：应用显示名称。默认取项目文件夹名。
- `-Entry`：入口脚本路径（相对于 APK 根目录），默认 `src/main.lua`。
- `-Output`：指定最终 APK 输出路径。默认为 `<项目目录>/dist/<AppName>-<Abi>.apk`。

### 3. 签名说明

- 如果不指定证书参数，脚本会默认使用 `~/.android/debug.keystore`（debug 调试证书）。如果这个文件不存在，脚本会自动用 `keytool` 生成一个，方便直接安装到手机测试。
- 发布正式版本时，请传入你自己的 keystore：

```bat
build-android.bat -Project "D:\Projects\MyGame" -PackageName "com.example.mygame" ^
  -Keystore "D:\keys\release.jks" -KeystorePassword "你的库密码" ^
  -KeyAlias "你的别名" -KeyPassword "你的密钥密码" ^
  -Output "D:\dist\MyGame-release.apk"
```

~

## 手动编译原生 .so（不打包 APK）

如果你只想用 NDK 编译原生动态库 `libcocos2dlua.so`：

- 模板工程位于 `quick/templates/lua-template-quick/frameworks/runtime-src/proj.android-arm64`。
- 在该目录下有 `jni/Android.mk` 和 `jni/Application.mk`（默认 `APP_ABI := arm64-v8a`）。
- 通过环境变量 `COCOS2DX_ROOT` 指定引擎根目录，然后运行 `build-native.bat`（或直接执行 `ndk-build`）。

建议日常打包仍使用根目录的 `build-android.bat`，它会自动在临时目录组装工程，不会污染你的源码目录。

~

## 第三方库与模块说明（重要）

由于引擎上游自带的预编译 `.a` 库**只有 32 位（armeabi / armeabi-v7a / x86）**，没有 `arm64-v8a` 版本，为了支持 64 位原生编译，Android 模板做了如下处理：

### 从源码编译的库（32 位与 64 位均支持）

以下库已经从仓库内置源码（`external/android-src/`）在 NDK 编译时直接编译为当前目标 ABI 的静态库：

- **libpng 1.6.10**：PNG 图片编解码完全正常。
- **FreeType 2.5.3**：字体渲染正常。
- **Chipmunk 7.0.1**：Chipmunk 物理引擎静态库正常编译（内置 `CP_USE_CGTYPES=0` 配置）。

### 默认关闭的模块

以下模块依赖仅有 32 位预编译 `.a` 的第三方库，因此在 Android 模板 `Application.mk` / `Android.mk` 中**默认关闭**（与 Windows x64 的全功能不同）：

- `CC_USE_CURL=0`：关闭基于 libcurl 的 `HttpClient` / `AssetsManager` / `lua_xml_http_request`。**注意**：Quick 扩展里的 `network.HTTPRequest`（`CCHTTPRequest`，走 Java `QuickHTTPInterface`）以及 LuaSocket（`socket.tcp` / `socket.http`）**仍然可用**。
- `CC_USE_JPEG=0` / `CC_USE_TIFF=0` / `CC_USE_WEBP=0`：关闭 JPEG / TIFF / WebP 图片解码（**PNG 不受影响**）。如果需要使用 JPG/WebP 图片，请先在编辑器/脚本中转换为 PNG。
- `CC_USE_3D=0`：关闭 3D 精灵/模型模块（与引擎编译体积和第三方依赖裁剪保持一致）。
- `CC_USE_SQLITE=0`：关闭 `lsqlite3` Lua 扩展（游戏存档可使用 `cc.UserDefault` 或 JSON 文件）。
- `CC_USE_CCBUILDER=0`：关闭 CocosBuilder 旧格式（请使用 `CC_USE_CCSTUDIO=1` 对应的 Cocos Studio `.csb` 格式）。

如果你确实需要以上某个模块（例如原生 `HttpClient`），需要自行获取对应第三方库的源码并交叉编译出 `arm64-v8a` 的 `.a` 静态库放入 `external/<模块>/prebuilt/android/arm64-v8a/`，然后在 `jni/Application.mk` 和 `jni/Android.mk` 中把对应的 `CC_USE_*` 改为 `1` 并加入 `LOCAL_STATIC_LIBRARIES`。

### 引擎层已经包含的 Android 修复

- `javaactivity-android.cpp`：`cocos_android_app_init` 等入口声明为 `extern "C"` 弱符号，避免在 64 位 ABI 上因 C++ 符号修饰名不同导致 JNI 找不到入口而崩溃。
- `main.cpp`：使用 `extern "C"` 定义入口函数，与引擎声明一致。
- 启动器默认不设置任何 XXTEA 密钥（与 Windows 版策略一致），直接运行普通 `.lua` 源码；如需加密 Lua 脚本，请参照 [对 Lua 字节码进行加密](../encrypt-lua-code/zh.md) 配置你自己的密钥。

~

## 常见问题

1. **提示找不到 `NDK` 或 `SDK`**：检查是否设置了 `ANDROID_NDK_ROOT` / `NDK_ROOT` 与 `ANDROID_HOME` / `ANDROID_SDK_ROOT` 环境变量；设置完系统环境变量后需要**重新打开**终端窗口。
2. **编译报 `'strcpy' called with string bigger than buffer`（FileServer.cpp）**：这是 Release 模式下不应该编译调试文件服务器导致的。`build-android.bat` 默认只编译 Release 必需的源文件（`NDK_DEBUG=0`，`CC_CODE_IDE_DEBUG_SUPPORT=0`），不会编译 `FileServer.cpp`。
3. **编译报 `#include <version>` 找到 `version` 文件**：在 Windows 不区分大小写的文件系统上，不要在引擎根目录放名为 `VERSION`（无扩展名）的文件，否则 Clang 包含标准库 `<version>` 头文件时会误读它。本仓库使用 `version.txt` 避免该冲突。
4. **安装到手机提示解析包错误**：确保手机的 Android 版本 >= 5.0（API 21），并且 APK 里包含了你手机 CPU 对应的 ABI（现在绝大多数手机都是 `arm64-v8a`）。

**[THE END]**
