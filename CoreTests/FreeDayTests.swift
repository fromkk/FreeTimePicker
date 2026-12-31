//
//  FreeDayTests.swift
//  CoreTests
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

@testable import Core
import XCTest

final class FreeDayTests: XCTestCase {
    /// 2026-12-28 is a Monday, and 2027-01-01 is a holiday on Friday.
    private let monday = DateCreator.create(year: 2026, month: 12, day: 28, hour: 0, minute: 0)

    func testSkipsWeekendsAndNamesHolidays() {
        let days = find(from: 0, to: 6)
        XCTAssertEqual(days.map(\.range.start), (0 ... 4).map { at(9, day: $0) })
        XCTAssertEqual(days.map(\.holidayName), [nil, nil, nil, nil, "元日"])
        XCTAssertEqual(days.map(\.freeTimes.count), [1, 1, 1, 1, 0])
    }

    func testKeepsWeekendsAndHolidaysWhenTheyAreNotExcluded() {
        let days = find(from: 0, to: 6) {
            $0.ignoreWeekends = false
            $0.ignoreNationalHolidays = false
        }
        XCTAssertEqual(days.count, 7)
        XCTAssertTrue(days.allSatisfy { $0.holidayName == nil && $0.freeTimes.count == 1 })
    }

    func testHolidaysAreFreeOutsideJapan() {
        XCTAssertEqual(find(from: 4, to: 4, usesNationalHolidays: false).map(\.freeTimes.count), [1])
    }

    func testLeavesOutPastTimeRoundedUpToQuarterHour() {
        let days = find(from: 0, to: 1, now: at(13, 1, day: 0))
        XCTAssertEqual(days[0].freeTimes, [DateInterval(start: at(13, 15, day: 0), end: at(20, day: 0))])
        XCTAssertEqual(days[1].freeTimes, [DateInterval(start: at(9, day: 1), end: at(20, day: 1))])
    }

    func testDayThatIsOverHasNoFreeTime() {
        XCTAssertEqual(find(from: 0, to: 0, now: at(21, day: 0)).map(\.freeTimes), [[]])
    }

    func testAllDayEvents() {
        let allDay = EventEntity(title: "all day", startDate: at(0, day: 0), endDate: at(23, 59, day: 0), isAllDay: true)
        XCTAssertEqual(find(from: 0, to: 0, events: [allDay]).map(\.freeTimes.count), [1])
        XCTAssertEqual(find(from: 0, to: 0, events: [allDay]) { $0.ignoreAllDay = false }.map(\.freeTimes.count), [0])
    }

    func testRangeThatEndsBeforeItStarts() {
        XCTAssertEqual(find(from: 0, to: 0) { $0.endTime = self.at(0, day: 0) }, [])
    }

    func testRoundedUp() {
        XCTAssertEqual(at(13, day: 0).roundedUp(toMinutes: 15), at(13, day: 0))
        XCTAssertEqual(at(13, day: 0).addingTimeInterval(1).roundedUp(toMinutes: 15), at(13, 15, day: 0))
        XCTAssertEqual(at(23, 50, day: 0).roundedUp(toMinutes: 15), at(0, day: 1))
    }

    private func at(_ hour: Int, _ minute: Int = 0, day: Int) -> Date {
        DateCreator.create(year: 2026, month: 12, day: 28 + day, hour: hour, minute: minute)
    }

    /// Searches 9:00-20:00 for at least one hour of free time.
    private func find(from: Int, to: Int, events: [EventEntity] = [], now: Date? = nil, usesNationalHolidays: Bool = true, change: (inout SearchConditions) -> Void = { _ in }) -> [FreeDay] {
        var conditions = SearchConditions(startTime: at(9, day: 0), endTime: at(20, day: 0), minFreeTime: 60 * 60, transitTime: 0, ignoreWeekends: true, ignoreNationalHolidays: true, ignoreAllDay: true)
        change(&conditions)
        return FreeDay.find(with: conditions, in: events, from: at(0, day: from), to: at(23, day: to), now: now ?? monday, usesNationalHolidays: usesNationalHolidays)
    }
}
