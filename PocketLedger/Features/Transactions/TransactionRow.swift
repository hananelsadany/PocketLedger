import SwiftUI

/// Display-only row: takes a plain value, not the store.
struct TransactionRow: View {
    let item: Transaction

    var body: some View {
        HStack {
            Text(item.title)
            Spacer()
            Text(item.amount, format: .currency(code: "USD"))
                .foregroundStyle(item.amount < 0 ? .red : .green)
        }
    }
}

#Preview {
    TransactionRow(item: Transaction(title: "Coffee", amount: -4.5))
        .padding()
}
