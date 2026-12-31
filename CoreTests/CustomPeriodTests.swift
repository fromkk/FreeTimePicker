//
//  CustomPeriodTests.swift
//  CoreTests
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

@testable import Core
import XCTest

final class CustomPeriodTests: XCTestCase {
    func testStartsWithTwoWeeksFromToday() {
        let period = CustomPeriod(now: day(12, 31, year: 2026, hour: 23))
        XCTAssertEqual(period.firstDay, day(12, 31, year: 2026))
        XCTAssertEqual(period.lastDay, day(1, 13))
    }

    func testDatesIncludeTheWholeLastDay() {
        let dates = CustomPeriod(firstDay: day(1, 4), lastDay: day(1, 4)).dates
        XCTAssertEqual(dates.startDate, day(1, 4))
        XCTAssertEqual(dates.endDate, day(1, 5).addingTimeInterval(-1))
    }

    func testLastDayFollowsTheFirstDay() {
        var period = CustomPeriod(firstDay: day(1, 4), lastDay: day(1, 8))
        period.firstDay = day(1, 6, hour: 15)
        XCTAssertEqual(period.firstDay, day(1, 6))
        XCTAssertEqual(period.lastDay, day(1, 8))

        period.firstDay = day(1, 20)
        XCTAssertEqual(period.lastDay, day(1, 20))
    }

    func testLastDayStaysWithinTheMaximum() {
        var period = CustomPeriod(firstDay: day(6, 1), lastDay: day(6, 30))
        period.firstDay = day(1, 1)
        XCTAssertEqual(period.lastDay, day(4, 2))
        XCTAssertEqual(period.lastDays, day(1, 1) ... day(4, 2))
    }

    private func day(_ month: Int, _ day: Int, year: Int = 2027, hour: Int = 0) -> Date {
        DateCreator.create(year: year, month: month, day: day, hour: hour, minute: 0)
    }
}
