import SwiftUI

/// Edits the REAL item inside the store (found by id), not a copy.
struct TransactionDetail: View {
    @Bindable var store: TransactionStore
    let itemId: Transaction.ID

    var body: some View {
        if let index = store.items.firstIndex(where: { $0.id == itemId }) {
            Form {
                TextField("Title", text: $store.items[index].title)
                TextField("Amount", value: $store.items[index].amount, format: .number)
                    .keyboardType(.numbersAndPunctuation)   // allows the minus sign
            }
            .navigationTitle(store.items[index].title)
        } else {
            Text("No data..")
        }
    }
}
