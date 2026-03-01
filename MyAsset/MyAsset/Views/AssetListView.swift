import SwiftUI

struct AssetListView: View {
    @Bindable var assetStore: AssetStore
    @State private var showingAddAsset = false
    @State private var searchText = ""
    @State private var selectedCategory: AssetCategory?
    
    var filteredAssets: [Asset] {
        var result = assetStore.assets
        
        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }
        
        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.subCategory.displayName.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return result
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // 总资产卡片
                totalAssetCard
                
                // 分类筛选
                categoryFilter
                
                // 资产列表
                assetList
            }
            .padding()
        }
        .navigationTitle("我的资产")
        .searchable(text: $searchText, prompt: "搜索资产")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingAddAsset = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.blue)
                }
            }
            
            ToolbarItem(placement: .navigationBarLeading) {
                Menu {
                    Button("生成示例数据") {
                        assetStore.generateSampleData()
                    }
                    
                    if !assetStore.assets.isEmpty {
                        Button("清空所有数据", role: .destructive) {
                            for asset in assetStore.assets {
                                assetStore.deleteAsset(asset)
                            }
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingAddAsset) {
            AddAssetView(assetStore: assetStore)
        }
    }
    
    // 总资产卡片
    var totalAssetCard: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("总资产")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text(formattedTotalValue)
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(.primary)
                }
                
                Spacer()
                
                // 收益指示器
                VStack(alignment: .trailing, spacing: 4) {
                    Text("累计收益")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Text(formattedTotalProfit)
                        .font(.title3.bold())
                        .foregroundStyle(assetStore.totalProfit >= 0 ? .green : .red)
                }
            }
            
            Divider()
            
            HStack(spacing: 20) {
                StatItem(title: "成本", value: formattedTotalCost)
                StatItem(title: "资产数", value: "\(assetStore.assets.count)")
                StatItem(title: "收益率", value: profitPercentage)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
    
    // 分类筛选
    var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                FilterChip(
                    title: "全部",
                    isSelected: selectedCategory == nil
                ) {
                    selectedCategory = nil
                }
                
                ForEach(AssetCategory.allCases, id: \.self) { category in
                    FilterChip(
                        title: category.displayName,
                        isSelected: selectedCategory == category
                    ) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal, 4)
        }
    }
    
    // 资产列表
    var assetList: some View {
        LazyVStack(spacing: 12) {
            ForEach(filteredAssets) { asset in
                NavigationLink(destination: AssetDetailView(asset: asset, assetStore: assetStore)) {
                    AssetRowView(asset: asset)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    // 格式化数值
    var formattedTotalValue: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "¥"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: assetStore.totalValue)) ?? "¥0"
    }
    
    var formattedTotalCost: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "¥"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: assetStore.totalCost)) ?? "¥0"
    }
    
    var formattedTotalProfit: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "¥"
        formatter.maximumFractionDigits = 0
        let prefix = assetStore.totalProfit >= 0 ? "+" : ""
        return prefix + (formatter.string(from: NSNumber(value: assetStore.totalProfit)) ?? "0")
    }
    
    var profitPercentage: String {
        guard assetStore.totalCost > 0 else { return "0.0%" }
        let percentage = (assetStore.totalProfit / assetStore.totalCost) * 100
        let prefix = percentage >= 0 ? "+" : ""
        return String(format: "%@%.1f%%", prefix, percentage)
    }
}

// 资产行视图
struct AssetRowView: View {
    let asset: Asset
    
    var body: some View {
        HStack(spacing: 12) {
            // 图标
            ZStack {
                Circle()
                    .fill(Color(hex: asset.category.color).opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: asset.category.icon)
                    .font(.title3)
                    .foregroundStyle(Color(hex: asset.category.color))
            }
            
            // 信息
            VStack(alignment: .leading, spacing: 4) {
                Text(asset.name)
                    .font(.headline)
                    .lineLimit(1)
                
                Text(asset.subCategory.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // 金额
            VStack(alignment: .trailing, spacing: 4) {
                Text(asset.formattedValue())
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                if asset.profit != 0 {
                    Text(asset.formattedProfit())
                        .font(.caption)
                        .foregroundStyle(asset.profit >= 0 ? .green : .red)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.15), lineWidth: 1)
        )
    }
}

// 筛选标签
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(isSelected ? .semibold : .regular))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.blue : Color.gray.opacity(0.15))
                )
                .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// 统计项
struct StatItem: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline.weight(.semibold))
        }
        .frame(maxWidth: .infinity)
    }
}

// 颜色扩展
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    NavigationStack {
        AssetListView(assetStore: AssetStore())
    }
}
