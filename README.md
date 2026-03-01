# MyAsset - 个人资产管理App

<p align="center">
  <img src="https://img.shields.io/badge/platform-iOS-blue.svg" alt="Platform">
  <img src="https://img.shields.io/badge/language-Swift-orange.svg" alt="Language">
  <img src="https://img.shields.io/badge/version-1.0.0-green.svg" alt="Version">
  <img src="https://img.shields.io/badge/license-MIT-yellow.svg" alt="License">
</p>

<p align="center">
  <b>一款简洁优雅的个人资产管理工具</b>
</p>

## 功能特性

### 核心功能
- 资产管理：支持添加、编辑、删除各类资产
- 智能分类：5大类26子类资产类型全覆盖
- 收益追踪：自动计算累计收益和收益率
- 数据可视化：饼图、柱状图展示资产配置
- 本地存储：使用SwiftData持久化数据

### 支持的资产类型

| 类别 | 子类型 |
|------|--------|
| 现金及等价物 | 现金、活期存款、货币基金、定期存款 |
| 金融资产 | 股票、基金、债券、理财产品、保险、养老金、虚拟货币 |
| 固定资产 | 房产、车辆、贵重物品、家具家电 |
| 债权资产 | 借款给他人、应收账款、押金/保证金 |
| 其他资产 | 数字资产、知识产权、企业股权、收藏品 |

## 截图预览

### 资产列表页
- 总资产概览卡片
- 分类筛选标签
- 资产列表展示

### 统计页
- 分类占比统计
- 进度条可视化

### 图表页
- 饼图/柱状图切换
- 资产配置一目了然

## 技术栈

- **开发语言**: Swift 5.9+
- **UI框架**: SwiftUI
- **数据持久化**: SwiftData
- **最低系统版本**: iOS 17.0
- **开发工具**: Xcode 15.0+

## 项目结构

```
MyAsset/
├── MyAsset/
│   ├── Models/
│   │   └── Asset.swift              # 数据模型
│   ├── ViewModels/
│   │   └── AssetStore.swift         # 数据管理
│   ├── Views/
│   │   ├── AssetListView.swift      # 资产列表
│   │   ├── AddAssetView.swift       # 添加资产
│   │   ├── AssetDetailView.swift    # 资产详情
│   │   ├── AssetCategoryView.swift  # 分类统计
│   │   └── ChartView.swift          # 图表分析
│   ├── MyAssetApp.swift             # 应用入口
│   └── ContentView.swift            # 主视图
└── MyAsset.xcodeproj/               # Xcode项目
```

## 快速开始

### 环境要求
- macOS 14.0+
- Xcode 15.0+
- iOS 17.0+ (运行设备)

### 安装步骤

1. 克隆仓库
```bash
git clone https://github.com/1339252635/MyAsset.git
cd MyAsset
```

2. 使用Xcode打开项目
```bash
open MyAsset.xcodeproj
```

3. 选择目标设备（模拟器或真机），按 `Cmd+R` 运行

## 使用指南

### 添加资产
1. 点击右上角 `+` 按钮
2. 填写资产名称、选择类型
3. 输入当前价值和购置成本
4. 点击保存

### 查看详情
1. 点击列表中的资产项
2. 查看详细信息和收益情况
3. 支持编辑和删除操作

### 查看统计
1. 切换到「统计」标签页
2. 查看各类资产占比
3. 切换到「图表」页查看可视化图表

## 数据模型

### Asset 核心属性
```swift
@Model
class Asset {
    var id: UUID
    var name: String                    // 资产名称
    var category: AssetCategory         // 资产大类
    var subCategory: AssetSubCategory   // 资产子类
    var currentValue: Double            // 当前价值
    var currency: Currency              // 币种
    var acquisitionCost: Double         // 购置成本
    var acquisitionDate: Date           // 购置日期
    var institution: String?            // 机构/平台
    var accountNumber: String?          // 账号
    var remark: String?                 // 备注
}
```

## 版本规划

### V1.0.0 (当前版本)
- 基础CRUD功能
- 5大类26子类资产支持
- 数据统计和图表
- SwiftData本地存储

### V1.1.0 (计划中)
- 资产趋势图
- 数据导入导出
- 多币种汇率转换

### V2.0.0 (计划中)
- 云同步功能
- 负债管理
- 预算和储蓄目标

## 贡献指南

欢迎提交Issue和Pull Request！

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 创建 Pull Request

## 开源协议

本项目基于 [MIT](LICENSE) 协议开源。

## 致谢

- [Apple SwiftUI](https://developer.apple.com/documentation/swiftui)
- [Apple SwiftData](https://developer.apple.com/documentation/swiftdata)

## 联系方式

- GitHub: [@1339252635](https://github.com/1339252635)
- 邮箱: [your-email@example.com]

---

<p align="center">
  Made with ❤️ by AI Assistant
</p>
