import SwiftUI

struct AssetCategoryView: View {
    @Bindable var assetStore: AssetStore
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 总资产概览
                totalOverviewCard
                
                // 分类统计列表
                categoryList
            }
            .padding()
        }
        .navigationTitle("资产分类")
    }
    
    // 总资产概览
    var totalOverviewCard: some View {
        VStack(spacing: 16) {
            Text("总资产")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            let formatter = NumberFormatter()
            formatter.numberStyle = .currency
            formatter.currencySymbol = "¥"
            formatter.maximumFractionDigits = 0
            let totalString = formatter.string(from: NSNumber(value: assetStore.totalValue)) ?? "¥0"
            
            Text(totalString)
                .font(.system(size: 40, weight: .bold))
            
            // 收益信息
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("累计收益")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    let profitString = formatter.string(from: NSNumber(value: assetStore.totalProfit)) ?? "¥0"
                    let prefix = assetStore.totalProfit >= 0 ? "+" : ""
                    Text(prefix + profitString)
                        .font(.headline)
                        .foregroundStyle(assetStore.totalProfit >= 0 ? .green : .red)
                }
                
                VStack(spacing: 4) {
                    Text("收益率")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    guard assetStore.totalCost > 0 else {
                        return Text("0.0%")
                            .font(.headline)
                    }
                    let percentage = (assetStore.totalProfit / assetStore.totalCost) * 100
                    let pPrefix = percentage >= 0 ? "+" : ""
                    Text(String(format: "%@%.1f%%", pPrefix, percentage))
                        .font(.headline)
                        .foregroundStyle(percentage >= 0 ? .green : .red)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
    
    // 分类列表
    var categoryList: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("分类详情")
                .font(.headline)
            
            VStack(spacing: 12) {
                ForEach(AssetCategory.allCases, id: \.self) { category in
                    CategoryRow(
                        category: category,
                        value: assetStore.statistics?.categoryBreakdown[category] ?? 0,
                        percentage: assetStore.statistics?.percentage(for: category) ?? 0,
                        totalValue: assetStore.totalValue
                    )
                }
            }
        }
    }
}

// 分类行
struct CategoryRow: View {
    let category: AssetCategory
    let value: Double
    let percentage: Double
    let totalValue: Double
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                // 图标
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(hex: category.color).opacity(0.15))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: category.icon)
                        .font(.title3)
                        .foregroundStyle(Color(hex: category.color))
                }
                
                // 名称和占比
                VStack(alignment: .leading, spacing: 4) {
                    Text(category.displayName)
                        .font(.headline)
                    
                    Text(String(format: "%.1f%%", percentage))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                // 金额
                VStack(alignment: .trailing, spacing: 4) {
                    let formatter = NumberFormatter()
                    formatter.numberStyle = .currency
                    formatter.currencySymbol = "¥"
                    formatter.maximumFractionDigits = 0
                    let valueString = formatter.string(from: NSNumber(value: value)) ?? "¥0"
                    
                    Text(valueString)
                        .font(.headline)
                    
                    if totalValue > 0 {
                        let count = Int((percentage / 100) * Double(totalValue > 0 ? 1 : 0))
                        Text("占比 \(String(format: "%.1f", percentage))%")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            
            // 进度条
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.15))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(hex: category.color))
                        .frame(width: geometry.size.width * CGFloat(percentage / 100), height: 8)
                }
            }
            .frame(height: 8)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(0.15), lineWidth: 1)
        )
    }
}

#Preview {
    NavigationStack {
        AssetCategoryView(assetStore: AssetStore())
    }
}
