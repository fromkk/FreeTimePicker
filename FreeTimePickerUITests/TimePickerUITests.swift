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
        // Ads come and go, and need a network.
        application.launchEnvironment["UITest"] = "1"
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

    func testSelectAllAndClear() {
        XCTAssertTrue(list.conditionsButton.waitForExistence(timeout: 10))
        list.tapNextWeek()
        XCTAssertTrue(list.freeTimeRows.firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(list.selectAllButton.isEnabled)
        XCTAssertFalse(list.clearSelectionButton.exists)

        // Both actions are available while only some times are selected.
        list.freeTimeRows.firstMatch.tap()
        XCTAssertTrue(list.clearSelectionButton.waitForExistence(timeout: 5))
        XCTAssertTrue(list.selectAllButton.isEnabled)
        takeScreenShot("one selected")

        list.selectAllButton.tap()
        expectation(for: NSPredicate(format: "isEnabled == NO"), evaluatedWith: list.selectAllButton)
        waitForExpectations(timeout: 5)
        XCTAssertTrue(list.freeTimeRows.allElementsBoundByIndex.allSatisfy(\.isSelected))
        takeScreenShot("all selected")

        list.clearSelectionButton.tap()
        XCTAssertTrue(list.message.waitForNonExistence(timeout: 5))
        XCTAssertFalse(list.clearSelectionButton.exists)
        XCTAssertTrue(list.selectAllButton.isEnabled)
        XCTAssertFalse(list.freeTimeRows.allElementsBoundByIndex.contains(where: \.isSelected))
    }

    func testOtherPeriodsCanBeChosen() {
        XCTAssertTrue(list.conditionsButton.waitForExistence(timeout: 10))
        XCTAssertEqual(list.periods.count, 5)
        list.tapNextMonth()
        XCTAssertTrue(list.freeTimeRows.firstMatch.waitForExistence(timeout: 5))
        takeScreenShot("next month")
        XCTAssertEqual(list.datePickers.count, 0)

        list.tapCustom()
        XCTAssertTrue(list.datePickers.element(boundBy: 1).waitForExistence(timeout: 5))
        XCTAssertTrue(list.freeTimeRows.firstMatch.waitForExistence(timeout: 5))
        takeScreenShot("custom")
    }

    func testSameLinkCanBeOpenedAgain() {
        XCTAssertTrue(list.conditionsButton.waitForExistence(timeout: 10))
        let tomorrow = URL(string: "pity://search_date_type/2")!
        for _ in 0 ..< 2 {
            XCTAssertEqual(list.datePickers.count, 0)
            application.open(tomorrow)
            XCTAssertTrue(list.datePickers.firstMatch.waitForExistence(timeout: 10))
            XCTAssertTrue(list.periods.element(boundBy: 4).isSelected)
            list.tapNextWeek()
            XCTAssertTrue(list.datePickers.firstMatch.waitForNonExistence(timeout: 5))
        }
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

    func testBarCountsTheTimesThatDoNotFit() throws {
        XCTAssertTrue(list.conditionsButton.waitForExistence(timeout: 10))
        list.tapNextWeek()
        XCTAssertTrue(list.freeTimeRows.firstMatch.waitForExistence(timeout: 5))
        select(4)
        XCTAssertFalse(list.moreMessage.exists)
        let top = list.message.frame.minY
        let isWide = list.message.frame.minX > list.freeTimeRows.firstMatch.frame.maxX

        select(5)
        takeScreenShot("five selected")
        try XCTSkipIf(isWide, "The text beside the list shows every time")
        XCTAssertTrue(list.moreMessage.label.contains("2"), list.moreMessage.label)
        XCTAssertEqual(list.message.label.components(separatedBy: "\n").count, 3)
        XCTAssertLessThan(list.moreMessage.frame.maxY, list.copyButton.frame.minY)
        XCTAssertGreaterThanOrEqual(list.message.frame.minY, top - 1, "The bar is higher than with four times")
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
        // Goes through the whole list in each direction, because only a few rows fit above the bar with larger text.
        var scrolls = 0
        for _ in 0 ..< 60 {
            let shown = list.message.exists ? list.message.label.components(separatedBy: "\n").count : 0
            let more = list.moreMessage.exists ? Int(list.moreMessage.label.filter(\.isNumber)) ?? 0 : 0
            let selected = shown + more
            guard selected < count else { return }
            if let row = list.freeTimeRows.allElementsBoundByIndex.first(where: { !$0.isSelected && $0.isHittable && !isCovered($0) }) {
                row.tap()
            } else {
                list.scroll(down: (scrolls / 8).isMultiple(of: 2) == false)
                scrolls += 1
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

    func testCalendarCanBeExcluded() {
        XCTAssertTrue(list.conditionsButton.waitForExistence(timeout: 10))
        list.conditionsButton.tap()
        XCTAssertTrue(list.calendarsRow.waitForExistence(timeout: 5))
        let summary = list.calendarsRow.label

        toggleFirstCalendar(isOn: false)
        XCTAssertNotEqual(list.calendarsRow.label, summary)
        takeScreenShot("calendar excluded")

        // The conditions are saved, so put them back for the next test.
        toggleFirstCalendar(isOn: true)
        XCTAssertEqual(list.calendarsRow.label, summary)
    }

    private func toggleFirstCalendar(isOn: Bool) {
        list.calendarsRow.tap()
        let calendar = list.calendarSwitches.firstMatch
        XCTAssertTrue(calendar.waitForExistence(timeout: 5))
        calendar.switches.firstMatch.tap()
        XCTAssertEqual(calendar.value as? String, isOn ? "1" : "0")
        takeScreenShot("calendars")
        list.backButton.tap()
        XCTAssertTrue(list.calendarsRow.waitForExistence(timeout: 5))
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
