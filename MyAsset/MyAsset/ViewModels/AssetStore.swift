import Foundation
import SwiftData
import SwiftUI

@Observable
class AssetStore {
    private var modelContext: ModelContext?
    var assets: [Asset] = []
    var statistics: AssetStatistics?
    
    var totalValue: Double {
        assets.reduce(0) { $0 + $1.currentValue }
    }
    
    var totalCost: Double {
        assets.reduce(0) { $0 + $1.acquisitionCost }
    }
    
    var totalProfit: Double {
        totalValue - totalCost
    }
    
    func setup(modelContext: ModelContext) {
        self.modelContext = modelContext
        fetchAssets()
    }
    
    func fetchAssets() {
        guard let modelContext = modelContext else { return }
        
        let descriptor = FetchDescriptor<Asset>(
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        
        do {
            assets = try modelContext.fetch(descriptor)
            statistics = AssetStatistics(assets: assets)
        } catch {
            print("获取资产失败: \(error)")
        }
    }
    
    func addAsset(_ asset: Asset) {
        guard let modelContext = modelContext else { return }
        modelContext.insert(asset)
        save()
        fetchAssets()
    }
    
    func updateAsset(_ asset: Asset) {
        asset.updatedAt = Date()
        save()
        fetchAssets()
    }
    
    func deleteAsset(_ asset: Asset) {
        guard let modelContext = modelContext else { return }
        modelContext.delete(asset)
        save()
        fetchAssets()
    }
    
    func deleteAssets(at offsets: IndexSet) {
        for index in offsets {
            let asset = assets[index]
            deleteAsset(asset)
        }
    }
    
    private func save() {
        guard let modelContext = modelContext else { return }
        do {
            try modelContext.save()
        } catch {
            print("保存失败: \(error)")
        }
    }
    
    // 按分类获取资产
    func assets(for category: AssetCategory) -> [Asset] {
        assets.filter { $0.category == category }
    }
    
    // 搜索资产
    func searchAssets(query: String) -> [Asset] {
        guard !query.isEmpty else { return assets }
        return assets.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            ($0.institution?.localizedCaseInsensitiveContains(query) ?? false) ||
            $0.subCategory.displayName.localizedCaseInsensitiveContains(query)
        }
    }
    
    // 生成示例数据
    func generateSampleData() {
        let sampleAssets = [
            Asset(
                name: "招商银行活期",
                category: .liquid,
                subCategory: .demandDeposit,
                currentValue: 50000,
                currency: .cny,
                acquisitionCost: 50000,
                institution: "招商银行"
            ),
            Asset(
                name: "余额宝",
                category: .liquid,
                subCategory: .moneyFund,
                currentValue: 30000,
                currency: .cny,
                acquisitionCost: 28000,
                institution: "支付宝"
            ),
            Asset(
                name: "贵州茅台",
                category: .financial,
                subCategory: .stock,
                currentValue: 150000,
                currency: .cny,
                acquisitionCost: 120000,
                institution: "华泰证券",
                tickerSymbol: "600519",
                shares: 100
            ),
            Asset(
                name: "易方达蓝筹精选",
                category: .financial,
                subCategory: .fund,
                currentValue: 80000,
                currency: .cny,
                acquisitionCost: 75000,
                institution: "天天基金"
            ),
            Asset(
                name: "自住房产",
                category: .fixed,
                subCategory: .realEstate,
                currentValue: 5000000,
                currency: .cny,
                acquisitionCost: 3500000,
                location: "北京市朝阳区",
                area: 120
            ),
            Asset(
                name: "特斯拉Model 3",
                category: .fixed,
                subCategory: .vehicle,
                currentValue: 200000,
                currency: .cny,
                acquisitionCost: 280000,
                brand: "特斯拉",
                model: "Model 3"
            ),
            Asset(
                name: "借给朋友小王",
                category: .receivable,
                subCategory: .personalLoan,
                currentValue: 50000,
                currency: .cny,
                acquisitionCost: 50000,
                debtorName: "小王"
            ),
            Asset(
                name: "比特币",
                category: .other,
                subCategory: .crypto,
                currentValue: 100000,
                currency: .usd,
                acquisitionCost: 60000
            )
        ]
        
        for asset in sampleAssets {
            addAsset(asset)
        }
    }
}
