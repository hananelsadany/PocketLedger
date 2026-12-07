import SwiftUI

struct TransactionsScreen: View {
    let store: TransactionStore
    @StateObject private var search: SearchModel
    @State private var filter: TransactionFilter = .all
    @State private var showingAdd = false
    @State private var showingMin = false
    init(store: TransactionStore) {
        self.store = store
        _search = StateObject(wrappedValue: SearchModel(store: store))
    }

    // Derived, never stored: search first, then the segmented filter.
    private var visibleItems: [Transaction] {
        switch filter {
        case .all:      return search.results
        case .income:   return search.results.filter { $0.amount >= 0 }
        case .expenses: return search.results.filter { $0.amount < 0 }
        }
    }

    var body: some View {
        NavigationStack {
            List(visibleItems) { item in
                NavigationLink(value: item.id) {
                    TransactionRow(item: item)
                }
                .swipeActions {
                    Button("Delete", role: .destructive) { store.delete(item) }
                }
            }
            .overlay {
                if visibleItems.isEmpty {
                    ContentUnavailableView("No transactions", systemImage: "tray")
                }
            }
            .navigationTitle("Transactions")
            .navigationDestination(for: Transaction.ID.self) { id in
                TransactionDetail(store: store, itemId: id)
            }
            .searchable(text: $search.query)
            .safeAreaInset(edge: .top) {
                Picker("Filter", selection: $filter) {
                    ForEach(TransactionFilter.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.bottom, 8)
                .background(.bar)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add", systemImage: "plus") { showingAdd = true }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("min", systemImage: "min") { showingMin = true }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddTransactionView(store: store)
            }
            .sheet(isPresented: $showingMin) {
                AddTransactionView(store: store)
            }
        }
    }
}
