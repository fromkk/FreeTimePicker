//
//  DayBar.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

import Core
import SwiftUI
import UI

/// The searched hours of a day. Free times look like gaps in the bar, and turn to the accent color when selected.
struct DayBar: View {
    let day: FreeDay
    let selection: Set<DateInterval>

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(uiColor: Colors.busy)))
            for freeTime in day.freeTimes {
                let start = day.range.start.distance(to: freeTime.start) / day.range.duration * size.width
                let width = freeTime.duration / day.range.duration * size.width
                let color = selection.contains(freeTime) ? Colors.accent : Colors.free
                context.fill(Path(CGRect(x: start, y: 0, width: width, height: size.height)), with: .color(Color(uiColor: color)))
            }
        }
        .frame(height: 14)
        .clipShape(.rect(cornerRadius: 3))
        .flipsForRightToLeftLayoutDirection(true)
        .accessibilityHidden(true)
    }
}
