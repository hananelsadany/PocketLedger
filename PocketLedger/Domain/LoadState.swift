//
//  LoadState.swift
//  PocketLedger
//
//  Created by iHinata on 7.12.26.
//

enum LoadState: Equatable {
    case idle
    case loading
    case loaded
    case failed(String)
}
