//
//  FreeTimeListView.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

import Core
import SwiftUI
import UI

struct FreeTimeListView: View {
    @Bindable var model: FreeTimeListModel
    var showsMessageBar = false
    @State private var isEditingConditions = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    PeriodPicker(period: $model.period)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
                Section {
                    ConditionsRow(conditions: model.conditions) {
                        isEditingConditions = true
                    }
                } footer: {
                    if !model.conditions.canFindFreeTime {
                        Text("Conditions too short")
                    }
                }
                if let days = model.days {
                    if days.isEmpty {
                        Text("No days in this period")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(days) { day in
                        DaySection(day: day, selection: model.selection.intersection(day.freeTimes), toggle: model.toggle)
                    }
                }
            }
            .listSectionSpacing(.compact)
            // Lets the rows with a bar be as low as the bar.
            .environment(\.defaultMinListRowHeight, 0)
            .scrollContentBackground(.hidden)
            .background(Color(uiColor: Colors.ground))
            // Must be inside the navigation stack. The list does not scroll clear of a bar outside of it.
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if showsMessageBar {
                    MessageBar(message: model.message)
                }
            }
            .navigationTitle(Text("Free time in \(model.period.title)"))
        }
        .sheet(isPresented: $isEditingConditions) {
            ConditionsView(conditions: $model.conditions)
        }
    }
}

private struct PeriodPicker: View {
    @Binding var period: SearchDateType

    /// Shortcuts and links can also open other periods, such as today.
    private var periods: [SearchDateType] {
        let periods: [SearchDateType] = [.thisWeek, .nextWeek, .thisMonth]
        return periods.contains(period) ? periods : [period] + periods
    }

    var body: some View {
        Picker("Period", selection: $period) {
            ForEach(periods) { period in
                Text(period.title).tag(period)
            }
        }
        .pickerStyle(.segmented)
        .accessibilityIdentifier("periodPicker")
    }
}

private struct ConditionsRow: View {
    let conditions: SearchConditions
    let edit: () -> Void

    private var summary: String {
        let formatter = FreeTimeFormatter()
        let times = formatter.times(from: conditions.startTime, to: conditions.endTime)
        let minFreeTime = String(localized: "\(formatter.duration(conditions.minFreeTime)) or more")
        guard conditions.transitTime > 0 else {
            return [times, minFreeTime].formatted(.list(type: .and, width: .narrow))
        }
        let transitTime = String(localized: "\(formatter.duration(conditions.transitTime)) travel")
        return [times, minFreeTime, transitTime].formatted(.list(type: .and, width: .narrow))
    }

    var body: some View {
        Button(action: edit) {
            LabeledContent {
                Text("Change")
                    .foregroundStyle(.tint)
            } label: {
                Text(summary)
                    .font(.subheadline)
                    .foregroundStyle(Color.primary)
            }
        }
        .accessibilityIdentifier("conditionsButton")
    }
}

private struct DaySection: View {
    let day: FreeDay
    let selection: Set<DateInterval>
    let toggle: (DateInterval) -> Void

    private var title: String {
        let date = FreeTimeFormatter().day(day.range.start)
        return Calendar.current.isDateInToday(day.range.start) ? SearchDateType.today.title + " " + date : date
    }

    var body: some View {
        Section {
            if let holidayName = day.holidayName {
                Text("Excluded for \(holidayName)")
                    .foregroundStyle(.secondary)
            } else {
                DayBar(day: day, selection: selection)
                    .listRowSeparator(.hidden)
                if day.freeTimes.isEmpty {
                    Text("Fully booked")
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 2)
                }
                ForEach(day.freeTimes, id: \.self) { freeTime in
                    FreeTimeRow(freeTime: freeTime, isSelected: selection.contains(freeTime)) {
                        toggle(freeTime)
                    }
                }
            }
        } header: {
            Text(title)
                .accessibilityIdentifier("dayTitle")
        }
        .headerProminence(.increased)
    }
}

private struct FreeTimeRow: View {
    let freeTime: DateInterval
    let isSelected: Bool
    let toggle: () -> Void

    var body: some View {
        let formatter = FreeTimeFormatter()
        Button(action: toggle) {
            HStack {
                VStack(alignment: .leading) {
                    Text(formatter.times(from: freeTime.start, to: freeTime.end))
                        .font(.headline)
                        .monospacedDigit()
                        .foregroundStyle(Color.primary)
                    Text(formatter.duration(freeTime.duration))
                        .font(.footnote)
                        .foregroundStyle(Color.secondary)
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .imageScale(.large)
                    .foregroundStyle(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(Color(uiColor: .tertiaryLabel)))
                    .accessibilityHidden(true)
            }
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("freeTimeRow")
    }
}
