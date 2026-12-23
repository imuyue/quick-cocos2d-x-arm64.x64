# quick-cocos2d-x-x64

English | [中文](README.md)

quick-cocos2d-x-x64 is a **Windows x64 (64-bit)** edition of Quick-Cocos2d-x, based on [Quick-Cocos2dx-Community 3.3](https://github.com/u0u0/Quick-Cocos2dx-Community) with Cocos2d-x 3.x and the standard Lua 5.1.5 runtime.

It keeps the core Quick Lua framework, the `player` simulator, the UI widget library and the bundled samples, while adding complete x64 Visual Studio projects and 64-bit third-party dependencies. It ships **without any hardcoded private keys**: you can run plain Lua projects directly, or encrypt your own scripts with **your own** XXTEA key for release.

**Native 64-bit:** Both `libcocos2d.dll` and `player3.exe` are built as x86-64 (AMD64) on top of standard Lua 5.1.5, removing the 32-bit process memory limit.

**Ready to build:** Required x64 third-party libraries are bundled under `external/x64-deps`. No external vcpkg setup is needed — install Visual Studio 2022 and build in one step.

**Full Quick framework:** Retains Quick's Lua OOP framework, the `ui` widget library, CCSLoader (Cocos Studio UI), Spine, Box2D / Chipmunk physics, WebSocket and LuaSocket networking.

**Clean key policy:** The engine sets no XXTEA key by default and reads standard unencrypted scripts and assets. When you need script protection, package with `compile_scripts` using your own key.

- Upstream community repository: [https://github.com/u0u0/Quick-Cocos2dx-Community](https://github.com/u0u0/Quick-Cocos2dx-Community)
- Original Quick-Cocos2d-x: [https://github.com/chukong/quick-cocos2d-x](https://github.com/chukong/quick-cocos2d-x)
- Issues for this repository: [https://github.com/imuyue/quick-cocos2d-x-x64/issues](https://github.com/imuyue/quick-cocos2d-x-x64/issues)

~


## Quick Start

- Clone or download this repository on 64-bit Windows 10 / 11.
- (Optional) Run `setup_win.bat` in the repository root to set the `QUICK_COCOS2DX_ROOT` environment variable.
- Run `build-x64.bat` in the root directory to build the x64 engine, then launch `quick/player/proj.x64/Release.x64/player3.exe`.

You can also open `quick/player/proj.x64/player.sln` in Visual Studio 2022 (with the **Desktop development with C++** workload and **MSVC v143** build tools installed) and build `Release | x64`.

After building, `player3.exe` can be started directly without setting environment variables. It resolves the engine root in this order: environment variable `QUICK_COCOS2DX_ROOT`, environment variable `QUICK_V3_ROOT`, command-line `-quick <path>`, then an upward search from the executable directory.

![](docs/res/player_screenshot.png)

Click **Samples** on the welcome screen to run bundled samples. To launch a specific sample (such as 2048) directly from the command line:

```bat
cd quick\player\proj.x64\Release.x64
player3.exe -workdir "..\..\..\..\quick\samples\2048" -file "src\main.lua" -size 800x600 -disable-console
```

~


## Command-Line Options

`player3.exe` supports the following common flags:

- `-workdir <dir>`: Project root directory (also the default writable directory).
- `-file <path>`: Entry Lua script (defaults to `$(PROJDIR)/src/main.lua`).
- `-writable <dir>`: Separate writable directory for saves, `UserDefault`, etc.
- `-package.path <path>`: Custom Lua `package.path` (supports the `$(PROJDIR)` placeholder).
- `-size <W>x<H>`: Window size, e.g. `-size 1280x720`.
- `-landscape` / `-portrait`: Switch to landscape or portrait preset size.
- `-scale <factor>`: Window scale factor.
- `-console` / `-disable-console`: Show or hide the debug console window.
- `-quick <path>`: Manually specify the engine root directory.

~


## Creating a Project

You can create a new project with the bundled script (a PHP interpreter is included under `quick/bin/win32`, so no separate PHP installation is needed):

```bat
cd quick\bin
create_project.bat -p com.example.hello -o D:\Projects\hello -r landscape
```

Then run it with the x64 player:

```bat
cd ..\player\proj.x64\Release.x64
player3.exe -workdir "D:\Projects\hello" -file "src\main.lua" -landscape
```

**Note**: `create_project.bat` generates `proj.win32` template files by default. For Windows development and debugging, simply run your project's `src/main.lua` with the x64 `player3.exe`. See [Use the x64 Projects (Chinese)](docs/howto/use-project-win-x64/zh.html) for details on native x64 builds.

~


## Script Encryption (XXTEA)

The engine embeds **no private keys**. To encrypt scripts for release, use `compile_scripts.bat` under `quick/bin` with **your own key**.

Example — per-file encryption (keeps directory structure):

```bat
cd quick\bin
compile_scripts.bat -i "D:\Projects\hello\src" -o "D:\Projects\hello\src_encrypted" -m files -e xxtea_chunk -ek "1234567890abcdef" -es "XXTEA" -ex lua
```

- **Key length**: XXTEA uses a fixed **16-byte key** (padded with `\0` if shorter, truncated if longer), so use a **16-character ASCII key**.
- **Signature**: Default signature header is `XXTEA` (`-es XXTEA`).
- **Enable in C++**: Call `stack->setXXTEAKeyAndSign("1234567890abcdef", strlen("1234567890abcdef"), "XXTEA", strlen("XXTEA"));` in `AppDelegate::applicationDidFinishLaunching()` before loading scripts.
- **Encrypted ZIP mode**: Use `-e xxtea_zip` to produce an encrypted archive, then call `stack->loadChunksFromZIP("res/game.zip");` after setting the key. Modules inside are preloaded by module name (start with `require("main")`).

See [Encrypting Lua Bytecode (Chinese)](docs/howto/encrypt-lua-code/zh.md) for the full parameter reference.

**Important**: The engine **does not automatically decrypt encrypted PNG, Plist or audio assets**. Decrypt any externally encrypted assets into standard formats before placing them in your project.

~


## Documentation

- [Set up Windows x64 build environment (Chinese)](docs/howto/setup_development_environment_on_windows/zh.html)
- [Use the x64 Visual Studio projects (Chinese)](docs/howto/use-project-win-x64/zh.html)
- [Create a project (Chinese)](docs/howto/create-project/zh.md)
- [Player user manual (Chinese)](docs/howto/player-user-manual/zh.html)
- [Encrypt Lua bytecode (Chinese)](docs/howto/encrypt-lua-code/zh.md)
- [Quick event reference (Chinese)](docs/howto/events-in-quick/zh.md)
- [API Documentation](docs/api/index.html)

~


## License

Follows the upstream licenses: Cocos2d-x, Quick-Cocos2d-x and Quick-Cocos2dx-Community are MIT licensed (third-party components use their respective licenses under `licenses/`).
