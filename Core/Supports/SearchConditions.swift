//
//  SearchConditions.swift
//  Core
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

import Foundation

public struct SearchConditions: Equatable {
    /// Only the hour and minute are used.
    public var startTime: Date
    /// Only the hour and minute are used.
    public var endTime: Date
    public var minFreeTime: TimeInterval
    public var transitTime: TimeInterval
    public var ignoreWeekends: Bool
    public var ignoreNationalHolidays: Bool
    public var ignoreAllDay: Bool
    /// Identifiers of the calendars whose events are not looked at. New calendars are included until the user excludes them.
    public var excludedCalendars: Set<String>

    public init(startTime: Date, endTime: Date, minFreeTime: TimeInterval, transitTime: TimeInterval, ignoreWeekends: Bool, ignoreNationalHolidays: Bool, ignoreAllDay: Bool, excludedCalendars: Set<String> = []) {
        self.startTime = startTime
        self.endTime = endTime
        self.minFreeTime = minFreeTime
        self.transitTime = transitTime
        self.ignoreWeekends = ignoreWeekends
        self.ignoreNationalHolidays = ignoreNationalHolidays
        self.ignoreAllDay = ignoreAllDay
        self.excludedCalendars = excludedCalendars
    }

    /// False when even a day without events is too short for the free time.
    public var canFindFreeTime: Bool {
        startTime.distance(to: endTime) >= minFreeTime + transitTime * 2
    }
}

/// Reads and writes the conditions with the keys that the app has used since 1.0.
public final class SearchConditionsStore {
    private let userDefaults: UserDefaults
    private let calculator = EventDateCalculator()

    public init(userDefaults: UserDefaults = .grouped) {
        self.userDefaults = userDefaults
    }

    public func load() -> SearchConditions {
        let ignoreWeekends = value(Bool.self, for: .ignoreHolidays) ?? true
        return SearchConditions(
            startTime: time(for: .fromTime, defaultMinutes: 9 * 60),
            endTime: time(for: .toTime, defaultMinutes: 22 * 60),
            minFreeTime: interval(for: .minFreeTimeDate, defaultMinutes: 60),
            transitTime: interval(for: .transitTimeDate, defaultMinutes: 30),
            ignoreWeekends: ignoreWeekends,
            // Follows the weekend setting until the user chooses, because 1.0 had one switch for days off.
            ignoreNationalHolidays: value(Bool.self, for: .ignoreNationalHolidays) ?? ignoreWeekends,
            ignoreAllDay: value(Bool.self, for: .ignoreAllDays) ?? true,
            excludedCalendars: Set(value([String].self, for: .excludedCalendars) ?? [])
        )
    }

    public func save(_ conditions: SearchConditions) {
        set(conditions.startTime, for: .fromTime)
        set(conditions.endTime, for: .toTime)
        set(date(minutes: Int(conditions.minFreeTime / 60)), for: .minFreeTimeDate)
        set(date(minutes: Int(conditions.transitTime / 60)), for: .transitTimeDate)
        set(conditions.ignoreWeekends, for: .ignoreHolidays)
        set(conditions.ignoreNationalHolidays, for: .ignoreNationalHolidays)
        set(conditions.ignoreAllDay, for: .ignoreAllDays)
        set(conditions.excludedCalendars.sorted(), for: .excludedCalendars)
    }

    private func value<T>(_: T.Type, for key: Constants.SearchParameterKeys) -> T? {
        userDefaults.object(forKey: key.rawValue) as? T
    }

    private func set(_ value: Any, for key: Constants.SearchParameterKeys) {
        userDefaults.set(value, forKey: key.rawValue)
    }

    /// The saved time moved to today, so that two saved times can be compared.
    private func time(for key: Constants.SearchParameterKeys, defaultMinutes: Int) -> Date {
        calculator.convert(value(Date.self, for: key) ?? date(minutes: defaultMinutes), to: Date())
    }

    /// Lengths are saved as a time of day, for example 1:30 for 90 minutes.
    private func interval(for key: Constants.SearchParameterKeys, defaultMinutes: Int) -> TimeInterval {
        let components = Calendar(identifier: .gregorian).dateComponents([.hour, .minute], from: value(Date.self, for: key) ?? date(minutes: defaultMinutes))
        return TimeInterval(components.hour! * 60 + components.minute!) * 60
    }

    private func date(minutes: Int) -> Date {
        Calendar(identifier: .gregorian).date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: Date())!
    }
}
