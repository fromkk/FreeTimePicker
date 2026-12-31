//
//  TimePickerUITests.swift
//  TimePickerUITests
//
//  Created by Kazuya Ueoka on 2020/02/06.
//  Copyright © 2020 fromKK. All rights reserved.
//

import XCTest

class TimePickerUITests: XCTestCase {
    private var application: XCUIApplication!
    private var list: FreeTimeListPageObjects!

    override func setUp() {
        continueAfterFailure = false
        application = XCUIApplication()
        application.launch()
        list = FreeTimeListPageObjects(application: application)
        allowCalendarAccess()
    }

    /// The system asks only after the button in the app is tapped, and only once for each installation.
    private func allowCalendarAccess() {
        guard list.permissionButton.waitForExistence(timeout: 5) else { return }
        takeScreenShot("permission")
        list.permissionButton.tap()

        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let titles = ["Allow Full Access", "フルアクセスを許可"]
        let allowButton = springboard.alerts.buttons.matching(NSPredicate(format: "label IN %@", titles)).firstMatch
        XCTAssertTrue(allowButton.waitForExistence(timeout: 5))
        allowButton.tap()
    }

    func testSelectAndCopy() {
        XCTAssertTrue(list.conditionsButton.waitForExistence(timeout: 10))
        list.tapNextWeek()

        let row = list.freeTimeRows.firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        XCTAssertFalse(list.copyButton.exists)
        row.tap()
        XCTAssertTrue(list.message.waitForExistence(timeout: 5))
        XCTAssertTrue(row.isSelected)
        takeScreenShot("selected")

        let copyTitle = list.copyButton.label
        list.copyButton.tap()
        expectation(for: NSPredicate(format: "label != %@", copyTitle), evaluatedWith: list.copyButton)
        waitForExpectations(timeout: 5)
        XCTAssertTrue(list.shareButton.isHittable)

        row.tap()
        XCTAssertTrue(list.message.waitForNonExistence(timeout: 5))
    }

    /// The bar with the text to send must not cover the end of the list, whatever its height is.
    func testLastRowCanBeTappedAboveTheBar() {
        XCTAssertTrue(list.conditionsButton.waitForExistence(timeout: 10))
        list.tapNextWeek()
        XCTAssertTrue(list.freeTimeRows.firstMatch.waitForExistence(timeout: 5))

        // Nothing is selected, then one time is selected.
        assertLastRowTogglesAtTheBottom()
        assertLastRowTogglesAtTheBottom()

        // The bar is at its highest with four lines.
        select(4)
        takeScreenShot("four selected")
        assertLastRowTogglesAtTheBottom()
    }

    private func assertLastRowTogglesAtTheBottom(file: StaticString = #file, line: UInt = #line) {
        for _ in 0 ..< 4 {
            list.scroll(down: true)
        }
        let rows = list.freeTimeRows
        let row = rows.element(boundBy: rows.count - 1)
        let wasSelected = row.isSelected
        // Taps near the lower edge by position, because tapping the element could scroll it into view.
        row.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.9)).tap()
        expectation(for: NSPredicate(format: "isSelected == %@", NSNumber(value: !wasSelected)), evaluatedWith: row)
        waitForExpectations(timeout: 3) { error in
            XCTAssertNil(error, "The last row did not react to the tap", file: file, line: line)
        }
    }

    private func select(_ count: Int) {
        var scrollsDown = false
        for _ in 0 ..< 20 {
            let selected = list.message.exists ? list.message.label.components(separatedBy: "\n").count : 0
            guard selected < count else { return }
            if let row = list.freeTimeRows.allElementsBoundByIndex.first(where: { !$0.isSelected && $0.isHittable && !isCovered($0) }) {
                row.tap()
            } else {
                list.scroll(down: scrollsDown)
                scrollsDown.toggle()
            }
        }
        XCTFail("Could not select \(count) times")
    }

    /// Whether the bar covers a part of the row. On wide screens the text is beside the list.
    private func isCovered(_ row: XCUIElement) -> Bool {
        guard list.message.exists else { return false }
        let message = list.message.frame
        return message.minX < row.frame.maxX && row.frame.maxY > message.minY
    }

    func testConditionsChangeTheList() {
        XCTAssertTrue(list.conditionsButton.waitForExistence(timeout: 10))
        list.tapNextWeek()
        XCTAssertTrue(list.freeTimeRows.firstMatch.waitForExistence(timeout: 5))
        let firstDay = list.dayTitles.firstMatch
        let title = firstDay.label

        toggleWeekends()
        takeScreenShot("weekends included")
        // The week starts on Sunday, which appears before Monday.
        XCTAssertNotEqual(firstDay.label, title)

        // The conditions are saved, so put them back for the next test.
        toggleWeekends()
        XCTAssertEqual(firstDay.label, title)
    }

    private func toggleWeekends() {
        list.conditionsButton.tap()
        XCTAssertTrue(list.weekendsSwitch.waitForExistence(timeout: 5))
        list.weekendsSwitch.tap()
        takeScreenShot("conditions")
        list.doneButton.tap()
        XCTAssertTrue(list.doneButton.waitForNonExistence(timeout: 5))
    }
}
