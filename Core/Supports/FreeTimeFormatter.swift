//
//  FreeTimeFormatter.swift
//  Core
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

import Foundation

/// The beginning of the text to send, for places that are too small for all of it.
public struct FreeTimeMessagePreview: Equatable {
    public let text: String
    /// How many free times are missing in the text.
    public let moreCount: Int

    public static let empty = FreeTimeMessagePreview(text: "", moreCount: 0)
}

/// Text for one free time, such as "12/28(月) 15:00〜20:00".
public final class FreeTimeFormatter {
    private let dayFormatter = DateFormatter()
    private let timeFormatter = DateFormatter()
    private let durationFormatter = DateComponentsFormatter()
    /// Goes between the start and the end of a free time.
    public let separator: String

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

    /// The day, or its name when it is today or tomorrow.
    public func relativeDay(_ date: Date, now: Date = Date()) -> String {
        switch Calendar.current.dateComponents([.day], from: now.startOfDay(), to: date.startOfDay()).day {
        case 0: SearchDateType.today.title
        case 1: SearchDateType.tomorrow.title
        default: day(date)
        }
    }

    public func time(_ date: Date) -> String {
        timeFormatter.string(from: date)
    }

    public func times(from start: Date, to end: Date) -> String {
        time(start) + separator + time(end)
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

    /// Up to four free times, or the first three when there are more, so that the line with the number of the others takes the fourth line.
    public func preview(for freeTimes: [DateInterval], usesCustomFormat: Bool = UserDefaults.standard.string(forKey: "date_format") != nil) -> FreeTimeMessagePreview {
        let sorted = freeTimes.sorted()
        let shown = sorted.count > 4 ? Array(sorted.prefix(3)) : sorted
        return FreeTimeMessagePreview(text: message(for: shown, usesCustomFormat: usesCustomFormat), moreCount: sorted.count - shown.count)
    }
}
