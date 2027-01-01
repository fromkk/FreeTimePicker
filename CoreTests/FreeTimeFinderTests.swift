//
//  FreeTimeFinderTests.swift
//  CoreTests
//
//  Created by Kazuya Ueoka on 2020/02/14.
//  Copyright © 2020 fromKK. All rights reserved.
//

@testable import Core
import XCTest

final class FreeTimeFinderTests: XCTestCase {
    func testFind() {
        XCTContext.runActivity(named: "one event one day, no transit time") { (_) in
            let calculator = EventDateCalculator()
            let entities: [EventEntity] = [
                .init(title: "hoge", startDate: DateCreator.create(year: 2020, month: 2, day: 20, hour: 15, minute: 0), endDate: DateCreator.create(year: 2020, month: 2, day: 20, hour: 16, minute: 0), isAllDay: false)
            ]
            let from = DateCreator.create(year: 2020, month: 2, day: 20, hour: 10, minute: 0)
            let to = DateCreator.create(year: 2020, month: 2, day: 20, hour: 20, minute: 0)
            let result = FreeTimeFinder.find(with: calculator, in: entities, from: from, to: to, startTime: from, endTime: to, freeTime: 60 * 60, transitTime: 0, ignoreAllDay: false, ignoreHolidays: true)
            XCTAssertEqual(result.count, 2)
            XCTAssertEqual(result[0].0, from)
            XCTAssertEqual(result[0].1, entities[0].startDate)
            XCTAssertEqual(result[1].0, entities[0].endDate)
            XCTAssertEqual(result[1].1, to)
        }

        XCTContext.runActivity(named: "two events one day, no transit time") { (_) in
            let calculator = EventDateCalculator()
            let entities: [EventEntity] = [
                .init(title: "hoge", startDate: DateCreator.create(year: 2020, month: 2, day: 20, hour: 11, minute: 0), endDate: DateCreator.create(year: 2020, month: 2, day: 20, hour: 12, minute: 0), isAllDay: false),
                .init(title: "hoge", startDate: DateCreator.create(year: 2020, month: 2, day: 20, hour: 15, minute: 0), endDate: DateCreator.create(year: 2020, month: 2, day: 20, hour: 16, minute: 0), isAllDay: false)
            ]
            let from = DateCreator.create(year: 2020, month: 2, day: 20, hour: 10, minute: 0)
            let to = DateCreator.create(year: 2020, month: 2, day: 20, hour: 20, minute: 0)
            let result = FreeTimeFinder.find(with: calculator, in: entities, from: from, to: to, startTime: from, endTime: to, freeTime: 60 * 60, transitTime: 0, ignoreAllDay: false, ignoreHolidays: true)
            XCTAssertEqual(result.count, 3)
            XCTAssertEqual(result[0].0, from)
            XCTAssertEqual(result[0].1, entities[0].startDate)
            XCTAssertEqual(result[1].0, entities[0].endDate)
            XCTAssertEqual(result[1].1, entities[1].startDate)
            XCTAssertEqual(result[2].0, entities[1].endDate)
            XCTAssertEqual(result[2].1, to)
        }

        XCTContext.runActivity(named: "one event one day, has transit time") { (_) in
            let calculator = EventDateCalculator()
            let entities: [EventEntity] = [
                .init(title: "hoge", startDate: DateCreator.create(year: 2020, month: 2, day: 20, hour: 15, minute: 0), endDate: DateCreator.create(year: 2020, month: 2, day: 20, hour: 16, minute: 0), isAllDay: false)
            ]
            let from = DateCreator.create(year: 2020, month: 2, day: 20, hour: 10, minute: 0)
            let to = DateCreator.create(year: 2020, month: 2, day: 20, hour: 20, minute: 0)
            let transitTime: TimeInterval = 30 * 60
            let result = FreeTimeFinder.find(with: calculator, in: entities, from: from, to: to, startTime: from, endTime: to, freeTime: 60 * 60, transitTime: transitTime, ignoreAllDay: false, ignoreHolidays: true)
            XCTAssertEqual(result.count, 2)
            XCTAssertEqual(result[0].0, from.addingTimeInterval(transitTime))
            XCTAssertEqual(result[0].1, entities[0].startDate.addingTimeInterval(-transitTime))
            XCTAssertEqual(result[1].0, entities[0].endDate.addingTimeInterval(transitTime))
            XCTAssertEqual(result[1].1, to.addingTimeInterval(-transitTime))
        }

        XCTContext.runActivity(named: "two events one day, has transit time") { (_) in
            let calculator = EventDateCalculator()
            let entities: [EventEntity] = [
                .init(title: "hoge", startDate: DateCreator.create(year: 2020, month: 2, day: 20, hour: 11, minute: 0), endDate: DateCreator.create(year: 2020, month: 2, day: 20, hour: 12, minute: 0), isAllDay: false),
                .init(title: "hoge", startDate: DateCreator.create(year: 2020, month: 2, day: 20, hour: 15, minute: 0), endDate: DateCreator.create(year: 2020, month: 2, day: 20, hour: 16, minute: 0), isAllDay: false)
            ]
            let from = DateCreator.create(year: 2020, month: 2, day: 20, hour: 10, minute: 0)
            let to = DateCreator.create(year: 2020, month: 2, day: 20, hour: 20, minute: 0)
            let transitTime: TimeInterval = 30 * 60
            let result = FreeTimeFinder.find(with: calculator, in: entities, from: from, to: to, startTime: from, endTime: to, freeTime: 60 * 60, transitTime: transitTime, ignoreAllDay: false, ignoreHolidays: true)
            XCTAssertEqual(result.count, 2)
            XCTAssertEqual(result[0].0, entities[0].endDate.addingTimeInterval(transitTime))
            XCTAssertEqual(result[0].1, entities[1].startDate.addingTimeInterval(-transitTime))
            XCTAssertEqual(result[1].0, entities[1].endDate.addingTimeInterval(transitTime))
            XCTAssertEqual(result[1].1, to.addingTimeInterval(-transitTime))
        }

        XCTContext.runActivity(named: "ignoreAllDay") { (_) in
            let calculator = EventDateCalculator()
            let entities: [EventEntity] = [
                .init(title: "hoge", startDate: DateCreator.create(year: 2020, month: 2, day: 20, hour: 15, minute: 0), endDate: DateCreator.create(year: 2020, month: 2, day: 20, hour: 16, minute: 0), isAllDay: true)
            ]
            let from = DateCreator.create(year: 2020, month: 2, day: 20, hour: 10, minute: 0)
            let to = DateCreator.create(year: 2020, month: 2, day: 20, hour: 20, minute: 0)
            let result = FreeTimeFinder.find(with: calculator, in: entities, from: from, to: to, startTime: from, endTime: to, freeTime: 60 * 60, transitTime: 0, ignoreAllDay: true, ignoreHolidays: false)
            XCTAssertEqual(result.count, 1)
            XCTAssertEqual(result[0].0, from)
            XCTAssertEqual(result[0].1, to)
        }

        XCTContext.runActivity(named: "ignoreHoliday") { (_) in
            let calculator = EventDateCalculator()
            let entities: [EventEntity] = [
                .init(title: "hoge", startDate: DateCreator.create(year: 2020, month: 2, day: 22, hour: 15, minute: 0), endDate: DateCreator.create(year: 2020, month: 2, day: 22, hour: 16, minute: 0), isAllDay: true)
            ]
            let from = DateCreator.create(year: 2020, month: 2, day: 22, hour: 10, minute: 0)
            let to = DateCreator.create(year: 2020, month: 2, day: 22, hour: 20, minute: 0)
            let result = FreeTimeFinder.find(with: calculator, in: entities, from: from, to: to, startTime: from, endTime: to, freeTime: 60 * 60, transitTime: 0, ignoreAllDay: true, ignoreHolidays: true)
            XCTAssertEqual(result.count, 0)
        }
    }

    // MARK: - Overlapping events

    func testShorterEventInsideLongerEvent() {
        assertFreeTimes(events: [event(10, 15), event(11, 12)], expected: [(at(9), at(10)), (at(15), at(20))])
    }

    func testFreeTimeAfterNestedEventStartsAtLatestEnd() {
        assertFreeTimes(events: [event(10, 15), event(11, 12), event(17, 18)], expected: [(at(9), at(10)), (at(15), at(17)), (at(18), at(20))])
    }

    func testPartiallyOverlappingEvents() {
        assertFreeTimes(events: [event(10, 13), event(12, 15)], expected: [(at(9), at(10)), (at(15), at(20))])
    }

    func testUnsortedEvents() {
        assertFreeTimes(events: [event(17, 18), event(11, 12), event(10, 15)], expected: [(at(9), at(10)), (at(15), at(17)), (at(18), at(20))])
    }

    func testOverlappingEventsWithTransitTime() {
        assertFreeTimes(events: [event(10, 15), event(11, 12)], transitTime: 30 * 60, expected: [(at(15, 30), at(19, 30))])
    }

    // MARK: - Events crossing the search range

    func testEventContinuingFromBeforeRange() {
        assertFreeTimes(events: [event(7, 11), event(8, 10)], expected: [(at(11), at(20))])
    }

    func testEventContinuingFromPreviousDay() {
        let overnight = EventEntity(title: "overnight", startDate: at(22, day: 19), endDate: at(11), isAllDay: false)
        assertFreeTimes(events: [overnight, event(9, 10)], expected: [(at(11), at(20))])
    }

    func testEventCrossingEndOfRange() {
        assertFreeTimes(events: [event(18, 22), event(19, 20)], expected: [(at(9), at(18))])
    }

    func testEventCoveringWholeRange() {
        assertFreeTimes(events: [event(8, 21), event(10, 11)], expected: [])
    }

    func testEventsTouchingRangeBoundaries() {
        assertFreeTimes(events: [event(8, 9), event(20, 21)], expected: [(at(9), at(20))])
    }

    // MARK: - Helpers

    private func at(_ hour: Int, _ minute: Int = 0, day: Int = 20) -> Date {
        DateCreator.create(year: 2020, month: 2, day: day, hour: hour, minute: minute)
    }

    private func event(_ startHour: Int, _ endHour: Int) -> EventEntity {
        .init(title: "event", startDate: at(startHour), endDate: at(endHour), isAllDay: false)
    }

    /// Searches 9:00-20:00 on 2020-02-20 for at least one hour of free time.
    private func assertFreeTimes(events: [EventEntity], transitTime: TimeInterval = 0, expected: [(Date, Date)], file: StaticString = #file, line: UInt = #line) {
        let result = FreeTimeFinder.find(with: EventDateCalculator(), in: events, from: at(9), to: at(20), startTime: at(9), endTime: at(20), freeTime: 60 * 60, transitTime: transitTime, ignoreAllDay: false, ignoreHolidays: true)
        XCTAssertEqual(result.map { $0.0 }, expected.map { $0.0 }, "start dates", file: file, line: line)
        XCTAssertEqual(result.map { $0.1 }, expected.map { $0.1 }, "end dates", file: file, line: line)
    }
}
