# MyAsset - 个人资产管理App 产品需求文档

## 1. 项目概述

### 1.1 产品背景
个人资产管理是现代人财务规划的重要组成部分。随着投资渠道的多样化和个人资产的复杂化，用户需要一个统一的平台来管理和追踪各类资产的价值变化。

### 1.2 产品定位
MyAsset是一款面向个人用户的资产管理工具，帮助用户记录、追踪和分析各类资产，提供清晰的资产分布视图和收益分析。

### 1.3 目标用户
- 有个人投资需求的上班族
- 需要管理多种资产类型的中产阶层
- 希望追踪资产收益的投资爱好者

## 2. 功能需求

### 2.1 核心功能

#### 2.1.1 资产管理
| 功能 | 描述 | 优先级 |
|------|------|--------|
| 添加资产 | 支持录入各类资产信息 | P0 |
| 编辑资产 | 修改资产价值和相关信息 | P0 |
| 删除资产 | 移除不再持有的资产 | P0 |
| 资产搜索 | 按名称、类型搜索资产 | P1 |
| 分类筛选 | 按资产类别筛选显示 | P1 |

#### 2.1.2 资产分类体系

**五大资产类别：**

1. **现金及等价物** (Liquid Assets)
   - 现金
   - 活期存款
   - 货币基金
   - 定期存款

2. **金融资产** (Financial Assets)
   - 股票
   - 基金
   - 债券
   - 理财产品
   - 保险
   - 养老金/公积金
   - 虚拟货币

3. **固定资产** (Fixed Assets)
   - 房产
   - 车辆
   - 贵重物品
   - 家具家电

4. **债权资产** (Receivables)
   - 借款给他人
   - 应收账款
   - 押金/保证金

5. **其他资产** (Other Assets)
   - 数字资产
   - 知识产权
   - 企业股权
   - 收藏品

#### 2.1.3 数据统计
| 功能 | 描述 | 优先级 |
|------|------|--------|
| 总资产计算 | 汇总所有资产价值 | P0 |
| 收益计算 | 计算累计收益和收益率 | P0 |
| 分类统计 | 按类别统计资产分布 | P1 |
| 图表展示 | 饼图、柱状图可视化 | P1 |

### 2.2 扩展功能（未来版本）
- 资产趋势追踪（时间轴）
- 负债管理
- 预算设定
- 数据导入导出
- 云同步

## 3. 界面设计

### 3.1 页面结构

```
├── Tab导航
│   ├── 资产页 (AssetListView)
│   │   ├── 总资产卡片
│   │   ├── 分类筛选
│   │   └── 资产列表
│   ├── 统计页 (AssetCategoryView)
│   │   ├── 总资产概览
│   │   └── 分类详情
│   └── 图表页 (ChartView)
│       ├── 饼图/柱状图切换
│       └── 图例说明
├── 资产详情页 (AssetDetailView)
│   ├── 资产信息展示
│   ├── 收益卡片
│   └── 操作按钮
└── 添加/编辑页 (AddAssetView)
    └── 表单录入
```

### 3.2 设计规范

**颜色体系：**
- 现金及等价物: #00C853 (绿色)
- 金融资产: #2979FF (蓝色)
- 固定资产: #FF6D00 (橙色)
- 债权资产: #AA00FF (紫色)
- 其他资产: #78909C (灰色)

**字体规范：**
- 大标题: 34pt Bold
- 标题: 20pt Bold
- 正文: 17pt Regular
- 辅助文字: 15pt/13pt Regular

## 4. 技术架构

### 4.1 技术栈
- **开发语言**: Swift 5.9+
- **UI框架**: SwiftUI
- **数据持久化**: SwiftData
- **最低系统版本**: iOS 17.0

### 4.2 数据模型

```swift
// 核心模型
Asset {
    id: UUID
    name: String
    category: AssetCategory
    subCategory: AssetSubCategory
    currentValue: Double
    currency: Currency
    acquisitionCost: Double
    acquisitionDate: Date
    institution: String?
    accountNumber: String?
    remark: String?
    createdAt: Date
    updatedAt: Date
    
    // 金融资产特有
    tickerSymbol: String?
    shares: Double?
    
    // 固定资产特有
    location: String?
    area: Double?
    brand: String?
    model: String?
    
    // 债权资产特有
    debtorName: String?
    dueDate: Date?
    interestRate: Double?
}
```

### 4.3 项目结构
```
MyAsset/
├── Models/
│   └── Asset.swift
├── ViewModels/
│   └── AssetStore.swift
├── Views/
│   ├── AssetListView.swift
│   ├── AddAssetView.swift
│   ├── AssetDetailView.swift
│   ├── AssetCategoryView.swift
│   └── ChartView.swift
├── MyAssetApp.swift
└── ContentView.swift
```

## 5. 非功能需求

### 5.1 性能要求
- 页面加载时间 < 1秒
- 数据操作响应时间 < 0.5秒
- 支持1000+条资产记录流畅运行

### 5.2 安全要求
- 账号信息脱敏显示
- 本地数据加密存储
- 支持Face ID/Touch ID（未来版本）

### 5.3 可用性要求
- 支持深色模式
- 支持动态字体
- 支持VoiceOver

## 6. 发布计划

### 6.1 版本规划

**V1.0.0** (当前版本)
- 基础CRUD功能
- 5大类26子类资产支持
- 数据统计和图表
- SwiftData本地存储

**V1.1.0** (计划)
- 资产趋势图
- 数据导入导出
- 多币种汇率转换

**V2.0.0** (计划)
- 云同步功能
- 负债管理
- 预算和储蓄目标

### 6.2 发布渠道
- App Store

## 7. 附录

### 7.1 术语表
| 术语 | 说明 |
|------|------|
| 净资产 | 总资产减去总负债 |
| 收益率 | (当前价值-成本)/成本 × 100% |
| 资产配置 | 各类资产占总资产的比例 |

### 7.2 参考资源
- [Apple Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui)
- [SwiftData Documentation](https://developer.apple.com/documentation/swiftdata)

---

**文档版本**: 1.0.0  
**更新日期**: 2026-03-01  
**作者**: AI Assistant
