//
//  TransactionsViewModel.swift
//  PocketLedger
//
//  Created by iHinata on 9.12.26.
//

import Combine
import Foundation
import SwiftUI

final class TransactionsViewModel : ObservableObject {
    @Published private(set) var state : LoadState = .idle
    private let store : TransactionStore
    private let repo : TransactionRepository
    private var cancellables = Set<AnyCancellable>()
    
    init(store: TransactionStore, repo: TransactionRepository) {
        self.repo = repo
        self.store = store
    }
    
    /*func load() {
        guard state != .loading else { return }
        state = .loading

        repo.fetchTransactions()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.state = .failed(error.localizedDescription)
                    }
                },
                receiveValue: { [weak self] items in
                    self?.store.items = items
                    self?.state = .loaded
                }
            )
            .store(in: &cancellables)
    }*/
    
    private var loadCancellable : AnyCancellable?
    private enum LoadOutCome {
        case success([Transaction])
        case fail(String)
    }
    
    //combine version
    func load() {
        guard state != .loading else { return }
        state = .loading
        
        loadCancellable = repo.fetchTransactions()
            .map { LoadOutCome.success($0) }
            .catch { Just( LoadOutCome.fail($0.localizedDescription)) }
            .receive(on: DispatchQueue.main)
            .sink { [ weak self ] outcome in
                switch outcome {
                case .success(let items):
                    self?.store.items = items
                    self?.state = .loaded
                case .fail(let error):
                    self?.state = .failed(error)
                }
                
            }
        
    }
    
    //async version
    @MainActor
    func loadAsync() async {
        guard state != .loading else { return }
        state = .loading
        do {
            store.items = try await repo.fetchTransactionAsync()
            state = .loaded
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
    
}

struct MockTransactionRepository: TransactionRepository {
    var items: [Transaction] = [Transaction(title: "Preview coffee", amount: -3)]

    func fetchTransactions() -> AnyPublisher<[Transaction], Error> {
        Just(items).setFailureType(to: Error.self).eraseToAnyPublisher()
    }
    func fetchTransactionAsync() async throws -> [Transaction] { items }
}

#Preview {
    TransactionsScreen(store: TransactionStore(), repository: MockTransactionRepository())
}
