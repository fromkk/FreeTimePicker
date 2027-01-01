//
//  FreeTimeListModelTests.swift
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
final class FreeTimeListModelTests: XCTestCase {
    private let suiteName = "FreeTimeListModelTests"

    override func tearDown() async throws {
        UserDefaults().removePersistentDomain(forName: suiteName)
    }

    func testAllSelectedTimesAreSentWhenThePreviewIsShorter() throws {
        let repository = EventRepositorySpy()
        repository.stubbedFetchResult = Just([]).eraseToAnyPublisher()
        let store = SearchConditionsStore(userDefaults: try XCTUnwrap(UserDefaults(suiteName: suiteName)))
        let model = FreeTimeListModel(eventRepository: repository, conditionsStore: store)
        model.period = .nextMonth
        model.selectAll()

        let count = model.selection.count
        XCTAssertGreaterThan(count, 4)
        XCTAssertEqual(model.message, FreeTimeFormatter().message(for: Array(model.selection)))
        XCTAssertEqual(model.message.components(separatedBy: "\n").count, count, "one line for each time and nothing else")
        XCTAssertEqual(model.messagePreview.moreCount, count - 3)
        XCTAssertTrue(model.message.hasPrefix(model.messagePreview.text + "\n"))

        model.clearSelection()
        XCTAssertEqual(model.message, "")
        XCTAssertEqual(model.messagePreview, .empty)
    }
}
