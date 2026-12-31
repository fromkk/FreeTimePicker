//
//  JapaneseHolidays.swift
//  Core
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

import Foundation

/// National holidays of Japan, calculated from the rules in force since 2022.
public enum JapaneseHolidays {
    /// Whether the user's region uses these holidays.
    public static var isAvailable: Bool {
        Locale.current.region?.identifier == "JP"
    }

    /// The name of the holiday on the date, or nil when it is not a holiday.
    public static func name(for date: Date, timeZone: TimeZone = .current) -> String? {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        if let name = statutoryName(for: date, calendar: calendar) {
            return name
        }

        // A holiday on Sunday moves to the next day that is not a holiday.
        var previous = day(-1, from: date, calendar: calendar)
        while statutoryName(for: previous, calendar: calendar) != nil {
            if calendar.component(.weekday, from: previous) == 1 {
                return "振替休日"
            }
            previous = day(-1, from: previous, calendar: calendar)
        }

        // A day between two holidays is also a holiday.
        if statutoryName(for: day(-1, from: date, calendar: calendar), calendar: calendar) != nil,
            statutoryName(for: day(1, from: date, calendar: calendar), calendar: calendar) != nil {
            return "国民の休日"
        }
        return nil
    }

    private static func day(_ offset: Int, from date: Date, calendar: Calendar) -> Date {
        calendar.date(byAdding: .day, value: offset, to: date)!
    }

    private static func statutoryName(for date: Date, calendar: Calendar) -> String? {
        let components = calendar.dateComponents([.year, .month, .day, .weekday], from: date)
        let year = components.year!, day = components.day!
        let monday = components.weekday == 2 ? (day - 1) / 7 + 1 : 0

        switch (components.month!, day) {
        case (1, 1): return "元日"
        case (1, _) where monday == 2: return "成人の日"
        case (2, 11): return "建国記念の日"
        case (2, 23): return "天皇誕生日"
        case (3, equinoxDay(year: year, base: 20.8431)): return "春分の日"
        case (4, 29): return "昭和の日"
        case (5, 3): return "憲法記念日"
        case (5, 4): return "みどりの日"
        case (5, 5): return "こどもの日"
        case (7, _) where monday == 3: return "海の日"
        case (8, 11): return "山の日"
        case (9, _) where monday == 3: return "敬老の日"
        case (9, equinoxDay(year: year, base: 23.2488)): return "秋分の日"
        case (10, _) where monday == 2: return "スポーツの日"
        case (11, 3): return "文化の日"
        case (11, 23): return "勤労感謝の日"
        default: return nil
        }
    }

    /// The approximation that holds from 1980 to 2099.
    private static func equinoxDay(year: Int, base: Double) -> Int {
        Int(base + 0.242194 * Double(year - 1980)) - (year - 1980) / 4
    }
}
