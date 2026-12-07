import SwiftUI
import Combine

// Day 4, Task 4: async search with debounce, switchToLatest and error handling.

enum SearchError: Error { case offline }

/// Deferred: a bare Future runs at creation and can't be cancelled.
/// Deferred postpones it until subscription, so cancelled requests never start.
func fakeSearch(_ text: String) -> AnyPublisher<[String], SearchError> {
    Deferred {
        Future { promise in
            print("request started:", text)
            DispatchQueue.global().asyncAfter(deadline: .now() + 0.5) {
                if text == "fail" {
                    promise(.failure(.offline))
                } else {
                    promise(.success(["\(text) 1", "\(text) 2"]))
                }
            }
        }
    }
    .eraseToAnyPublisher()
}

final class RemoteSearchModel: ObservableObject {
    @Published var query = ""
    @Published private(set) var results: [String] = []

    init() {
        $query
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .removeDuplicates()
            // Handle the error INSIDE the inner publisher so one failure
            // doesn't finish the whole pipeline.
            .map { text -> AnyPublisher<[String], Never> in
                guard !text.isEmpty else { return Just([]).eraseToAnyPublisher() }
                return fakeSearch(text)
                    .replaceError(with: [])
                    .eraseToAnyPublisher()
            }
            .switchToLatest()                       // cancel the previous request
            .receive(on: DispatchQueue.main)        // UI state must change on main
            .assign(to: &$results)
    }
}

struct RemoteSearchView: View {
    @StateObject private var model = RemoteSearchModel()

    var body: some View {
        NavigationStack {
            List(model.results, id: \.self) { Text($0) }
                .searchable(text: $model.query)
                .navigationTitle("Remote search")
                .overlay {
                    if model.results.isEmpty {
                        ContentUnavailableView("Type to search",
                                               systemImage: "magnifyingglass",
                                               description: Text("Try \"fail\" to test error handling"))
                    }
                }
        }
    }
}
