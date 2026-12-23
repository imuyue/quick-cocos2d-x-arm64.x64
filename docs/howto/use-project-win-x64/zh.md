# 如何使用 proj.x64 工程

本仓库在 `proj.x64` 目录下提供完整的 64 位 Visual Studio 工程，不需要使用旧的 32 位 `proj.win32` 工程来编译 x64 版本。

### 使用引擎自带的 x64 解决方案

引擎自带的 player 解决方案位于：

```
quick\player\proj.x64\player.sln
```

打开后包含以下项目：

- `player3`：模拟器可执行程序（生成 `player3.exe`）
- `libluacocos2d`：Lua 绑定静态库
- `libcocos2d`：核心引擎动态库（生成 `libcocos2d.dll`）
- `libbox2d`：Box2D 物理引擎静态库
- `libSpine`：Spine 骨骼动画静态库

### 在 Visual Studio 中调试你的游戏项目

1. 用 Visual Studio 2022 打开 `quick\player\proj.x64\player.sln`。
2. 确保从 Solution Explorer（解决方案管理器）中选中的是 `player3` 项目（如果显示为粗体就是当前启动项目；若不是，右键 `player3` 选择“设为启动项目”）。
3. 选择菜单 **项目 -> 属性**，打开属性页对话框。
4. 从左侧选择 **配置属性 / 调试**。
5. 在右侧“命令参数”中填写你的项目路径和入口脚本：

```
-workdir $(ProjectDir)..\..\..\..\samples\2048
-file src\main.lua
-landscape
```

6. 确认“工作目录”为 `$(OutDir)`（默认值通常就是它，保证 exe 能找到同目录下的 `libcocos2d.dll` 等依赖库）。
7. 按 **F5** 即可在 C++ 层打断点调试。

参数说明：

- `-workdir`：你的 Lua 游戏项目根目录（里面有 `src` 和 `res`）。
- `-file`：入口 Lua 文件相对路径（默认 `src\main.lua`）。
- 第三个参数是指定启动时的屏幕尺寸/方向。如果是横屏，用 `-landscape`，如果是竖屏用 `-portrait`，也可以用 `-size 1280x720` 自定义宽高。

<figure>
<img src="res/visualstudio.png" alt="" />
</figure>

### 创建新项目后如何在 x64 下运行

使用 `quick\bin\create_project.bat` 创建的新项目，默认生成的是 `frameworks\runtime-src\proj.win32`（32 位工程）。

- **推荐方式（纯 Lua 开发）**：不需要修改或编译这些原生工程文件，直接用 x64 的 `player3.exe` 指定 `-workdir` 运行你的项目即可：

  ```
  player3.exe -workdir "D:\Projects\hello" -file "src\main.lua" -landscape
  ```

- **进阶方式（修改了 C++ 代码或需要独立 exe）**：复制引擎的 `quick\player\proj.x64` 工程作为模板，将 `AppDelegate.cpp` 和额外 C++ 源文件路径指向你的项目目录，并保留对引擎 `libluacocos2d.vcxproj` 的引用，即可编译出独立的 x64 游戏可执行文件。

~

**[THE END]**
