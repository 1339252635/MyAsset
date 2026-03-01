# MyAsset iOS 项目调试指南

## 环境要求

### 必需环境
- **macOS 14.0+** (必需，Xcode只能在macOS上运行)
- **Xcode 15.0+**
- **iOS 17.0+** (模拟器或真机)

### 推荐配置
- MacBook Pro/Air (M1/M2/M3 芯片或Intel)
- 16GB+ 内存
- 50GB+ 可用存储空间

---

## 调试步骤

### 1. 在macOS上克隆项目

```bash
git clone https://github.com/1339252635/MyAsset.git
cd MyAsset
```

### 2. 使用Xcode打开项目

**方式一：命令行**
```bash
open MyAsset/MyAsset.xcodeproj
```

**方式二：图形界面**
1. 打开 Xcode
2. 选择 `File` → `Open`
3. 选择 `MyAsset.xcodeproj` 文件

### 3. 选择运行目标

**使用模拟器（推荐调试）：**
1. 点击 Xcode 顶部工具栏的设备选择器
2. 选择 iPhone 15 Pro 或其他模拟器

**使用真机：**
1. 使用数据线连接 iPhone
2. 在设备选择器中选择你的 iPhone
3. 确保 iPhone 已开启开发者模式

### 4. 编译和运行

**快捷键：**
- `Cmd + R` - 编译并运行
- `Cmd + B` - 仅编译
- `Cmd + .` - 停止运行

**菜单操作：**
- `Product` → `Run` (运行)
- `Product` → `Build` (编译)
- `Product` → `Stop` (停止)

---

## 常见调试技巧

### 1. 断点调试 (Breakpoints)

**添加断点：**
1. 在代码行号左侧单击，出现蓝色箭头
2. 运行程序，执行到断点会自动暂停

**断点类型：**
- **普通断点**：单击添加
- **条件断点**：右键断点 → `Edit Breakpoint` → 设置条件
- **异常断点**：`Debug` → `Breakpoints` → `Create Exception Breakpoint`

**调试快捷键：**
- `F6` / `Cmd + Shift + O` - 单步跳过 (Step Over)
- `F7` / `Cmd + Shift + I` - 单步进入 (Step Into)
- `F8` / `Cmd + Shift + T` - 单步跳出 (Step Out)
- `Cmd + Shift + Y` - 显示/隐藏调试区域

### 2. 打印调试 (Print)

在代码中使用 `print()` 输出调试信息：

```swift
// 在 AssetStore.swift 中添加调试打印
func fetchAssets() {
    print("开始获取资产数据...")
    guard let modelContext = modelContext else { 
        print("错误: modelContext 为 nil")
        return 
    }
    
    do {
        assets = try modelContext.fetch(descriptor)
        print("成功获取 \(assets.count) 条资产记录")
        for asset in assets {
            print("- \(asset.name): \(asset.currentValue)")
        }
    } catch {
        print("获取资产失败: \(error)")
    }
}
```

### 3. 使用 LLDB 调试器

在调试控制台输入命令：

```lldb
// 打印变量值
po asset.name
po asset.currentValue

// 打印对象
po asset

// 修改变量值
expr asset.currentValue = 99999

// 调用方法
po asset.formattedValue()

// 查看视图层级
po [[[UIApplication sharedApplication] keyWindow] recursiveDescription]
```

### 4. SwiftUI 预览调试

在 SwiftUI 视图中使用预览：

```swift
// AssetListView.swift 底部已有预览代码
#Preview {
    NavigationStack {
        AssetListView(assetStore: AssetStore())
    }
}
```

**预览功能：**
- 实时预览 UI 变化
- 支持不同设备尺寸
- 支持深色模式预览

**操作：**
1. 打开 SwiftUI 文件
2. 点击编辑器右上角的 `Resume` 按钮
3. 或使用 `Cmd + Option + P` 刷新预览

### 5. 视图调试 (View Debugger)

**查看视图层级：**
1. 运行应用
2. 点击调试工具栏的 `Debug View Hierarchy` 按钮
3. 在 3D 视图中查看视图层级关系

**检查视图属性：**
- 选中视图查看 frame、background 等属性
- 检查约束问题

---

## 常见问题排查

### 问题1：编译错误 "Cannot find 'X' in scope"

**原因：** 缺少导入或文件未添加到编译目标

**解决：**
1. 检查是否添加 `import SwiftData`
2. 确认文件在 `project.pbxproj` 的编译列表中
3. 清理构建缓存：`Cmd + Shift + K`

### 问题2：SwiftData 模型迁移错误

**原因：** 数据模型发生变化，需要迁移

**解决：**
```swift
// MyAssetApp.swift 中修改配置
let modelConfiguration = ModelConfiguration(
    schema: schema,
    isStoredInMemoryOnly: true  // 临时改为内存存储测试
)
```

或在模拟器中删除应用重新安装

### 问题3：预览崩溃

**解决：**
1. 检查预览代码中的数据是否为 nil
2. 使用可选绑定：
```swift
#Preview {
    let asset = Asset(
        name: "测试",
        category: .liquid,
        subCategory: .cash,
        currentValue: 1000
    )
    return AssetDetailView(asset: asset, assetStore: AssetStore())
}
```

### 问题4：运行时崩溃 "Thread 1: Fatal error"

**排查步骤：**
1. 查看崩溃堆栈信息
2. 检查是否有强制解包 (!) 导致的 nil 值
3. 检查数组越界访问
4. 使用 `guard let` 或 `if let` 安全解包

---

## 性能调试

### 1. 使用 Instruments

**工具类型：**
- **Time Profiler**：分析 CPU 使用情况
- **Allocations**：检测内存泄漏
- **Core Data**：分析 SwiftData 性能

**操作：**
1. `Cmd + I` 打开 Instruments
2. 选择工具模板
3. 运行应用并分析

### 2. SwiftUI 性能优化

**避免不必要的刷新：**
```swift
// 使用 @State 管理局部状态
@State private var searchText = ""

// 使用 @Observable 管理数据模型
@Observable
class AssetStore {
    // 数据变化时自动刷新视图
}
```

**使用 List 替代 ScrollView + ForEach：**
```swift
// 更好的性能
List(assets) { asset in
    AssetRowView(asset: asset)
}
```

---

## 单元测试

### 创建测试文件

1. `Cmd + N` 新建文件
2. 选择 `Unit Test Case Class`
3. 命名为 `AssetTests`

### 编写测试

```swift
import XCTest
@testable import MyAsset

final class AssetTests: XCTestCase {
    
    func testAssetCreation() {
        let asset = Asset(
            name: "测试资产",
            category: .liquid,
            subCategory: .cash,
            currentValue: 1000,
            acquisitionCost: 800
        )
        
        XCTAssertEqual(asset.name, "测试资产")
        XCTAssertEqual(asset.currentValue, 1000)
        XCTAssertEqual(asset.profit, 200)
        XCTAssertEqual(asset.profitPercentage, 25.0)
    }
    
    func testProfitCalculation() {
        let asset = Asset(
            name: "亏损资产",
            category: .financial,
            subCategory: .stock,
            currentValue: 800,
            acquisitionCost: 1000
        )
        
        XCTAssertEqual(asset.profit, -200)
        XCTAssertEqual(asset.profitPercentage, -20.0)
    }
}
```

### 运行测试

- `Cmd + U` - 运行所有测试
- 点击测试方法旁边的菱形图标运行单个测试

---

## 调试快捷键汇总

| 快捷键 | 功能 |
|--------|------|
| `Cmd + R` | 运行 |
| `Cmd + B` | 编译 |
| `Cmd + .` | 停止 |
| `Cmd + Shift + K` | 清理 |
| `Cmd + Shift + Y` | 显示/隐藏调试区 |
| `F6` | 单步跳过 |
| `F7` | 单步进入 |
| `F8` | 单步跳出 |
| `Cmd + \` | 添加/删除断点 |
| `Cmd + I` | Instruments |
| `Cmd + U` | 运行测试 |

---

## 获取帮助

### 查看日志
```swift
// 在控制台查看系统日志
Console.app (macOS)
```

### 文档资源
- [SwiftUI 官方文档](https://developer.apple.com/documentation/swiftui)
- [SwiftData 官方文档](https://developer.apple.com/documentation/swiftdata)
- [Xcode 调试指南](https://developer.apple.com/documentation/xcode/debugging)

### 社区支持
- Stack Overflow (tag: swiftui, swiftdata)
- Apple Developer Forums
- GitHub Issues

---

**提示：** 由于项目使用 SwiftData，建议在真机或较新的模拟器上测试，确保 iOS 17.0+ 兼容性。
