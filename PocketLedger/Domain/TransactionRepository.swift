//
//  TransactionRepository.swift
//  PocketLedger
//
//  Created by iHinata on 8.12.26.
//

import Combine

protocol TransactionRepository {
    func fetchTransactions() -> AnyPublisher<[Transaction],Error>
    func fetchTransactionAsync() async throws -> [Transaction]
}
