import SwiftUI

/// The sheet owns a DRAFT (title/amount) and only touches the store on Save.
struct AddTransactionView: View {
    @Environment(\.dismiss) private var dismiss
    let store: TransactionStore

    @State private var title = ""
    @State private var amount = ""

    private var parsedAmount: Double? { Double(amount) }
    private var isValid: Bool { !title.isEmpty && parsedAmount != nil }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $title)
                TextField("Amount (use - for expenses)", text: $amount)
                    .keyboardType(.numbersAndPunctuation)
            }
            .navigationTitle("New transaction")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let value = parsedAmount {
                            store.add(Transaction(title: title, amount: value))
                            dismiss()
                        }
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}
