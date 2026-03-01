import SwiftUI

struct AddAssetView: View {
    @Bindable var assetStore: AssetStore
    @Environment(\.dismiss) private var dismiss
    
    // 基础信息
    @State private var name = ""
    @State private var selectedCategory: AssetCategory = .liquid
    @State private var selectedSubCategory: AssetSubCategory = .cash
    @State private var currentValue = ""
    @State private var acquisitionCost = ""
    @State private var selectedCurrency: Currency = .cny
    @State private var institution = ""
    @State private var accountNumber = ""
    @State private var remark = ""
    @State private var acquisitionDate = Date()
    
    // 金融资产特有
    @State private var tickerSymbol = ""
    @State private var shares = ""
    
    // 固定资产特有
    @State private var location = ""
    @State private var area = ""
    @State private var brand = ""
    @State private var model = ""
    
    // 债权资产特有
    @State private var debtorName = ""
    @State private var dueDate = Date()
    @State private var interestRate = ""
    
    @State private var showingCurrencyPicker = false
    
    var body: some View {
        NavigationStack {
            Form {
                // 基础信息
                Section("基础信息") {
                    TextField("资产名称", text: $name)
                    
                    Picker("资产大类", selection: $selectedCategory) {
                        ForEach(AssetCategory.allCases, id: \.self) { category in
                            Text(category.displayName).tag(category)
                        }
                    }
                    
                    Picker("资产类型", selection: $selectedSubCategory) {
                        ForEach(AssetSubCategory.subCategories(for: selectedCategory), id: \.self) { subCategory in
                            Text(subCategory.displayName).tag(subCategory)
                        }
                    }
                    
                    DatePicker("购置日期", selection: $acquisitionDate, displayedComponents: .date)
                }
                
                // 金额信息
                Section("金额信息") {
                    HStack {
                        Text("币种")
                        Spacer()
                        Button(selectedCurrency.displayName) {
                            showingCurrencyPicker = true
                        }
                        .foregroundStyle(.blue)
                    }
                    
                    TextField("当前价值", text: $currentValue)
                        .keyboardType(.decimalPad)
                    
                    TextField("购置成本 (选填)", text: $acquisitionCost)
                        .keyboardType(.decimalPad)
                }
                
                // 机构信息
                Section("机构信息") {
                    TextField("机构/平台 (选填)", text: $institution)
                    TextField("账号 (选填)", text: $accountNumber)
                }
                
                // 根据类型显示特定字段
                categorySpecificFields
                
                // 备注
                Section("备注") {
                    TextEditor(text: $remark)
                        .frame(minHeight: 80)
                }
            }
            .navigationTitle("添加资产")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveAsset()
                    }
                    .disabled(!isValid)
                }
            }
            .sheet(isPresented: $showingCurrencyPicker) {
                CurrencyPickerView(selectedCurrency: $selectedCurrency)
            }
            .onChange(of: selectedCategory) { _, newCategory in
                // 切换大类时，自动选择该类的第一个子类型
                if let firstSub = AssetSubCategory.subCategories(for: newCategory).first {
                    selectedSubCategory = firstSub
                }
            }
        }
    }
    
    // 根据分类显示特定字段
    @ViewBuilder
    var categorySpecificFields: some View {
        switch selectedCategory {
        case .financial:
            Section("投资信息") {
                TextField("代码/简称 (选填)", text: $tickerSymbol)
                TextField("持有数量 (选填)", text: $shares)
                    .keyboardType(.decimalPad)
            }
            
        case .fixed:
            Section("资产详情") {
                TextField("位置/地址 (选填)", text: $location)
                TextField("面积/规格 (选填)", text: $area)
                TextField("品牌 (选填)", text: $brand)
                TextField("型号 (选填)", text: $model)
            }
            
        case .receivable:
            Section("债权信息") {
                TextField("债务人", text: $debtorName)
                DatePicker("约定还款日", selection: $dueDate, displayedComponents: .date)
                TextField("利率 % (选填)", text: $interestRate)
                    .keyboardType(.decimalPad)
            }
            
        default:
            EmptyView()
        }
    }
    
    // 验证表单
    var isValid: Bool {
        !name.isEmpty && !currentValue.isEmpty && Double(currentValue) != nil
    }
    
    // 保存资产
    func saveAsset() {
        guard let value = Double(currentValue) else { return }
        let cost = Double(acquisitionCost) ?? value
        
        let asset = Asset(
            name: name,
            category: selectedCategory,
            subCategory: selectedSubCategory,
            currentValue: value,
            currency: selectedCurrency,
            acquisitionCost: cost,
            acquisitionDate: acquisitionDate,
            institution: institution.isEmpty ? nil : institution,
            accountNumber: accountNumber.isEmpty ? nil : accountNumber,
            remark: remark.isEmpty ? nil : remark
        )
        
        // 设置特定字段
        switch selectedCategory {
        case .financial:
            asset.tickerSymbol = tickerSymbol.isEmpty ? nil : tickerSymbol
            asset.shares = Double(shares)
            
        case .fixed:
            asset.location = location.isEmpty ? nil : location
            asset.area = Double(area)
            asset.brand = brand.isEmpty ? nil : brand
            asset.model = model.isEmpty ? nil : model
            
        case .receivable:
            asset.debtorName = debtorName.isEmpty ? nil : debtorName
            asset.dueDate = dueDate
            asset.interestRate = Double(interestRate)
            
        default:
            break
        }
        
        assetStore.addAsset(asset)
        dismiss()
    }
}

// 币种选择器
struct CurrencyPickerView: View {
    @Binding var selectedCurrency: Currency
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(Currency.allCases, id: \.self) { currency in
                    Button(action: {
                        selectedCurrency = currency
                        dismiss()
                    }) {
                        HStack {
                            Text(currency.displayName)
                            Spacer()
                            if selectedCurrency == currency {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                    .foregroundStyle(.primary)
                }
            }
            .navigationTitle("选择币种")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    AddAssetView(assetStore: AssetStore())
}
