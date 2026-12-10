import Foundation

struct Transaction: Identifiable, Hashable {
    let id: UUID
    var title: String
    var amount: Double
    
    init(id: UUID = UUID(), title: String, amount: Double) {
        self.id = id
        self.title = title
        self.amount = amount
    }
}

enum TransactionFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case income = "Income"
    case expenses = "Expenses"

    var id: Self { self }
}
