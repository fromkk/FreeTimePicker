//
//  UpcomingFreeTimes.swift
//  Core
//
//  Created by Kazuya Ueoka on 2027/01/01.
//  Copyright © 2027 fromKK. All rights reserved.
//

import Foundation

/// The free times of the next two weeks, as the widgets show them.
public struct UpcomingFreeTimes: Equatable {
    /// Only the days that have free time.
    public let days: [FreeDay]

    public var next: DateInterval? { days.first?.freeTimes.first }

    public init(days: [FreeDay]) {
        self.days = days
    }

    /// The dates whose events are needed.
    public static func dates(now: Date) -> SearchDateType.Dates {
        let lastDay = Calendar(identifier: .gregorian).date(byAdding: .day, value: 13, to: now)!
        return (now.startOfDay(), lastDay.endOfDay())
    }

    /// What to show from each date on, for one day. Dates on which nothing changes are left out.
    public static func timeline(with conditions: SearchConditions, in events: [EventEntity], now: Date, usesNationalHolidays: Bool = JapaneseHolidays.isAvailable) -> [(date: Date, freeTimes: UpcomingFreeTimes)] {
        let (from, to) = dates(now: now)
        func find(at date: Date) -> UpcomingFreeTimes {
            let days = FreeDay.find(with: conditions, in: events, from: max(from, date.startOfDay()), to: to, now: date, usesNationalHolidays: usesNationalHolidays)
            return UpcomingFreeTimes(days: days.filter { !$0.freeTimes.isEmpty })
        }

        var timeline = [(date: now, freeTimes: find(at: now))]
        // Free time starts at a quarter of an hour at the earliest, so that is when it gets shorter.
        let quarter: TimeInterval = 15 * 60
        for date in stride(from: now.roundedUp(toMinutes: 15), to: now.addingTimeInterval(24 * 60 * 60), by: quarter) where date > now {
            let freeTimes = find(at: date.addingTimeInterval(1))
            if freeTimes != timeline.last?.freeTimes {
                timeline.append((date, freeTimes))
            }
        }
        return timeline
    }
}
