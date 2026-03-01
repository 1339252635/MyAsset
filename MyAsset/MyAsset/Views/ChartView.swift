import SwiftUI

struct ChartView: View {
    @Bindable var assetStore: AssetStore
    @State private var selectedChartType: ChartType = .pie
    
    enum ChartType: String, CaseIterable {
        case pie = "饼图"
        case bar = "柱状图"
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 图表类型选择
                chartTypeSelector
                
                // 图表
                if assetStore.totalValue > 0 {
                    if selectedChartType == .pie {
                        PieChartView(assetStore: assetStore)
                    } else {
                        BarChartView(assetStore: assetStore)
                    }
                } else {
                    emptyStateView
                }
                
                // 图例
                if assetStore.totalValue > 0 {
                    legendSection
                }
            }
            .padding()
        }
        .navigationTitle("资产图表")
    }
    
    // 图表类型选择器
    var chartTypeSelector: some View {
        Picker("图表类型", selection: $selectedChartType) {
            ForEach(ChartType.allCases, id: \.self) { type in
                Text(type.rawValue).tag(type)
            }
        }
        .pickerStyle(.segmented)
    }
    
    // 空状态
    var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.pie")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            Text("暂无资产数据")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            Text("添加资产后将显示图表分析")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 300)
    }
    
    // 图例
    var legendSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("图例")
                .font(.headline)
            
            VStack(spacing: 8) {
                ForEach(AssetCategory.allCases, id: \.self) { category in
                    let value = assetStore.statistics?.categoryBreakdown[category] ?? 0
                    let percentage = assetStore.statistics?.percentage(for: category) ?? 0
                    
                    if value > 0 {
                        HStack {
                            Circle()
                                .fill(Color(hex: category.color))
                                .frame(width: 12, height: 12)
                            
                            Text(category.displayName)
                                .font(.subheadline)
                            
                            Spacer()
                            
                            let formatter = NumberFormatter()
                            formatter.numberStyle = .currency
                            formatter.currencySymbol = "¥"
                            formatter.maximumFractionDigits = 0
                            let valueString = formatter.string(from: NSNumber(value: value)) ?? "¥0"
                            
                            Text(valueString)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            
                            Text(String(format: "(%.1f%%)", percentage))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .frame(width: 55, alignment: .trailing)
                        }
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
            )
        }
    }
}

// 饼图视图
struct PieChartView: View {
    @Bindable var assetStore: AssetStore
    
    var slices: [PieSlice] {
        var slices: [PieSlice] = []
        var startAngle: Double = 0
        
        for category in AssetCategory.allCases {
            let value = assetStore.statistics?.categoryBreakdown[category] ?? 0
            let percentage = assetStore.statistics?.percentage(for: category) ?? 0
            
            if percentage > 0 {
                let angle = (percentage / 100) * 360
                slices.append(PieSlice(
                    category: category,
                    value: value,
                    percentage: percentage,
                    startAngle: startAngle,
                    endAngle: startAngle + angle
                ))
                startAngle += angle
            }
        }
        
        return slices
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Text("资产配置")
                .font(.headline)
            
            ZStack {
                // 饼图
                ForEach(slices) { slice in
                    PieSliceShape(
                        startAngle: Angle(degrees: slice.startAngle - 90),
                        endAngle: Angle(degrees: slice.endAngle - 90)
                    )
                    .fill(Color(hex: slice.category.color))
                }
                
                // 中心空白
                Circle()
                    .fill(Color(.systemBackground))
                    .frame(width: 120, height: 120)
                
                // 中心文字
                VStack(spacing: 4) {
                    Text("总资产")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    let formatter = NumberFormatter()
                    formatter.numberStyle = .currency
                    formatter.currencySymbol = "¥"
                    formatter.maximumFractionDigits = 0
                    let totalString = formatter.string(from: NSNumber(value: assetStore.totalValue)) ?? "¥0"
                    
                    Text(totalString)
                        .font(.system(size: 20, weight: .bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
            }
            .frame(height: 250)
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
}

// 饼图切片数据
struct PieSlice: Identifiable {
    let id = UUID()
    let category: AssetCategory
    let value: Double
    let percentage: Double
    let startAngle: Double
    let endAngle: Double
}

// 饼图切片形状
struct PieSliceShape: Shape {
    let startAngle: Angle
    let endAngle: Angle
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        
        path.move(to: center)
        path.addArc(
            center: center,
            radius: radius,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: false
        )
        path.closeSubpath()
        
        return path
    }
}

// 柱状图视图
struct BarChartView: View {
    @Bindable var assetStore: AssetStore
    
    var data: [(category: AssetCategory, value: Double, percentage: Double)] {
        AssetCategory.allCases.compactMap { category in
            let value = assetStore.statistics?.categoryBreakdown[category] ?? 0
            let percentage = assetStore.statistics?.percentage(for: category) ?? 0
            return value > 0 ? (category, value, percentage) : nil
        }
    }
    
    var maxValue: Double {
        data.map { $0.value }.max() ?? 0
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Text("资产分布")
                .font(.headline)
            
            VStack(spacing: 16) {
                ForEach(data, id: \.category) { item in
                    VStack(spacing: 8) {
                        HStack {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color(hex: item.category.color))
                                    .frame(width: 10, height: 10)
                                
                                Text(item.category.displayName)
                                    .font(.subheadline)
                            }
                            
                            Spacer()
                            
                            let formatter = NumberFormatter()
                            formatter.numberStyle = .currency
                            formatter.currencySymbol = "¥"
                            formatter.maximumFractionDigits = 0
                            let valueString = formatter.string(from: NSNumber(value: item.value)) ?? "¥0"
                            
                            Text(valueString)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color.gray.opacity(0.15))
                                    .frame(height: 24)
                                
                                if maxValue > 0 {
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(Color(hex: item.category.color))
                                        .frame(
                                            width: geometry.size.width * CGFloat(item.value / maxValue),
                                            height: 24
                                        )
                                    
                                    Text(String(format: "%.1f%%", item.percentage))
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.white)
                                        .padding(.leading, 8)
                                }
                            }
                        }
                        .frame(height: 24)
                    }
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
}

#Preview {
    NavigationStack {
        ChartView(assetStore: AssetStore())
    }
}
