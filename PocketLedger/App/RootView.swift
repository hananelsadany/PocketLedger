import SwiftUI

struct RootView: View {
    let store: TransactionStore

    var body: some View {
        TabView {
            DashboardScreen(store: store)
                .tabItem { Label("Dashboard", systemImage: "chart.pie") }

            TransactionsScreen(store: store)
                .tabItem { Label("Transactions", systemImage: "list.bullet") }

            SignupView()
                .tabItem { Label("Sign up", systemImage: "person.badge.plus") }

            RemoteSearchView()
                .tabItem { Label("Remote", systemImage: "magnifyingglass") }
        }
    }
}
