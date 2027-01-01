//
//  FreeTimeFinder.swift
//  TimePicker
//
//  Created by Kazuya Ueoka on 2020/02/12.
//  Copyright © 2020 fromKK. All rights reserved.
//

import Foundation

public final class FreeTimeFinder {
    public typealias Result = [(Date, Date)]
    /// - Parameters:
    ///   - ignoreHolidays: Skips Saturdays and Sundays.
    ///   - ignoreNationalHolidays: Skips the national holidays of Japan.
    ///   - notBefore: Time before this date is not free. Pass the current time to leave out the past.
    public static func find(with calculator: EventDateCalculator, in events: [EventEntity], from: Date, to: Date, startTime: Date, endTime: Date, freeTime: TimeInterval, transitTime: TimeInterval, ignoreAllDay: Bool, ignoreHolidays: Bool, ignoreNationalHolidays: Bool = false, notBefore: Date? = nil) -> Result {
        let dates = calculator.split(from: from, to: to, startTime: startTime, endTime: endTime)
        let minFreeTime = freeTime + transitTime * 2

        var result: Result = []
        dates.forEach { start, end in
            if ignoreHolidays, start.isHoliday() {
                return
            }
            if ignoreNationalHolidays, JapaneseHolidays.name(for: start) != nil {
                return
            }

            let busyEvents = events.search(in: start, and: end)
                .filter { !(ignoreAllDay && $0.isAllDay) }
                .sorted { $0.startDate < $1.startDate }

            // The latest end date so far, because a longer event can outlast the events that start after it.
            var freeFrom = max(start, notBefore ?? start)
            for event in busyEvents {
                appendFreeTime(from: freeFrom, to: event.startDate, minFreeTime: minFreeTime, in: &result)
                freeFrom = max(freeFrom, event.endDate)
            }
            appendFreeTime(from: freeFrom, to: end, minFreeTime: minFreeTime, in: &result)
        }

        return result.map { adjust(dates: $0, withTransit: transitTime) }
    }

    private static func appendFreeTime(from: Date, to: Date, minFreeTime: TimeInterval, in result: inout Result) {
        guard from < to, from.distance(to: to) >= minFreeTime else { return }
        result.append((from, to))
    }

    private static func adjust(dates: (Date, Date), withTransit transitTime: TimeInterval) -> (Date, Date) {
        return (
            dates.0.addingTimeInterval(transitTime),
            dates.1.addingTimeInterval(-transitTime)
        )
    }
}
