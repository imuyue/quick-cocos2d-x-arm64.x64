# 对 Lua 字节码进行加密

由于 luajit 不支持 64 位，本引擎默认使用 **lua 5.1.5** 版本，并提供将 lua 源码打包成通用字节码的工具 `luac`。为了增强安全性，quick 提供了字节码加密方案，配合 **XXTEA** 算法对脚本进行加密，防止对字节码的简单反编译。

> **重要说明**：本引擎**不内置任何默认或项目专用密钥**。引擎启动时默认不开启 XXTEA 解密，因此可以直接运行未加密的 `.lua` 源码。只有当你在代码中主动调用 `setXXTEAKeyAndSign` 设置自己的密钥后，引擎才会识别并解密对应的加密脚本。

### 一、使用 `compile_scripts` 配合自定义密钥加密（推荐）

推荐使用 `quick/bin` 目录下的 `compile_scripts.bat` 工具。它内置了 PHP 解释器，**不需要另外安装 PHP**，也不需要修改引擎的虚拟机源码，直接传入你自己的密钥即可打包。

在命令行窗口进入 `quick/bin` 目录运行：

```bat
cd quick\bin
compile_scripts.bat -h
```

常用参数：

- `-i`：源 Lua 文件所在目录。
- `-o`：输出文件路径（zip 模式）或输出目录（files 模式）。
- `-m`：编译打包模式：
  - `zip`（默认）：将所有 Lua 字节码打包进一个 ZIP 压缩包。
  - `files`：按原目录结构输出独立的编译文件（通常配合 `-e xxtea_chunk` 使用）。
  - `c`：打包为 C 源文件数组（需配合 `-e xxtea_chunk`）。
- `-e`：加密模式：
  - `xxtea_zip`：对整个 ZIP 文件使用 XXTEA 加密，并在文件开头写入签名头。
  - `xxtea_chunk`：对每个独立的字节码块使用 XXTEA 加密，并在每块开头写入签名头。
- `-ek`：加密密钥（XXTEA 固定使用 **16 字节**密钥，请使用 16 个字符）。
- `-es`：加密签名头（默认 `"XXTEA"`，必须与代码中设置的一致）。
- `-ex`：加密文件的扩展名（仅 `xxtea_chunk` 模式有效，默认 `"lua"`）。

#### 示例 1：逐文件加密（保留目录结构）

将 `D:\Projects\hello\src` 下的所有 `.lua` 编译并用你自己的密钥加密，输出到 `src_encrypted` 目录，扩展名仍为 `.lua`：

```bat
compile_scripts.bat -i "D:\Projects\hello\src" -o "D:\Projects\hello\src_encrypted" -m files -e xxtea_chunk -ek "1234567890abcdef" -es "XXTEA" -ex lua
```

执行后，目录下的每个文件（如 `main.lua`、`app\mod.lua`）都是带 `XXTEA` 文件头的加密字节码。

#### 示例 2：打包成单个加密 ZIP

```bat
compile_scripts.bat -i "D:\Projects\hello\src" -o "D:\Projects\hello\game.zip" -m zip -e xxtea_zip -ek "1234567890abcdef" -es "XXTEA"
```

这种模式下，压缩包内每个 Lua 模块以模块名（例如 `main`、`app.mod`）作为键写入 `package.preload`。

### 二、在引擎代码中启用解密

打包完成后，需要在加载脚本**之前**告诉引擎你的密钥和签名头。

#### 加载 `xxtea_chunk` 逐文件加密的目录

在 `AppDelegate.cpp` 的 `applicationDidFinishLaunching()` 中，找到 `lua_module_register(L);` 或 `engine->executeScriptFile(...)` 之前的位置，加入：

```cpp
LuaStack* stack = engine->getLuaStack();
stack->setXXTEAKeyAndSign("1234567890abcdef", strlen("1234567890abcdef"), "XXTEA", strlen("XXTEA"));
```

引擎的 Lua 加载器在读取到以 `XXTEA` 开头的文件时会自动解密；如果遇到不带 `XXTEA` 头的明文 `.lua` 文件，也会按普通脚本正常加载（两者可以共存）。

#### 加载 `xxtea_zip` 加密的 ZIP 包

调用 `setXXTEAKeyAndSign` 后，使用 `loadChunksFromZIP` 加载该压缩包，再通过 `require` 执行入口模块：

```cpp
LuaStack* stack = engine->getLuaStack();
stack->setXXTEAKeyAndSign("1234567890abcdef", strlen("1234567890abcdef"), "XXTEA", strlen("XXTEA"));
stack->loadChunksFromZIP("res/game.zip");
engine->executeString("require('main')");
```

### 三、密钥与使用注意事项

- **密钥长度**：底层 `external/xxtea/xxtea.cpp` 固定按 **16 字节**处理密钥。少于 16 字节会自动补 `\0`，多于 16 字节的部分会被直接忽略。因此请务必使用 **16 位 ASCII 字符串**。
- **密钥保密**：`setXXTEAKeyAndSign` 的密钥写在 C++ 二进制中，比放在 Lua 脚本里更难被直接搜到，但客户端加密本质上只能提高破解门槛，无法做到绝对防破解。请勿将真实商业项目的密钥硬编码在公开的仓库中。
- **资源文件不会被自动解密**：引擎只对通过 `LuaStack` 加载的 Lua 脚本/字节码执行上述 XXTEA 解密。**图片（PNG/JPG/PVR）、Plist、配置文件、音频不会被自动解密**。如果你需要对图片等资源加密，请在应用层自行调用 `cc.Crypto:decryptXXTEA` 或 C++ 解密接口处理。
- **字节码版本匹配**：`compile_scripts` 使用本仓库 `quick/bin/win32/luac.exe`（Lua 5.1.5）生成字节码，请勿混用 LuaJIT 或其他 Lua 版本生成的 `.luac` 文件。

**[THE END]**
