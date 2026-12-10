import SwiftUI

@main
struct PocketLedgerApp: App {
    // The store is created ONCE, here, and passed down to every screen.
    @State private var store = TransactionStore()
    private let repository: TransactionRepository = FakeTransactionRepository()

    var body: some Scene {
        WindowGroup {
            RootView(store: store , repository: repository )
        }
    }
}
