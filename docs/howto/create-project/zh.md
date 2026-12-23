# 创建工程

======

### 通过 `Player` 创建工程:

1. 运行编译好的 x64 `player3.exe`（位于 `quick/player/proj.x64/Release.x64/player3.exe`），进入欢迎界面后点击 `新建工程`。
2. 选择新工程的包名、存放目录和屏幕方向，点击 `Create Project`，会弹出一个命令窗口执行创建脚本。
3. 在弹出的窗口提示创建成功后，按回车关闭，再在 player 界面点击 `Open Project` 打开运行。

 ![](res/create_project.png)

### 通过命令窗口创建工程:

1. 打开命令窗口（CMD 或 PowerShell），确保环境变量 `QUICK_COCOS2DX_ROOT` 或 `QUICK_V3_ROOT` 已设置（运行过根目录的 `setup_win.bat` 并重开终端即可）。
2. 进到 `quick\bin` 目录。
3. 执行 `create_project.bat -p com.quick.quickTest` 创建一个包名为 `com.quick.quickTest` 的工程。
4. 更多参数可以运行 `create_project.bat -h` 查看。

`create_project.bat` 的常用参数:

- `-h`：显示帮助
- `-p`：包名（package name）
- `-o`：项目输出目录（默认为 `当前目录/包名最后一段`）
- `-r`：屏幕方向（`portrait` 竖屏为默认，`landscape` 为横屏）
- `-np`：不生成平台原生工程文件（只生成 `src` 和 `res`）
- `-op`：只在已有目录中生成工程文件
- `-f`：强制覆盖已存在的文件
- `-c`：从配置文件读取选项
- `-q`：静默模式
- `-t`：指定模板目录
- `-lt`：使用 lite 模板（不拷贝引擎源码到新工程，而是引用引擎目录）

### 创建后用 x64 player 运行

由于本引擎面向 64 位 Windows，创建完成后直接用 x64 的 `player3.exe` 加载你的 `src\main.lua` 运行即可，无需编译 32 位 `proj.win32` 工程：

```bat
cd quick\player\proj.x64\Release.x64
player3.exe -workdir "你的工程输出目录" -file "src\main.lua" -landscape
```

**注意**：`create_project.bat` 模板生成的原生工程默认是 `frameworks/runtime-src/proj.win32`（32 位 VS 工程）。纯 Lua 开发直接用上面的 `player3.exe` 运行即可；如果需要编译带自定义 C++ 代码的独立 x64 exe，请参考 [如何使用 proj.x64 工程](../use-project-win-x64/zh.md)。
