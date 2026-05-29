# ExploreOS

一个带有图形化界面的 x86 操作系统，包含像素级动画进度条和 "Hello World" 欢迎界面。

## 特性

- 💾 **引导加载器**：512 字节引导扇区加载后续内核到内存
- 🎨 **VGA 图形模式**：320×200 分辨率，256 色像素画面
- 📊 **像素进度条**：绿色块在灰色边框内逐格填充动画
- 👋 **Hello World**：启动完成后显示彩色欢迎信息
- 🖥️ **实机可运行**：可写入软盘或 USB 在真实硬件启动

## 文件结构

```
ExploreOS/
├── src/
│   ├── boot.asm        ; 512 字节引导加载器（加载内核）
│   └── kernel.asm      ; VGA 图形内核（进度条 + 文字）
├── boot.bin            ; 编译后的引导扇区
├── kernel.bin          ; 编译后的内核
├── exploreos.img       ; 1.44MB 软盘镜像（可直接运行）
├── nasm.exe            ; Windows 版 NASM 汇编器
├── build.sh            ; Linux/macOS/Git Bash 构建脚本
├── build.bat           ; Windows CMD 构建脚本
├── run.sh              ; Linux/macOS/Git Bash 运行脚本
├── run.bat             ; Windows CMD 运行脚本
├── Makefile            ; Make 构建文件
├── verify.py           ; 构建验证脚本
├── test.html           ; 浏览器测试页面（需本地服务器）
└── README.md           ; 本文件
```

## 快速开始

### 1. 构建系统

**Linux / macOS / Git Bash:**
```bash
bash build.sh
# 或
make
```

**Windows CMD:**
```cmd
build.bat
```

### 2. 运行系统

**使用 QEMU（推荐）:**
```bash
# Linux / macOS / Git Bash
bash run.sh

# Windows CMD
run.bat
```

**使用在线模拟器:**
1. 打开 https://copy.sh/v86/
2. 点击 "Floppy disk image"
3. 选择 `exploreos.img`
4. 点击 "Start"

**使用 VirtualBox / VMware:**
- 创建新虚拟机，类型选 "Other"
- 挂载 `exploreos.img` 作为软盘镜像
- 启动虚拟机

**在真实硬件上运行:**
```bash
# Linux/macOS: 写入 USB 设备（替换 sdX 为你的设备名）
dd if=exploreos.img of=/dev/sdX bs=4M status=progress

# Windows: 使用 Rufus (https://rufus.ie) 写入 USB
```

## 技术细节

- **架构**: x86 16-bit Real Mode
- **引导地址**: `0x7C00`
- **内核地址**: `0x7E00`
- **显示模式**: VGA Mode 13h (320×200, 256 colors)
- **显存地址**: `0xA000:0000`
- **汇编器**: [NASM](https://www.nasm.us)

## 许可证

本项目为学习演示用途，代码可自由使用。
