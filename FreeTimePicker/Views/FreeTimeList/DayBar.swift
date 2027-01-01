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
    var colors: DayBarColors = .standard

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(colors.busy))
            for freeTime in day.freeTimes {
                let start = day.range.start.distance(to: freeTime.start) / day.range.duration * size.width
                let width = freeTime.duration / day.range.duration * size.width
                let color = selection.contains(freeTime) ? colors.selected : colors.free
                let path = Path(CGRect(x: start, y: 0, width: width, height: size.height))
                // Cut the gap out first, as the colors can be translucent.
                context.blendMode = .clear
                context.fill(path, with: .color(.black))
                context.blendMode = .normal
                context.fill(path, with: .color(color))
            }
        }
        .frame(height: 14)
        .clipShape(.rect(cornerRadius: 3))
        .flipsForRightToLeftLayoutDirection(true)
        .accessibilityHidden(true)
    }
}

struct DayBarColors {
    let busy: Color
    let free: Color
    let selected: Color

    static let standard = DayBarColors(busy: Color(uiColor: Colors.busy), free: Color(uiColor: Colors.free), selected: Color(uiColor: Colors.accent))
    /// Differs only in opacity.
    static let monochrome = DayBarColors(busy: .primary.opacity(0.4), free: .primary.opacity(0.1), selected: .primary)
}
