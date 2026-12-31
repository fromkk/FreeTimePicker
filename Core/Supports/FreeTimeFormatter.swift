//
//  FreeTimeFormatter.swift
//  Core
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

import Foundation

/// Text for one free time, such as "12/28(月) 15:00〜20:00".
public final class FreeTimeFormatter {
    private let dayFormatter = DateFormatter()
    private let timeFormatter = DateFormatter()
    private let durationFormatter = DateComponentsFormatter()
    private let separator: String

    public init(locale: Locale = .current, separator: String = NSLocalizedString(" - ", comment: " - ")) {
        self.separator = separator
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        [dayFormatter, timeFormatter].forEach {
            $0.calendar = calendar
            $0.locale = locale
        }
        dayFormatter.setLocalizedDateFormatFromTemplate("MdEEE")
        timeFormatter.timeStyle = .short
        durationFormatter.calendar = calendar
        durationFormatter.unitsStyle = .full
        durationFormatter.allowedUnits = [.hour, .minute]
    }

    public func day(_ date: Date) -> String {
        dayFormatter.string(from: date)
    }

    public func times(from start: Date, to end: Date) -> String {
        timeFormatter.string(from: start) + separator + timeFormatter.string(from: end)
    }

    public func duration(_ duration: TimeInterval) -> String {
        durationFormatter.string(from: duration) ?? ""
    }

    /// The text to send, one line for each free time.
    /// - Parameter usesCustomFormat: true when the user has set a date format in the Settings app.
    public func message(for freeTimes: [DateInterval], usesCustomFormat: Bool = UserDefaults.standard.string(forKey: "date_format") != nil) -> String {
        let sorted = freeTimes.sorted()
        if usesCustomFormat {
            return FreeTimeConverter(dates: sorted.map { ($0.start, $0.end) }).toString()
        }
        return sorted.map { day($0.start) + " " + times(from: $0.start, to: $0.end) }.joined(separator: "\n")
    }
}
