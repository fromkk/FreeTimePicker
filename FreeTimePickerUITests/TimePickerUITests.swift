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
