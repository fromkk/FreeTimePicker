//
//  FreeTimeWidgetView.swift
//  Widget
//
//  Created by Kazuya Ueoka on 2027/01/01.
//  Copyright © 2027 fromKK. All rights reserved.
//

import Core
import SwiftUI
import UI
import WidgetKit

struct FreeTimeWidgetView: View {
    let entry: FreeTimeEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        content
            .containerBackground(Color(uiColor: Colors.ground), for: .widget)
            .widgetURL(url)
    }

    @ViewBuilder
    private var content: some View {
        if let days = entry.freeTimes?.days, let day = days.first, let freeTime = day.freeTimes.first {
            switch family {
            case .systemMedium:
                UpcomingDaysView(days: Array(days.prefix(3)), now: entry.date)
            case .accessoryRectangular:
                NextFreeTimeLockScreenView(freeTime: freeTime, now: entry.date)
            case .accessoryInline:
                NextFreeTimeInlineView(freeTime: freeTime, now: entry.date)
            default:
                NextFreeTimeView(day: day, freeTime: freeTime, now: entry.date)
            }
        } else {
            Text(entry.freeTimes == nil ? "Allow access in the app" : "No upcoming free time")
                .font(family == .accessoryRectangular ? .caption : .subheadline)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }

    /// Opens the period with the next free time.
    private var url: URL? {
        guard let next = entry.freeTimes?.next, let period = SearchDateType.period(containing: next.start, now: entry.date) else { return nil }
        return URL(string: "pity://search_date_type/\(period.rawValue + 1)")
    }
}

private struct NextFreeTimeView: View {
    let day: FreeDay
    let freeTime: DateInterval
    let now: Date

    var body: some View {
        let formatter = FreeTimeFormatter()
        VStack(alignment: .leading, spacing: 0) {
            Text("Next free time, \(formatter.relativeDay(freeTime.start, now: now))")
                .font(.footnote)
            Spacer(minLength: 4)
            Text(formatter.time(freeTime.start))
                .font(.largeTitle.bold())
            Text(formatter.separator.trimmingCharacters(in: .whitespaces) + formatter.time(freeTime.end))
                .font(.headline)
            Spacer(minLength: 4)
            WidgetDayBar(day: day, selection: [freeTime])
        }
        .monospacedDigit()
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct UpcomingDaysView: View {
    let days: [FreeDay]
    let now: Date

    var body: some View {
        let formatter = FreeTimeFormatter()
        VStack(alignment: .leading, spacing: 0) {
            Text("Upcoming free time")
                .font(.headline)
            Spacer(minLength: 4)
            Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 14) {
                ForEach(days) { day in
                    GridRow {
                        Text(formatter.relativeDay(day.range.start, now: now))
                            .font(.subheadline)
                        WidgetDayBar(day: day, selection: Set(day.freeTimes.prefix(1)))
                            .frame(minWidth: 60)
                        if let freeTime = day.freeTimes.first {
                            Text(formatter.times(from: freeTime.start, to: freeTime.end))
                                .font(.subheadline.bold())
                                .monospacedDigit()
                                .gridColumnAlignment(.trailing)
                        }
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct NextFreeTimeLockScreenView: View {
    let freeTime: DateInterval
    let now: Date

    var body: some View {
        let formatter = FreeTimeFormatter()
        VStack(alignment: .leading) {
            Text("Next free time, \(formatter.relativeDay(freeTime.start, now: now))")
                .font(.caption)
            Text(formatter.times(from: freeTime.start, to: freeTime.end))
                .font(.headline)
                .monospacedDigit()
                .widgetAccentable()
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct NextFreeTimeInlineView: View {
    let freeTime: DateInterval
    let now: Date

    var body: some View {
        let formatter = FreeTimeFormatter()
        // Names the day unless it is today, as there is no other place for it.
        let day = Calendar.current.isDate(freeTime.start, inSameDayAs: now) ? "" : formatter.relativeDay(freeTime.start, now: now) + " "
        ViewThatFits {
            Text("Free \(day + formatter.times(from: freeTime.start, to: freeTime.end))")
            Text("Free \(day + formatter.time(freeTime.start) + formatter.separator)")
        }
    }
}

private struct WidgetDayBar: View {
    let day: FreeDay
    let selection: Set<DateInterval>
    @Environment(\.widgetRenderingMode) private var renderingMode

    var body: some View {
        // Tinted widgets keep only the opacity of colors.
        DayBar(day: day, selection: selection, colors: renderingMode == .fullColor ? .standard : .monochrome)
    }
}
