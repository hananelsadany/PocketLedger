import SwiftUI

struct DashboardScreen: View {
    let store: TransactionStore

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                BalanceHeader(store: store)

                ProgressRing(progress: store.spendRatio)
                    .frame(width: 140, height: 140)

                Text("Spent \(Int(store.spendRatio * 100))% of income")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                // UIKit screen that hosts the SwiftUI header (Day 3 interop demo)
                NavigationLink("Open UIKit dashboard") {
                    DashboardUIKitView(store: store)
                        .navigationTitle("UIKit + SwiftUI")
                        .navigationBarTitleDisplayMode(.inline)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Dashboard")
        }
    }
}
