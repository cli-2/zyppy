import SwiftUI

@main
struct FinanceApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        TabView {
            AtAGlanceView()
                .tabItem {
                    Label("Overview", systemImage: "chart.pie.fill")
                }
            
            AccountsView()
                .tabItem {
                    Label("Accounts", systemImage: "building.columns.fill")
                }
            
            TransactionsView()
                .tabItem {
                    Label("Transactions", systemImage: "list.bullet.rectangle")
                }
            
            BudgetView()
                .tabItem {
                    Label("Budget", systemImage: "dollarsign.circle.fill")
                }
        }
    }
}

#Preview {
    ContentView()
}
