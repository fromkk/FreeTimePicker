//
//  SearchViewModelTests.swift
//  FreeTimePickerTests
//
//  Created by Kazuya Ueoka on 2027/01/01.
//  Copyright © 2027 fromKK. All rights reserved.
//

import Combine
import Core
@testable import Pity
import XCTest

@MainActor
final class SearchViewModelTests: XCTestCase {
    private let suiteName = "SearchViewModelTests"
    private var originalDefaults: UserDefaults!
    private var repository: EventRepositorySpy!
    private var viewModel: SearchViewModel!

    override func setUp() async throws {
        originalDefaults = SearchParametersStore.userDefaults
        let userDefaults = UserDefaults(suiteName: suiteName)!
        userDefaults.removePersistentDomain(forName: suiteName)
        SearchParametersStore.userDefaults = userDefaults

        repository = EventRepositorySpy()
        repository.stubbedFetchResult = Just([]).eraseToAnyPublisher()
        viewModel = SearchViewModel(eventRepository: repository)
    }

    override func tearDown() async throws {
        SearchParametersStore.userDefaults = originalDefaults
        UserDefaults().removePersistentDomain(forName: suiteName)
    }

    func testIsValid() {
        XCTAssertFalse(viewModel.isValid, "no period")
        viewModel.searchDateType = .tomorrow
        XCTAssertTrue(viewModel.isValid)

        viewModel.toTime = viewModel.fromTime?.addingTimeInterval(2 * 60 * 60)
        XCTAssertTrue(viewModel.isValid, "one hour with 30 minutes before and after fits exactly")
        viewModel.toTime = viewModel.fromTime?.addingTimeInterval(2 * 60 * 60 - 60)
        XCTAssertFalse(viewModel.isValid)
    }

    func testIsValidWithCustomDates() {
        viewModel.searchDateType = .custom
        XCTAssertFalse(viewModel.isValid, "no dates")
        viewModel.customStartDate = Date()
        viewModel.customEndDate = Date()
        XCTAssertTrue(viewModel.isValid)
        viewModel.customEndDate = Date(timeIntervalSinceNow: -24 * 60 * 60)
        XCTAssertFalse(viewModel.isValid)
    }

    func testSearchesOnlyWhenAsked() {
        viewModel.searchDateType = .tomorrow
        viewModel.ignoreHolidays = false
        XCTAssertEqual(repository.invokedFetchCount, 0)

        viewModel.search()
        XCTAssertEqual(repository.invokedFetchCount, 1)
        XCTAssertTrue(viewModel.hasResults)
        XCTAssertFalse(viewModel.noResults)
        XCTAssertEqual(viewModel.result.count, 1)

        viewModel.searchDateType = .nextWeek
        XCTAssertEqual(repository.invokedFetchCount, 1)
    }

    func testLinkSearchesOnceTheScreenIsReady() {
        let handler = SearchDateTypeHandler()
        handler.open(.tomorrow)
        XCTAssertEqual(repository.invokedFetchCount, 0)

        handler.searchViewModel = viewModel
        XCTAssertEqual(viewModel.searchDateType, .tomorrow)
        XCTAssertEqual(repository.invokedFetchCount, 1)

        handler.open(.tomorrow)
        XCTAssertEqual(repository.invokedFetchCount, 2, "the same link works again")
    }

    func testLinkIsTakenOnce() {
        let handler = SearchDateTypeHandler()
        handler.open(.nextWeek)
        XCTAssertEqual(handler.take(), .nextWeek)
        XCTAssertNil(handler.take())
    }
}
