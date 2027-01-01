//
//  SiriHandler.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2020/02/16.
//  Copyright © 2020 fromKK. All rights reserved.
//

import Core
import Observation

/// Holds the period of a link or a shortcut until a screen opens it.
@MainActor
@Observable
final class SearchDateTypeHandler {
    /// The search of the Mac screens.
    @ObservationIgnored weak var searchViewModel: SearchViewModel? {
        didSet { performSearch() }
    }

    private(set) var searchDateType: SearchDateType?

    func open(_ searchDateType: SearchDateType?) {
        self.searchDateType = searchDateType
        performSearch()
    }

    /// Returns the period only once. Otherwise opening the same link again would not count as a change.
    func take() -> SearchDateType? {
        defer { searchDateType = nil }
        return searchDateType
    }

    private func performSearch() {
        guard let searchViewModel, let searchDateType = take() else { return }
        searchViewModel.searchDateType = searchDateType
        searchViewModel.search()
    }
}
