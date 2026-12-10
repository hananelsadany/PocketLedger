import SwiftUI

struct TransactionsScreen: View {
    let store: TransactionStore
    @StateObject private var search: SearchModel
    @StateObject private var viewModel : TransactionsViewModel
    @State private var filter: TransactionFilter = .all
    @State private var showingAdd = false
    
    init(store: TransactionStore, repository : TransactionRepository) {
        self.store = store
        _search = StateObject(wrappedValue: SearchModel(store: store))
        _viewModel = StateObject(wrappedValue: TransactionsViewModel(store: store, repo: repository))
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
                switch viewModel.state {
                case .idle, .loading:
                    ProgressView("Loading…")
                case .failed(let message):
                    ContentUnavailableView {
                        Label("Couldn't load", systemImage: "wifi.slash")
                    } description: {
                        Text(message)
                    } actions: {
                        Button("Retry") { viewModel.load() }
                    }
                case .loaded:
                    if visibleItems.isEmpty {
                        ContentUnavailableView("No transactions", systemImage: "tray")
                    }
                }
            }
            .task {
                if viewModel.state == .idle { await viewModel.loadAsync() }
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
            }
            .sheet(isPresented: $showingAdd) {
                AddTransactionView(store: store)
            }
        }
    }
}
