import SwiftUI

/// Display-only: it READS the store, so no property wrapper is needed.
struct BalanceHeader: View {
    let store: TransactionStore

    var body: some View {
        VStack {
            Text("Balance")
                .font(.caption)
            Text(store.balance, format: .currency(code: "USD"))
                .font(.title)
                .foregroundStyle(store.balance < 0 ? .red : .green)
        }
    }
}
