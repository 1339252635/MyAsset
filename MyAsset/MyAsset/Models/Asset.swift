import Foundation
import SwiftData

// 资产大类枚举
enum AssetCategory: String, CaseIterable, Codable {
    case liquid = "liquid"
    case financial = "financial"
    case fixed = "fixed"
    case receivable = "receivable"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .liquid: return "现金及等价物"
        case .financial: return "金融资产"
        case .fixed: return "固定资产"
        case .receivable: return "债权资产"
        case .other: return "其他资产"
        }
    }
    
    var icon: String {
        switch self {
        case .liquid: return "dollarsign.circle.fill"
        case .financial: return "chart.line.uptrend.xyaxis"
        case .fixed: return "house.fill"
        case .receivable: return "person.fill.badge.plus"
        case .other: return "ellipsis.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .liquid: return "00C853"
        case .financial: return "2979FF"
        case .fixed: return "FF6D00"
        case .receivable: return "AA00FF"
        case .other: return "78909C"
        }
    }
}

// 资产子类型
enum AssetSubCategory: String, CaseIterable, Codable {
    // 现金及等价物
    case cash = "cash"
    case demandDeposit = "demand_deposit"
    case moneyFund = "money_fund"
    case timeDeposit = "time_deposit"
    
    // 金融资产
    case stock = "stock"
    case fund = "fund"
    case bond = "bond"
    case wealthProduct = "wealth_product"
    case insurance = "insurance"
    case pension = "pension"
    case crypto = "crypto"
    
    // 固定资产
    case realEstate = "real_estate"
    case vehicle = "vehicle"
    case valuables = "valuables"
    case furniture = "furniture"
    
    // 债权资产
    case personalLoan = "personal_loan"
    case accountsReceivable = "accounts_receivable"
    case deposit = "deposit"
    
    // 其他资产
    case digitalAsset = "digital_asset"
    case intellectualProperty = "intellectual_property"
    case equity = "equity"
    case collection = "collection"
    
    var displayName: String {
        switch self {
        // 现金及等价物
        case .cash: return "现金"
        case .demandDeposit: return "活期存款"
        case .moneyFund: return "货币基金"
        case .timeDeposit: return "定期存款"
        
        // 金融资产
        case .stock: return "股票"
        case .fund: return "基金"
        case .bond: return "债券"
        case .wealthProduct: return "理财产品"
        case .insurance: return "保险"
        case .pension: return "养老金/公积金"
        case .crypto: return "虚拟货币"
        
        // 固定资产
        case .realEstate: return "房产"
        case .vehicle: return "车辆"
        case .valuables: return "贵重物品"
        case .furniture: return "家具家电"
        
        // 债权资产
        case .personalLoan: return "借款给他人"
        case .accountsReceivable: return "应收账款"
        case .deposit: return "押金/保证金"
        
        // 其他资产
        case .digitalAsset: return "数字资产"
        case .intellectualProperty: return "知识产权"
        case .equity: return "企业股权"
        case .collection: return "收藏品"
        }
    }
    
    var category: AssetCategory {
        switch self {
        case .cash, .demandDeposit, .moneyFund, .timeDeposit:
            return .liquid
        case .stock, .fund, .bond, .wealthProduct, .insurance, .pension, .crypto:
            return .financial
        case .realEstate, .vehicle, .valuables, .furniture:
            return .fixed
        case .personalLoan, .accountsReceivable, .deposit:
            return .receivable
        case .digitalAsset, .intellectualProperty, .equity, .collection:
            return .other
        }
    }
    
    static func subCategories(for category: AssetCategory) -> [AssetSubCategory] {
        return allCases.filter { $0.category == category }
    }
}

// 币种枚举
enum Currency: String, CaseIterable, Codable {
    case cny = "CNY"
    case usd = "USD"
    case hkd = "HKD"
    case eur = "EUR"
    case gbp = "GBP"
    case jpy = "JPY"
    
    var displayName: String {
        switch self {
        case .cny: return "人民币 (CNY)"
        case .usd: return "美元 (USD)"
        case .hkd: return "港币 (HKD)"
        case .eur: return "欧元 (EUR)"
        case .gbp: return "英镑 (GBP)"
        case .jpy: return "日元 (JPY)"
        }
    }
    
    var symbol: String {
        switch self {
        case .cny: return "¥"
        case .usd: return "$"
        case .hkd: return "HK$"
        case .eur: return "€"
        case .gbp: return "£"
        case .jpy: return "¥"
        }
    }
}

// 资产模型
@Model
class Asset {
    @Attribute(.unique) var id: UUID
    var name: String
    var categoryRaw: String
    var subCategoryRaw: String
    var currentValue: Double
    var currencyRaw: String
    var acquisitionCost: Double
    var acquisitionDate: Date
    var institution: String?
    var accountNumber: String?
    var remark: String?
    var createdAt: Date
    var updatedAt: Date
    
    // 金融资产特有字段
    var tickerSymbol: String?
    var shares: Double?
    var avgCostPerShare: Double?
    var nav: Double?
    var riskLevelRaw: String?
    
    // 固定资产特有字段
    var depreciationRate: Double?
    var location: String?
    var area: Double?
    var brand: String?
    var model: String?
    
    // 债权资产特有字段
    var debtorName: String?
    var dueDate: Date?
    var interestRate: Double?
    var repaymentStatusRaw: String?
    var amountRepaid: Double?
    
    var category: AssetCategory {
        get { AssetCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }
    
    var subCategory: AssetSubCategory {
        get { AssetSubCategory(rawValue: subCategoryRaw) ?? .cash }
        set { subCategoryRaw = newValue.rawValue }
    }
    
    var currency: Currency {
        get { Currency(rawValue: currencyRaw) ?? .cny }
        set { currencyRaw = newValue.rawValue }
    }
    
    init(
        id: UUID = UUID(),
        name: String,
        category: AssetCategory,
        subCategory: AssetSubCategory,
        currentValue: Double,
        currency: Currency = .cny,
        acquisitionCost: Double = 0,
        acquisitionDate: Date = Date(),
        institution: String? = nil,
        accountNumber: String? = nil,
        remark: String? = nil
    ) {
        self.id = id
        self.name = name
        self.categoryRaw = category.rawValue
        self.subCategoryRaw = subCategory.rawValue
        self.currentValue = currentValue
        self.currencyRaw = currency.rawValue
        self.acquisitionCost = acquisitionCost
        self.acquisitionDate = acquisitionDate
        self.institution = institution
        self.accountNumber = accountNumber
        self.remark = remark
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    // 计算收益
    var profit: Double {
        return currentValue - acquisitionCost
    }
    
    var profitPercentage: Double {
        guard acquisitionCost > 0 else { return 0 }
        return (profit / acquisitionCost) * 100
    }
    
    // 格式化金额显示
    func formattedValue() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = currency.symbol
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: currentValue)) ?? "\(currency.symbol)\(currentValue)"
    }
    
    func formattedProfit() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = currency.symbol
        formatter.maximumFractionDigits = 2
        let prefix = profit >= 0 ? "+" : ""
        return prefix + (formatter.string(from: NSNumber(value: profit)) ?? "\(profit)")
    }
}

// 资产统计
struct AssetStatistics {
    let totalValue: Double
    let totalCost: Double
    let totalProfit: Double
    let categoryBreakdown: [AssetCategory: Double]
    let currencyBreakdown: [Currency: Double]
    
    init(assets: [Asset]) {
        self.totalValue = assets.reduce(0) { $0 + $1.currentValue }
        self.totalCost = assets.reduce(0) { $0 + $1.acquisitionCost }
        self.totalProfit = totalValue - totalCost
        
        var categoryDict: [AssetCategory: Double] = [:]
        var currencyDict: [Currency: Double] = [:]
        
        for asset in assets {
            categoryDict[asset.category, default: 0] += asset.currentValue
            currencyDict[asset.currency, default: 0] += asset.currentValue
        }
        
        self.categoryBreakdown = categoryDict
        self.currencyBreakdown = currencyDict
    }
    
    func percentage(for category: AssetCategory) -> Double {
        guard totalValue > 0 else { return 0 }
        let value = categoryBreakdown[category] ?? 0
        return (value / totalValue) * 100
    }
}
