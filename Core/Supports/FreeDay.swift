//
//  FreeDay.swift
//  Core
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

import Foundation

/// The free times of one day.
public struct FreeDay: Identifiable, Equatable {
    /// The hours that were searched.
    public let range: DateInterval
    public let freeTimes: [DateInterval]
    /// Set when the day was skipped because it is a national holiday.
    public let holidayName: String?

    public var id: Date { range.start }

    public init(range: DateInterval, freeTimes: [DateInterval], holidayName: String? = nil) {
        self.range = range
        self.freeTimes = freeTimes
        self.holidayName = holidayName
    }

    /// Skipped weekends are left out. Skipped national holidays are included with their name.
    public static func find(with conditions: SearchConditions, in events: [EventEntity], from: Date, to: Date, now: Date = Date(), usesNationalHolidays: Bool = JapaneseHolidays.isAvailable) -> [FreeDay] {
        let calculator = EventDateCalculator()
        return calculator.split(from: from, to: to, startTime: conditions.startTime, endTime: conditions.endTime).compactMap { start, end in
            guard start < end, !(conditions.ignoreWeekends && start.isHoliday()) else { return nil }
            let range = DateInterval(start: start, end: end)

            if usesNationalHolidays, conditions.ignoreNationalHolidays, let name = JapaneseHolidays.name(for: start) {
                return FreeDay(range: range, freeTimes: [], holidayName: name)
            }

            let freeTimes = FreeTimeFinder.find(
                with: calculator,
                in: events,
                from: start,
                to: start,
                startTime: start,
                endTime: end,
                freeTime: conditions.minFreeTime,
                transitTime: conditions.transitTime,
                ignoreAllDay: conditions.ignoreAllDay,
                ignoreHolidays: false,
                notBefore: now.roundedUp(toMinutes: 15)
            )
            return FreeDay(range: range, freeTimes: freeTimes.map { DateInterval(start: $0, end: $1) })
        }
    }
}
