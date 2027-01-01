//
//  FreeTimeListPageObjects.swift
//  FreeTimePickerUITests
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

import XCTest

struct FreeTimeListPageObjects: PageObjectRepresentable {
    private let application: XCUIApplication
    init(application: XCUIApplication) {
        self.application = application
    }

    var permissionButton: XCUIElement { application.buttons["permissionButton"] }
    var periods: XCUIElementQuery { application.segmentedControls.firstMatch.buttons }
    var freeTimeRows: XCUIElementQuery { application.buttons.matching(identifier: "freeTimeRow") }
    var dayTitles: XCUIElementQuery { application.staticTexts.matching(identifier: "dayTitle") }
    var message: XCUIElement { application.staticTexts["message"] }
    /// The number of the selected times that do not fit in the bar. Wide screens show all of them.
    var moreMessage: XCUIElement { application.staticTexts["moreMessage"] }
    var copyButton: XCUIElement { application.buttons["copyButton"] }
    var shareButton: XCUIElement { application.buttons["shareButton"] }
    var selectAllButton: XCUIElement { application.buttons["selectAllButton"] }
    var clearSelectionButton: XCUIElement { application.buttons["clearSelectionButton"] }
    var datePickers: XCUIElementQuery { application.datePickers }
    var conditionsButton: XCUIElement { application.buttons["conditionsButton"] }
    var weekendsSwitch: XCUIElement { application.switches["weekendsToggle"].switches.firstMatch }
    var calendarsRow: XCUIElement { application.buttons["calendarsRow"] }
    var calendarSwitches: XCUIElementQuery { application.switches.matching(identifier: "calendarToggle") }
    /// The system identifies the button since iOS 26, and does not always place it in the navigation bar.
    var backButton: XCUIElement {
        let button = application.buttons["BackButton"]
        return button.exists ? button : application.navigationBars.buttons.firstMatch
    }

    var doneButton: XCUIElement { application.buttons["doneButton"] }

    func tapNextWeek() {
        periods.element(boundBy: 1).tap()
    }

    func tapNextMonth() {
        periods.element(boundBy: 3).tap()
    }

    func tapCustom() {
        periods.element(boundBy: 4).tap()
    }

    /// Drags in the upper part of the list, because the bar can cover the middle of the screen.
    func scroll(down: Bool) {
        let list = application.collectionViews.firstMatch
        let lower = list.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45))
        let upper = list.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.2))
        (down ? lower : upper).press(forDuration: 0.05, thenDragTo: down ? upper : lower)
    }
}
