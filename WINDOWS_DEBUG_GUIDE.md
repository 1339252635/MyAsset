# Windows 上调试 iOS 项目的方案

由于 Xcode 只能在 macOS 上运行，Windows 用户需要采用以下替代方案来开发/调试 iOS 应用。

---

## 方案一：使用虚拟机运行 macOS（推荐）

### 1.1 VMware / VirtualBox 安装 macOS

**准备工作：**
- 下载 macOS ISO 镜像（需自行获取）
- 安装 VMware Workstation Pro 或 VirtualBox
- 至少 8GB 内存，建议 16GB
- 100GB+ 可用磁盘空间

**VMware 安装步骤：**
1. 创建新的虚拟机
2. 选择 macOS 类型（可能需要 unlocker 补丁）
3. 分配 4核 CPU + 8GB 内存
4. 加载 macOS ISO 镜像
5. 安装完成后安装 VMware Tools

**注意事项：**
- 需要修改虚拟机配置文件添加 `smc.version = "0"`
- 性能比物理机差，但足以运行 Xcode
- 可能违反 Apple 的 EULA

---

## 方案二：使用在线 Mac 服务

### 2.1 MacStadium（推荐）
- 提供云端的 Mac Mini/Mac Pro
- 通过 VNC/远程桌面连接
- 价格：约 $99/月起
- 网址：https://www.macstadium.com

### 2.2 AWS EC2 Mac 实例
- Amazon 官方提供的 macOS 云主机
- 按需付费
- 需要 AWS 账号
- 网址：https://aws.amazon.com/ec2/instance-types/mac/

### 2.3 GitHub Actions / GitHub Codespaces
- 使用 GitHub Actions 进行 CI/CD 构建
- 可以在 Actions 中运行 Xcode 构建
- 免费额度：2000 分钟/月

**GitHub Actions 示例配置：**

创建 `.github/workflows/ios.yml`：

```yaml
name: iOS Build

on:
  push:
    branches: [ master ]
  pull_request:
    branches: [ master ]

jobs:
  build:
    runs-on: macos-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Select Xcode
      run: sudo xcode-select -s /Applications/Xcode_15.0.app
    
    - name: Build
      run: |
        cd MyAsset
        xcodebuild clean build \
          -project MyAsset.xcodeproj \
          -scheme MyAsset \
          -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
    
    - name: Test
      run: |
        cd MyAsset
        xcodebuild test \
          -project MyAsset.xcodeproj \
          -scheme MyAsset \
          -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

---

## 方案三：使用跨平台框架重写

### 3.1 React Native
使用 JavaScript/TypeScript 重写，支持 iOS 和 Android

**优点：**
- 一套代码多端运行
- Windows 上可直接开发调试
- 热更新支持

**缺点：**
- 需要重写整个项目
- 性能不如原生

### 3.2 Flutter
Google 的跨平台框架

**优点：**
- 性能好，接近原生
- Windows 上可开发调试
- 丰富的组件库

**缺点：**
- 需要学习 Dart 语言
- 需要重写项目

### 3.3 .NET MAUI
微软的跨平台框架

**优点：**
- 使用 C# 开发
- Visual Studio 支持
- 共享代码多

---

## 方案四：使用替代 IDE 和工具链

### 4.1 Visual Studio Code + Swift 扩展

**安装扩展：**
1. `swift-lang.swift-vscode` - Swift 语言支持
2. `sswg.swift-lang` - Swift 工具链
3. `vadimcn.vscode-lldb` - 调试器

**配置 Swift 工具链：**
1. 下载 Swift for Windows：https://swift.org/download/
2. 安装并添加到 PATH
3. 在 VS Code 中配置 Swift 路径

**局限性：**
- 无法编译 iOS 应用（需要 Xcode）
- 只能编写和检查 Swift 代码
- 无法使用 SwiftUI 预览

### 4.2 JetBrains AppCode
- JetBrains 的 iOS/macOS IDE
- 功能强大，但同样需要 macOS
- 无法在 Windows 上运行

---

## 方案五：使用远程开发

### 5.1 VS Code Remote - SSH

**步骤：**
1. 租用一台 Mac 服务器（如 MacStadium）
2. 在 Mac 上配置 SSH
3. 在 Windows VS Code 中使用 Remote-SSH 连接
4. 在远程 Mac 上安装 VS Code Server
5. 像在本地一样开发

**配置：**
```json
// .vscode/settings.json
{
  "remote.SSH.remotePlatform": {
    "my-mac-server": "macOS"
  }
}
```

### 5.2 RustDesk / TeamViewer 远程桌面
- 连接到远程 Mac
- 直接使用 Xcode
- 延迟较高，但功能完整

---

## 方案六：代码审查和静态分析

### 6.1 使用 VS Code 进行代码审查

**安装扩展：**
- Swift 语法高亮
- GitLens - 代码历史
- Code Spell Checker

**功能：**
- 代码阅读和编辑
- Git 版本控制
- 代码格式化

### 6.2 SwiftLint
代码风格检查工具

**安装：**
```bash
# 在 macOS 上安装
brew install swiftlint
```

**配置 `.swiftlint.yml`：**
```yaml
disabled_rules:
  - trailing_whitespace
  - line_length

included:
  - MyAsset

excluded:
  - Pods
```

---

## 推荐方案对比

| 方案 | 成本 | 难度 | 性能 | 合法性 | 推荐度 |
|------|------|------|------|--------|--------|
| 虚拟机 | 低 | 中 | 中 | 灰色 | ⭐⭐⭐ |
| 云服务 | 高 | 低 | 高 | ✅ | ⭐⭐⭐⭐ |
| GitHub Actions | 免费 | 低 | 中 | ✅ | ⭐⭐⭐⭐⭐ |
| 跨平台重写 | 高 | 高 | 中 | ✅ | ⭐⭐ |
| 远程开发 | 中 | 中 | 中 | ✅ | ⭐⭐⭐⭐ |

---

## 快速开始：GitHub Actions 方案

### 步骤 1：创建工作流文件

```bash
mkdir -p .github/workflows
```

### 步骤 2：创建配置文件

已在项目中创建 `.github/workflows/ios.yml`

### 步骤 3：推送到 GitHub

```bash
git add .github/workflows/ios.yml
git commit -m "Add GitHub Actions CI/CD"
git push
```

### 步骤 4：查看构建结果

1. 打开 GitHub 仓库页面
2. 点击 "Actions" 标签
3. 查看构建状态和日志

---

## 使用 Docker 进行 Swift 开发（有限支持）

### 安装 Docker Desktop for Windows

### 拉取 Swift 镜像

```bash
docker pull swift:5.9
```

### 运行容器

```bash
docker run -it \
  -v "$(pwd):/app" \
  -w /app \
  swift:5.9 \
  bash
```

### 在容器中编译（仅限纯 Swift 代码）

```bash
cd MyAsset/MyAsset
cd Models
swiftc Asset.swift
```

**注意：** Docker 中的 Swift 无法编译 iOS 应用，只能编译命令行工具

---

## 总结

### 最佳选择

1. **短期方案**：使用 GitHub Actions 进行 CI/CD 构建
2. **中期方案**：租用云端 Mac（MacStadium/AWS）
3. **长期方案**：购买 Mac Mini 或使用虚拟机

### 当前 Windows 环境可做的

✅ **可以做的：**
- 阅读和编辑 Swift 代码
- 修改项目配置
- 提交代码到 GitHub
- 使用 GitHub Actions 自动构建
- 编写文档和测试用例

❌ **不能做的：**
- 编译 iOS 应用
- 运行 iOS 模拟器
- 使用 SwiftUI 预览
- 使用 Xcode 调试工具

---

## 下一步建议

1. **立即**：配置 GitHub Actions 实现自动构建
2. **近期**：租用云端 Mac 进行开发和测试
3. **长期**：考虑购买 Mac Mini 或 MacBook

如需帮助配置任何一种方案，请告诉我！
