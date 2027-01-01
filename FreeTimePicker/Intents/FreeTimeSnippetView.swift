//
//  FreeTimeSnippetView.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2027/01/01.
//  Copyright © 2027 fromKK. All rights reserved.
//

import Core
import SwiftUI

/// The first free days of a period, as Siri and Shortcuts show them under the answer.
struct FreeTimeSnippetView: View {
    let days: [FreeDay]
    private let maximumDays = 4

    var body: some View {
        let formatter = FreeTimeFormatter()
        VStack(alignment: .leading, spacing: 12) {
            ForEach(days.prefix(maximumDays)) { day in
                VStack(spacing: 6) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(formatter.relativeDay(day.range.start))
                        Spacer()
                        Text(day.freeTimes.map { formatter.times(from: $0.start, to: $0.end) }.joined(separator: "\n"))
                            .bold()
                            .monospacedDigit()
                            .multilineTextAlignment(.trailing)
                    }
                    .font(.subheadline)
                    DayBar(day: day, selection: Set(day.freeTimes))
                }
                .accessibilityElement(children: .combine)
            }
            if days.count > maximumDays {
                Text("More days \(days.count - maximumDays)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(days.isEmpty ? 0 : 16)
    }
}
