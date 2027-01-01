//
//  UpcomingFreeTimesTests.swift
//  CoreTests
//
//  Created by Kazuya Ueoka on 2027/01/01.
//  Copyright © 2027 fromKK. All rights reserved.
//

@testable import Core
import XCTest

final class UpcomingFreeTimesTests: XCTestCase {
    func testLeavesOutDaysWithoutFreeTime() {
        let busyMonday = EventEntity(title: "busy", startDate: at(8), endDate: at(21), isAllDay: false)
        let freeTimes = timeline(events: [busyMonday], now: at(7))[0].freeTimes
        XCTAssertEqual(freeTimes.next, DateInterval(start: at(9, day: 29), end: at(20, day: 29)))
        // Friday is New Year's Day, then comes the weekend.
        XCTAssertEqual(freeTimes.days.prefix(4).map(\.range.start), [at(9, day: 29), at(9, day: 30), at(9, day: 31), at(9, day: 35)])
        XCTAssertEqual(freeTimes.days.last?.range.start, at(9, day: 39))
    }

    func testChangesOnlyWhenFreeTimeGetsShorter() {
        let meeting = EventEntity(title: "meeting", startDate: at(10, 30), endDate: at(18), isAllDay: false)
        let timeline = timeline(events: [meeting], now: at(7, 10))
        // The morning is free until less than one hour is left, and the evening until 19:00.
        XCTAssertEqual(timeline.prefix(5).map(\.date), [at(7, 10), at(9), at(9, 15), at(9, 30), at(18)])
        XCTAssertEqual(timeline.prefix(5).map(\.freeTimes.next?.start), [at(9), at(9, 15), at(9, 30), at(18), at(18, 15)])
        XCTAssertEqual(timeline.first { $0.date == at(19) }?.freeTimes.next?.start, at(9, day: 29))
    }

    func testEmptyWhenNothingIsFree() {
        let trip = EventEntity(title: "trip", startDate: at(0), endDate: at(23, day: 60), isAllDay: false)
        let timeline = timeline(events: [trip], now: at(7))
        XCTAssertEqual(timeline.count, 1)
        XCTAssertNil(timeline[0].freeTimes.next)
    }

    func testPeriodThatContainsADate() {
        XCTAssertEqual(SearchDateType.period(containing: at(9, day: 30), now: at(7)), .thisWeek)
        XCTAssertEqual(SearchDateType.period(containing: at(9, day: 36), now: at(7)), .nextWeek)
        XCTAssertEqual(SearchDateType.period(containing: at(9, day: 44), now: at(7)), .nextMonth)
    }

    /// Days after 31 are in January. 2026-12-28 is a Monday.
    private func at(_ hour: Int, _ minute: Int = 0, day: Int = 28) -> Date {
        DateCreator.create(year: 2026, month: 12, day: day, hour: hour, minute: minute)
    }

    /// Searches 9:00-20:00 for at least one hour of free time.
    private func timeline(events: [EventEntity], now: Date) -> [(date: Date, freeTimes: UpcomingFreeTimes)] {
        let conditions = SearchConditions(startTime: at(9), endTime: at(20), minFreeTime: 60 * 60, transitTime: 0, ignoreWeekends: true, ignoreNationalHolidays: true, ignoreAllDay: true)
        return UpcomingFreeTimes.timeline(with: conditions, in: events, now: now, usesNationalHolidays: true)
    }
}
