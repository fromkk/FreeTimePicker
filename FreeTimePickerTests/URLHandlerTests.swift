//
//  URLHandlerTests.swift
//  FreeTimePickerTests
//
//  Created by Kazuya Ueoka on 2027/01/01.
//  Copyright © 2027 fromKK. All rights reserved.
//

import Core
@testable import Pity
import XCTest

final class URLHandlerTests: XCTestCase {
    func testOpensPeriods() {
        XCTAssertEqual(period("pity://search_date_type/1"), .today)
        XCTAssertEqual(period("freetimepicker://search_date_type/4"), .nextWeek)
        XCTAssertEqual(period("pity://search_date_type/7"), .custom)
    }

    func testIgnoresUnknownLinks() {
        for link in [
            "pity://search_date_type",
            "pity://search_date_type/",
            "pity://search_date_type/0",
            "pity://search_date_type/-1",
            "pity://search_date_type/\(Int.min)",
            "pity://search_date_type/8",
            "pity://search_date_type/today",
            "pity://other/1",
            "https://search_date_type/1"
        ] {
            XCTAssertNil(period(link), link)
        }
    }

    private func period(_ link: String) -> SearchDateType? {
        guard case let .searchDateType(period) = URLHandler.handle(URL(string: link)!) else { return nil }
        return period
    }
}
