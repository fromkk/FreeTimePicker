//
//  CustomPeriod.swift
//  Core
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

import Foundation

/// A period with a first and a last day. Changing one day moves the other when they would no longer fit.
public struct CustomPeriod: Equatable {
    /// Keeps the list at a length that can be searched and read.
    public static let maximumDays = 92

    public var firstDay: Date {
        didSet {
            firstDay = calendar.startOfDay(for: firstDay)
            lastDay = min(max(lastDay, firstDay), lastDays.upperBound)
        }
    }

    public var lastDay: Date {
        didSet { lastDay = calendar.startOfDay(for: lastDay) }
    }

    private let calendar: Calendar

    public init(firstDay: Date, lastDay: Date, calendar: Calendar = .current) {
        self.calendar = calendar
        self.firstDay = calendar.startOfDay(for: firstDay)
        self.lastDay = max(calendar.startOfDay(for: lastDay), self.firstDay)
    }

    /// Two weeks from today.
    public init(now: Date = Date(), calendar: Calendar = .current) {
        self.init(firstDay: now, lastDay: calendar.date(byAdding: .day, value: 13, to: now)!, calendar: calendar)
    }

    /// The days that can be chosen as the last day.
    public var lastDays: ClosedRange<Date> {
        firstDay ... calendar.date(byAdding: .day, value: Self.maximumDays - 1, to: firstDay)!
    }

    public var dates: SearchDateType.Dates {
        let nextDay = calendar.date(byAdding: .day, value: 1, to: lastDay)!
        return (firstDay, nextDay.addingTimeInterval(-1))
    }
}
