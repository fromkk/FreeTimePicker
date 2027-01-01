//
//  FreeTimeWidget.swift
//  Widget
//
//  Created by Kazuya Ueoka on 2027/01/01.
//  Copyright © 2027 fromKK. All rights reserved.
//

import Core
import SwiftUI
import WidgetKit

@main
struct FreeTimeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "FreeTime", provider: FreeTimeProvider()) { entry in
            FreeTimeWidgetView(entry: entry)
        }
        .configurationDisplayName("Upcoming free time")
        .description("Widget description")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline])
    }
}

struct FreeTimeEntry: TimelineEntry {
    let date: Date
    /// Nil when the app has no access to the calendar.
    let freeTimes: UpcomingFreeTimes?
}

struct FreeTimeProvider: TimelineProvider {
    func placeholder(in _: Context) -> FreeTimeEntry {
        .sample
    }

    func getSnapshot(in context: Context, completion: @escaping (FreeTimeEntry) -> Void) {
        guard !context.isPreview else { return completion(.sample) }
        Task {
            await completion(entries(now: Date())[0])
        }
    }

    func getTimeline(in _: Context, completion: @escaping (Timeline<FreeTimeEntry>) -> Void) {
        Task {
            let now = Date()
            // Widgets are not told about changes in the calendar, so look again every hour.
            await completion(Timeline(entries: entries(now: now), policy: .after(now.addingTimeInterval(60 * 60))))
        }
    }

    private func entries(now: Date) async -> [FreeTimeEntry] {
        guard CalendarPermissionRepository().access == .granted else {
            return [FreeTimeEntry(date: now, freeTimes: nil)]
        }
        let conditions = SearchConditionsStore().load()
        let (from, to) = UpcomingFreeTimes.dates(now: now)
        let publisher = EventRepository().fetch(startDate: from, endDate: to, ignoreAllDay: conditions.ignoreAllDay, excludedCalendars: conditions.excludedCalendars)
        let events = await publisher.values.first { _ in true } ?? []
        return UpcomingFreeTimes.timeline(with: conditions, in: events, now: now).map(FreeTimeEntry.init)
    }
}

extension FreeTimeEntry {
    /// Shown in the gallery, where the user's own calendar is not read.
    static var sample: FreeTimeEntry {
        let today = Calendar.current.startOfDay(for: Date())
        func day(_ offset: Int, _ hours: ClosedRange<Double>...) -> FreeDay {
            let day = Calendar.current.date(byAdding: .day, value: offset, to: today)!
            func interval(_ hours: ClosedRange<Double>) -> DateInterval {
                DateInterval(start: day.addingTimeInterval(hours.lowerBound * 3600), end: day.addingTimeInterval(hours.upperBound * 3600))
            }
            return FreeDay(range: interval(9 ... 22), freeTimes: hours.map(interval))
        }
        return FreeTimeEntry(date: today, freeTimes: UpcomingFreeTimes(days: [day(0, 15 ... 20), day(1, 9 ... 11, 13.5 ... 18), day(3, 10 ... 13, 16 ... 22)]))
    }
}
