import Foundation
import Combine

/// Debounced search that also reacts to store changes (the @Observable bridge).
final class SearchModel: ObservableObject {
    @Published var query = ""
    @Published private(set) var results: [Transaction] = []

    init(store: TransactionStore) {
        // dropFirst skips the initial "", prepend("") gives CombineLatest a first value
        // immediately so the list is filled at launch without waiting for the debounce.
        let queries = $query
            .dropFirst()
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .prepend("")
            .removeDuplicates()

        let signals = store.changes.prepend(())

        Publishers.CombineLatest(queries, signals)
            .map { query, _ -> [Transaction] in
                guard !query.isEmpty else { return store.items }
                return store.items.filter {
                    $0.title.localizedCaseInsensitiveContains(query)
                }
            }
            .assign(to: &$results)
    }
}
