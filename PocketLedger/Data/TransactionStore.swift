import Foundation
import Observation
import Combine

@Observable
final class TransactionStore {

    /// Bridge from @Observable to Combine: fires whenever `items` changes.
    let changes = PassthroughSubject<Void, Never>()

    var items: [Transaction] = []
     //   Transaction(title: "Coffee", amount: -4.5),
     //   Transaction(title: "Salary", amount: 2500),
     //   Transaction(title: "Rent", amount: -900)
    //]

    init(items: [Transaction] = []) {
        self.items = items
        observeItems()          // once per store, never from a view's init
    }

    var balance: Double {
        items.reduce(0) { $0 + $1.amount }
    }

    var spendRatio: Double {
        let income = items
            .filter { $0.amount > 0 }
            .reduce(0) { $0 + $1.amount }
        let expense = items
            .filter { $0.amount < 0 }
            .reduce(0) { $0 + abs($1.amount) }
        return income > 0 ? min(expense / income, 1) : 0
    }

    func delete(_ item: Transaction) {
        items.removeAll { $0.id == item.id }
    }

    func add(_ item: Transaction) {
        items.append(item)
    }

    /// withObservationTracking fires ONCE and BEFORE the change,
    /// so we hop to the next run loop and re-register.
    private func observeItems() {
        withObservationTracking {
            _ = items
        } onChange: { [weak self] in
            DispatchQueue.main.async {
                self?.changes.send()
                self?.observeItems()
            }
        }
    }
}
