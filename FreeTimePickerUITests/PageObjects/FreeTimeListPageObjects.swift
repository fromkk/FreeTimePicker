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
    var copyButton: XCUIElement { application.buttons["copyButton"] }
    var shareButton: XCUIElement { application.buttons["shareButton"] }
    var conditionsButton: XCUIElement { application.buttons["conditionsButton"] }
    var weekendsSwitch: XCUIElement { application.switches["weekendsToggle"].switches.firstMatch }
    var doneButton: XCUIElement { application.buttons["doneButton"] }

    func tapNextWeek() {
        periods.element(boundBy: 1).tap()
    }
}
