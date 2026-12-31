//
//  SearchConditionsStoreTests.swift
//  CoreTests
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

@testable import Core
import XCTest

final class SearchConditionsStoreTests: XCTestCase {
    private let suiteName = "SearchConditionsStoreTests"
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

    func testDefaults() {
        let conditions = SearchConditionsStore(userDefaults: userDefaults).load()
        XCTAssertEqual(time(conditions.startTime), [9, 0])
        XCTAssertEqual(time(conditions.endTime), [22, 0])
        XCTAssertEqual(conditions.minFreeTime, 60 * 60)
        XCTAssertEqual(conditions.transitTime, 30 * 60)
        XCTAssertTrue(conditions.ignoreWeekends)
        XCTAssertTrue(conditions.ignoreNationalHolidays)
        XCTAssertTrue(conditions.ignoreAllDay)
        XCTAssertEqual(conditions.excludedCalendars, [])
    }

    /// The literal keys guard the settings that people saved with earlier versions.
    func testReadsValuesOfEarlierVersions() {
        let prefix = "me.fromkk.FreeTimePicker."
        userDefaults.set(at(10, 15), forKey: prefix + "fromTime")
        userDefaults.set(at(18, 45), forKey: prefix + "toTime")
        userDefaults.set(at(1, 30), forKey: prefix + "minFreeTimeDate")
        userDefaults.set(at(0, 5), forKey: prefix + "transitTimeDate")
        userDefaults.set(false, forKey: prefix + "ignoreHolidays")
        userDefaults.set(false, forKey: prefix + "ignoreAllDays")

        let conditions = SearchConditionsStore(userDefaults: userDefaults).load()
        XCTAssertEqual(time(conditions.startTime), [10, 15])
        XCTAssertEqual(time(conditions.endTime), [18, 45])
        XCTAssertEqual(conditions.minFreeTime, 90 * 60)
        XCTAssertEqual(conditions.transitTime, 5 * 60)
        XCTAssertFalse(conditions.ignoreWeekends)
        XCTAssertFalse(conditions.ignoreNationalHolidays, "follows the old setting for days off")
        XCTAssertFalse(conditions.ignoreAllDay)
    }

    func testSaveAndLoad() {
        let store = SearchConditionsStore(userDefaults: userDefaults)
        var conditions = store.load()
        conditions.minFreeTime = 2 * 60 * 60
        conditions.transitTime = 0
        conditions.ignoreNationalHolidays = false
        conditions.excludedCalendars = ["family", "birthdays"]
        store.save(conditions)
        XCTAssertEqual(store.load(), conditions)

        conditions.excludedCalendars = []
        store.save(conditions)
        XCTAssertEqual(store.load(), conditions)
    }

    func testCanFindFreeTime() {
        var conditions = SearchConditionsStore(userDefaults: userDefaults).load()
        conditions.startTime = at(9)
        conditions.endTime = at(11)
        XCTAssertTrue(conditions.canFindFreeTime)
        conditions.endTime = at(10, 59)
        XCTAssertFalse(conditions.canFindFreeTime)
        conditions.endTime = at(0)
        XCTAssertFalse(conditions.canFindFreeTime)
    }

    private func at(_ hour: Int, _ minute: Int = 0) -> Date {
        DateCreator.create(year: 2020, month: 2, day: 20, hour: hour, minute: minute)
    }

    private func time(_ date: Date) -> [Int] {
        let components = Calendar(identifier: .gregorian).dateComponents([.hour, .minute], from: date)
        return [components.hour!, components.minute!]
    }
}
