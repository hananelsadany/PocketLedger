//
//  FakeTransactionRepository.swift
//  PocketLedger
//
//  Created by iHinata on 8.12.26.
//

import Foundation
import Combine

struct FakeTransactionRepository: TransactionRepository {
    var shouldFail = false
    var delay: TimeInterval = 1

    // Static, so the ids are created once and stay stable across reloads
    private static let seed: [Transaction] = [
        Transaction(title: "Coffee", amount: -4.5),
        Transaction(title: "Salary", amount: 2500),
        Transaction(title: "Rent", amount: -900)
    ]

    func fetchTransactions() -> AnyPublisher<[Transaction], Error> {
        let fail = shouldFail
        let delay = delay
        return Deferred {
            Future { promise in
                DispatchQueue.global().asyncAfter(deadline: .now() + delay) {
                    if fail {
                        promise(.failure(URLError(.notConnectedToInternet)))
                    } else {
                        promise(.success(Self.seed))
                    }
                }
            }
        }
        .eraseToAnyPublisher()
    }

    func fetchTransactionAsync() async throws -> [Transaction] {
        try await Task.sleep(for: .seconds(delay))
        if shouldFail { throw URLError(.notConnectedToInternet) }
        return Self.seed
    }
}
