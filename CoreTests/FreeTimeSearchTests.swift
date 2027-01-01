//
//  FreeTimeSearchTests.swift
//  CoreTests
//
//  Created by Kazuya Ueoka on 2027/01/01.
//  Copyright © 2027 fromKK. All rights reserved.
//

import Combine
@testable import Core
import XCTest

final class FreeTimeSearchTests: XCTestCase {
    private let suiteName = "FreeTimeSearchTests"
    private var userDefaults: UserDefaults!

    override func setUp() {
        super.setUp()
        userDefaults = UserDefaults(suiteName: suiteName)
        userDefaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        userDefaults.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    func testLeavesOutBusyDaysAndPastHours() async throws {
        let busyTuesday = EventEntity(title: "busy", startDate: at(0, day: 15), endDate: at(23, 59, day: 15), isAllDay: false)
        let days = try await search(events: [busyTuesday]).days(in: .thisWeek)
        XCTAssertEqual(days.map(\.range.start), [14, 16, 17, 18].map { at(9, day: $0) })
        XCTAssertEqual(days.first?.freeTimes, [DateInterval(start: at(12, 45), end: at(21, 30))])
    }

    func testUsesTheSavedConditions() async throws {
        let store = SearchConditionsStore(userDefaults: userDefaults)
        var conditions = store.load()
        conditions.ignoreWeekends = false
        conditions.excludedCalendars = ["family"]
        store.save(conditions)

        let repository = EventRepositoryStub()
        let days = try await search(repository: repository).days(in: .thisWeek)
        XCTAssertEqual(days.last?.range.start, at(9, day: 19))
        XCTAssertEqual(repository.excludedCalendars, ["family"])
    }

    func testNextFreeTime() async throws {
        let meeting = EventEntity(title: "meeting", startDate: at(12), endDate: at(15), isAllDay: false)
        let next = try await search(events: [meeting]).next()
        XCTAssertEqual(next, DateInterval(start: at(15, 30), end: at(21, 30)))
    }

    func testNoNextFreeTime() async throws {
        let trip = EventEntity(title: "trip", startDate: at(0), endDate: at(0, day: 31), isAllDay: false)
        let next = try await search(events: [trip]).next()
        XCTAssertNil(next)
    }

    func testFailsWithoutAccess() async {
        do {
            _ = try await search(isGranted: false).next()
            XCTFail("Should fail")
        } catch {
            XCTAssertEqual(error as? FreeTimeSearch.Failure, .noAccess)
        }
    }

    /// 2026-12-14 is a Monday in a week without national holidays.
    private func at(_ hour: Int, _ minute: Int = 0, day: Int = 14) -> Date {
        DateCreator.create(year: 2026, month: 12, day: day, hour: hour, minute: minute)
    }

    /// Searches with the default conditions, as of 12:10 on Monday. They take 30 minutes of travel off both ends of a free time.
    private func search(events: [EventEntity] = [], repository: EventRepositoryStub? = nil, isGranted: Bool = true) -> FreeTimeSearch {
        FreeTimeSearch(
            permissionRepository: CalendarPermissionRepositoryStub(stubbedIsGranted: isGranted),
            eventRepository: repository ?? EventRepositoryStub(events: events),
            conditionsStore: SearchConditionsStore(userDefaults: userDefaults),
            now: { self.at(12, 10) }
        )
    }
}

private final class EventRepositoryStub: EventRepositoryProtocol {
    private let events: [EventEntity]
    private(set) var excludedCalendars: Set<String> = []

    init(events: [EventEntity] = []) {
        self.events = events
    }

    func fetch(startDate _: Date, endDate _: Date, ignoreAllDay _: Bool, excludedCalendars: Set<String>) -> AnyPublisher<[EventEntity], Never> {
        self.excludedCalendars = excludedCalendars
        return Just(events).eraseToAnyPublisher()
    }
}
