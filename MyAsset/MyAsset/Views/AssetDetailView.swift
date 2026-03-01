import SwiftUI

struct AssetDetailView: View {
    let asset: Asset
    @Bindable var assetStore: AssetStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 头部卡片
                headerCard
                
                // 收益卡片
                profitCard
                
                // 详细信息
                detailSection
                
                // 操作按钮
                actionButtons
            }
            .padding()
        }
        .navigationTitle("资产详情")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button("编辑") {
                        showingEditSheet = true
                    }
                    
                    Button("删除", role: .destructive) {
                        showingDeleteAlert = true
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            EditAssetView(asset: asset, assetStore: assetStore)
        }
        .alert("确认删除", isPresented: $showingDeleteAlert) {
            Button("取消", role: .cancel) { }
            Button("删除", role: .destructive) {
                assetStore.deleteAsset(asset)
                dismiss()
            }
        } message: {
            Text("确定要删除「\(asset.name)」吗？此操作不可撤销。")
        }
    }
    
    // 头部卡片
    var headerCard: some View {
        VStack(spacing: 16) {
            // 图标和名称
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(hex: asset.category.color).opacity(0.2))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: asset.category.icon)
                        .font(.system(size: 36))
                        .foregroundStyle(Color(hex: asset.category.color))
                }
                
                Text(asset.name)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                
                Text(asset.subCategory.displayName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.gray.opacity(0.15))
                    )
            }
            
            Divider()
            
            // 当前价值
            VStack(spacing: 4) {
                Text("当前价值")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                Text(asset.formattedValue())
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(.primary)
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
    
    // 收益卡片
    var profitCard: some View {
        HStack(spacing: 0) {
            VStack(spacing: 4) {
                Text("购置成本")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                let formatter = NumberFormatter()
                formatter.numberStyle = .currency
                formatter.currencySymbol = asset.currency.symbol
                formatter.maximumFractionDigits = 0
                let costString = formatter.string(from: NSNumber(value: asset.acquisitionCost)) ?? "\(asset.currency.symbol)\(asset.acquisitionCost)"
                
                Text(costString)
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            
            Divider()
            
            VStack(spacing: 4) {
                Text("累计收益")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Text(asset.formattedProfit())
                    .font(.headline)
                    .foregroundStyle(asset.profit >= 0 ? .green : .red)
            }
            .frame(maxWidth: .infinity)
            
            Divider()
            
            VStack(spacing: 4) {
                Text("收益率")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                let prefix = asset.profitPercentage >= 0 ? "+" : ""
                Text(String(format: "%@%.1f%%", prefix, asset.profitPercentage))
                    .font(.headline)
                    .foregroundStyle(asset.profitPercentage >= 0 ? .green : .red)
            }
            .frame(maxWidth: .infinity)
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
    
    // 详细信息
    var detailSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("详细信息")
                .font(.headline)
            
            VStack(spacing: 0) {
                DetailRow(title: "资产类型", value: asset.subCategory.displayName)
                Divider()
                DetailRow(title: "资产大类", value: asset.category.displayName)
                Divider()
                DetailRow(title: "币种", value: asset.currency.displayName)
                Divider()
                DetailRow(title: "购置日期", value: formatDate(asset.acquisitionDate))
                
                if let institution = asset.institution {
                    Divider()
                    DetailRow(title: "机构/平台", value: institution)
                }
                
                if let accountNumber = asset.accountNumber {
                    Divider()
                    DetailRow(title: "账号", value: maskAccountNumber(accountNumber))
                }
                
                // 金融资产特有
                if asset.category == .financial {
                    if let ticker = asset.tickerSymbol {
                        Divider()
                        DetailRow(title: "代码/简称", value: ticker)
                    }
                    if let shares = asset.shares {
                        Divider()
                        DetailRow(title: "持有数量", value: String(format: "%.2f", shares))
                    }
                }
                
                // 固定资产特有
                if asset.category == .fixed {
                    if let location = asset.location {
                        Divider()
                        DetailRow(title: "位置", value: location)
                    }
                    if let area = asset.area {
                        Divider()
                        DetailRow(title: "面积/规格", value: String(format: "%.2f", area))
                    }
                    if let brand = asset.brand {
                        Divider()
                        DetailRow(title: "品牌", value: brand)
                    }
                    if let model = asset.model {
                        Divider()
                        DetailRow(title: "型号", value: model)
                    }
                }
                
                // 债权资产特有
                if asset.category == .receivable {
                    if let debtor = asset.debtorName {
                        Divider()
                        DetailRow(title: "债务人", value: debtor)
                    }
                    if let dueDate = asset.dueDate {
                        Divider()
                        DetailRow(title: "约定还款日", value: formatDate(dueDate))
                    }
                    if let rate = asset.interestRate {
                        Divider()
                        DetailRow(title: "利率", value: String(format: "%.2f%%", rate))
                    }
                }
                
                if let remark = asset.remark {
                    Divider()
                    DetailRow(title: "备注", value: remark, isMultiline: true)
                }
            }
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
    
    // 操作按钮
    var actionButtons: some View {
        VStack(spacing: 12) {
            Button(action: { showingEditSheet = true }) {
                HStack {
                    Image(systemName: "pencil")
                    Text("编辑资产")
                }
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.blue)
                )
            }
            
            Button(action: { showingDeleteAlert = true }) {
                HStack {
                    Image(systemName: "trash")
                    Text("删除资产")
                }
                .font(.headline)
                .foregroundStyle(.red)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.red.opacity(0.1))
                )
            }
        }
    }
    
    // 格式化日期
    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
    
    // 脱敏账号显示
    func maskAccountNumber(_ account: String) -> String {
        guard account.count > 4 else { return account }
        let prefix = String(account.prefix(2))
        let suffix = String(account.suffix(2))
        return prefix + String(repeating: "*", count: account.count - 4) + suffix
    }
}

// 详情行
struct DetailRow: View {
    let title: String
    let value: String
    var isMultiline: Bool = false
    
    var body: some View {
        HStack(alignment: isMultiline ? .top : .center) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.trailing)
                .lineLimit(isMultiline ? nil : 1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// 编辑资产视图
struct EditAssetView: View {
    let asset: Asset
    @Bindable var assetStore: AssetStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String
    @State private var currentValue: String
    @State private var acquisitionCost: String
    @State private var institution: String
    @State private var accountNumber: String
    @State private var remark: String
    
    init(asset: Asset, assetStore: AssetStore) {
        self.asset = asset
        self.assetStore = assetStore
        _name = State(initialValue: asset.name)
        _currentValue = State(initialValue: String(format: "%.2f", asset.currentValue))
        _acquisitionCost = State(initialValue: String(format: "%.2f", asset.acquisitionCost))
        _institution = State(initialValue: asset.institution ?? "")
        _accountNumber = State(initialValue: asset.accountNumber ?? "")
        _remark = State(initialValue: asset.remark ?? "")
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("基础信息") {
                    TextField("资产名称", text: $name)
                }
                
                Section("金额信息") {
                    TextField("当前价值", text: $currentValue)
                        .keyboardType(.decimalPad)
                    
                    TextField("购置成本", text: $acquisitionCost)
                        .keyboardType(.decimalPad)
                }
                
                Section("机构信息") {
                    TextField("机构/平台", text: $institution)
                    TextField("账号", text: $accountNumber)
                }
                
                Section("备注") {
                    TextEditor(text: $remark)
                        .frame(minHeight: 80)
                }
            }
            .navigationTitle("编辑资产")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        updateAsset()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
    
    var isValid: Bool {
        !name.isEmpty && Double(currentValue) != nil
    }
    
    func updateAsset() {
        guard let value = Double(currentValue) else { return }
        
        asset.name = name
        asset.currentValue = value
        asset.acquisitionCost = Double(acquisitionCost) ?? value
        asset.institution = institution.isEmpty ? nil : institution
        asset.accountNumber = accountNumber.isEmpty ? nil : accountNumber
        asset.remark = remark.isEmpty ? nil : remark
        
        assetStore.updateAsset(asset)
        dismiss()
    }
}

#Preview {
    NavigationStack {
        AssetDetailView(
            asset: Asset(
                name: "测试资产",
                category: .financial,
                subCategory: .stock,
                currentValue: 100000,
                acquisitionCost: 80000,
                institution: "测试券商"
            ),
            assetStore: AssetStore()
        )
    }
}
