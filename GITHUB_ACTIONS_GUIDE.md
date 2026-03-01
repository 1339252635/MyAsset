# GitHub Actions 调试指南

## 概述

GitHub Actions 是 GitHub 提供的 CI/CD 服务，可以在云端自动构建、测试你的 iOS 项目。对于 Windows 用户来说，这是**免费且最方便**的调试方式。

---

## 工作流程

### 1. 代码修改 → 2. 推送到 GitHub → 3. 自动触发构建 → 4. 查看结果

---

## 第一步：查看构建状态

### 方法 1：网页查看（推荐）

1. 打开浏览器访问：
   ```
   https://github.com/1339252635/MyAsset/actions
   ```

2. 你会看到：
   - 所有工作流运行记录
   - 每次提交对应的构建状态
   - ✅ 绿色 = 成功
   - ❌ 红色 = 失败
   - 🟡 黄色 = 进行中

### 方法 2：GitHub App

下载 GitHub App（iOS/Android），随时查看构建状态。

---

## 第二步：理解工作流配置

当前配置的文件：`.github/workflows/ios.yml`

```yaml
name: iOS Build & Test

# 触发条件
on:
  push:                    # 推送代码时触发
    branches: [ master ]
  pull_request:            # 提交PR时触发
    branches: [ master ]

jobs:
  build:                   # 构建任务
    runs-on: macos-latest  # 在macOS上运行
    steps:
      - uses: actions/checkout@v4    # 检出代码
      - name: Build Project           # 构建项目
        run: xcodebuild ...
      - name: Run Tests               # 运行测试
        run: xcodebuild test ...
```

---

## 第三步：触发构建

### 方式 1：推送代码（自动触发）

```bash
# 修改代码后
git add .
git commit -m "修复某个bug"
git push origin master

# 推送后会自动触发构建
```

### 方式 2：手动触发（需要修改配置）

修改 `.github/workflows/ios.yml`，添加 `workflow_dispatch`：

```yaml
on:
  push:
    branches: [ master ]
  pull_request:
    branches: [ master ]
  workflow_dispatch:    # 允许手动触发
```

然后在网页上点击 "Run workflow" 按钮。

---

## 第四步：查看详细日志

### 查看构建日志

1. 进入 Actions 页面
2. 点击某次运行记录
3. 点击左侧的 job 名称（如 "Build and Test"）
4. 展开每个步骤查看详细输出

### 关键日志位置

| 步骤 | 查看内容 |
|------|----------|
| Select Xcode Version | Xcode版本信息 |
| Build Project | 编译输出、错误信息 |
| Run Tests | 测试结果 |
| Run Static Analysis | 静态分析警告 |

---

## 第五步：常见错误排查

### 错误 1：编译失败

**症状：** Build Project 步骤显示红色 ❌

**排查方法：**
1. 点击失败的步骤
2. 查看错误信息（通常在最后几行）
3. 搜索 "error:" 关键字

**常见原因：**
- Swift语法错误
- 缺少文件
- 依赖问题

**示例错误：**
```
error: cannot find 'Asset' in scope
→ 表示找不到Asset类，可能是文件未添加到编译目标
```

### 错误 2：Scheme 不存在

**症状：**
```
xcodebuild: error: The scheme 'MyAsset' is not present
```

**解决：**
1. 在 Xcode 中打开项目
2. Product → Scheme → Manage Schemes
3. 确保 scheme 是 shared（勾选 Shared 列）
4. 提交 `.xcscheme` 文件到 git

### 错误 3：签名问题

**症状：**
```
error: No signing certificate "iOS Development" found
```

**解决：**
已在配置中禁用签名：
```yaml
CODE_SIGN_IDENTITY=""
CODE_SIGNING_REQUIRED=NO
```

### 错误 4：模拟器不存在

**症状：**
```
error: Unable to find a destination matching the provided destination specifier
```

**解决：**
使用通用配置：
```yaml
-destination 'platform=iOS Simulator,name=iPhone 15'
```

---

## 第六步：添加调试输出

### 在构建中添加自定义日志

修改 `.github/workflows/ios.yml`：

```yaml
- name: Debug Info
  run: |
    echo "当前目录: $(pwd)"
    echo "文件列表:"
    ls -la
    echo "Xcode版本:"
    xcodebuild -version
    echo "Swift版本:"
    swift --version

- name: Check Project Structure
  run: |
    cd MyAsset
    echo "项目文件:"
    find . -name "*.swift" | head -20
    echo "Scheme列表:"
    xcodebuild -list
```

### 添加构建产物上传

```yaml
- name: Upload Build Products
  if: success()
  uses: actions/upload-artifact@v3
  with:
    name: MyAsset-Build
    path: |
      ~/Library/Developer/Xcode/DerivedData/*/Build/Products/
    retention-days: 5
```

---

## 第七步：本地预检查（Windows可做）

虽然不能编译，但可以检查：

### 1. 检查 Swift 语法

```bash
# 安装 Swift for Windows（可选）
# 然后运行：
swiftc -parse MyAsset/MyAsset/Models/Asset.swift
```

### 2. 检查项目结构

```bash
# 确保所有文件都在正确位置
ls -la MyAsset/MyAsset/
ls -la MyAsset/MyAsset.xcodeproj/
```

### 3. 验证 GitHub Actions 配置

```bash
# 安装 act 工具（需要 Docker）
choco install act-cli

# 本地运行工作流（有限支持）
act -j build
```

---

## 第八步：高级调试技巧

### 启用详细日志

```yaml
- name: Build with Verbose Output
  run: |
    cd MyAsset
    xcodebuild clean build \
      -project MyAsset.xcodeproj \
      -scheme MyAsset \
      -destination 'platform=iOS Simulator,name=iPhone 15' \
      -verbose \
      2>&1 | tee build.log
```

### 失败后保留 SSH 访问（高级）

```yaml
- name: Setup tmate session
  if: failure()
  uses: mxschmitt/action-tmate@v3
  timeout-minutes: 15
```

构建失败后会启动一个 SSH 会话，你可以通过 SSH 连接到运行器进行调试。

---

## 第九步：优化构建速度

### 使用缓存

```yaml
- name: Cache Derived Data
  uses: actions/cache@v3
  with:
    path: ~/Library/Developer/Xcode/DerivedData
    key: ${{ runner.os }}-derived-data-${{ hashFiles('**/project.pbxproj') }}
    restore-keys: |
      ${{ runner.os }}-derived-data-
```

---

## 第十步：邮件/通知配置

### 构建失败时发送邮件

在仓库设置中：
1. Settings → Notifications
2. 配置邮件通知
3. 选择 "Actions" 通知

### 使用 Slack 通知

```yaml
- name: Notify Slack
  if: always()
  uses: 8398a7/action-slack@v3
  with:
    status: ${{ job.status }}
    channel: '#ios-builds'
  env:
    SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK }}
```

---

## 快速参考：完整调试流程

```
1. 在 Windows 上修改代码
   ↓
2. 提交并推送
   git add . && git commit -m "fix" && git push
   ↓
3. 打开 https://github.com/1339252635/MyAsset/actions
   ↓
4. 等待构建完成（约5-10分钟）
   ↓
5. 查看结果
   - ✅ 成功：代码没问题
   - ❌ 失败：点击查看错误日志
   ↓
6. 修复错误，重复步骤1-5
```

---

## 常见问题 FAQ

**Q: 构建需要多长时间？**
A: 首次构建约10-15分钟，后续有缓存约5-8分钟。

**Q: 免费额度够用吗？**
A: 免费账户每月2000分钟，足够个人项目使用。

**Q: 可以下载编译好的APP吗？**
A: 可以配置上传构建产物，但只能在模拟器运行，真机需要签名。

**Q: 如何测试特定功能？**
A: 可以添加单元测试，在 Actions 中自动运行。

**Q: 构建失败如何快速定位问题？**
A: 查看日志中第一个 error: 开头的行，通常就是根本原因。

---

## 下一步

1. 访问 https://github.com/1339252635/MyAsset/actions 查看当前构建状态
2. 尝试推送一个小修改，观察构建过程
3. 根据本指南排查可能出现的问题

需要我帮你配置更高级的调试功能吗？
