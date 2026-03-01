import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var assetStore = AssetStore()
    @State private var selectedTab = 0
    @State private var showingAddAsset = false
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // 资产总览
            NavigationStack {
                AssetListView(assetStore: assetStore)
            }
            .tabItem {
                Label("资产", systemImage: "list.bullet.rectangle")
            }
            .tag(0)
            
            // 分类统计
            NavigationStack {
                AssetCategoryView(assetStore: assetStore)
            }
            .tabItem {
                Label("统计", systemImage: "chart.pie.fill")
            }
            .tag(1)
            
            // 图表分析
            NavigationStack {
                ChartView(assetStore: assetStore)
            }
            .tabItem {
                Label("图表", systemImage: "chart.bar.fill")
            }
            .tag(2)
        }
        .onAppear {
            assetStore.setup(modelContext: modelContext)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Asset.self, inMemory: true)
}
