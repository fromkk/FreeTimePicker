//
//  ConditionsView.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

import Core
import SwiftUI
import UI

struct ConditionsView: View {
    @Binding var conditions: SearchConditions
    let calendarAccounts: [EventCalendarAccount]
    @Environment(\.dismiss) private var dismiss

    /// Calendars that no longer exist are not counted.
    private var excludedCalendarCount: Int {
        calendarAccounts.flatMap(\.calendars).count { conditions.excludedCalendars.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    // The app has its own DatePicker for the Mac screens.
                    SwiftUI.DatePicker("Start", selection: $conditions.startTime, displayedComponents: .hourAndMinute)
                    SwiftUI.DatePicker("End", selection: $conditions.endTime, displayedComponents: .hourAndMinute)
                    DurationStepper(title: "Shortest free time", duration: $conditions.minFreeTime, range: 15 * 60 ... 12 * 60 * 60)
                    DurationStepper(title: "Travel before and after", duration: $conditions.transitTime, range: 0 ... 3 * 60 * 60)
                } footer: {
                    if !conditions.canFindFreeTime {
                        Text("Conditions too short")
                            .foregroundStyle(.red)
                    }
                }
                if !calendarAccounts.isEmpty {
                    Section {
                        NavigationLink {
                            CalendarsView(accounts: calendarAccounts, excludedCalendars: $conditions.excludedCalendars)
                        } label: {
                            LabeledContent("Calendars") {
                                Text(excludedCalendarCount == 0 ? "All calendars" : "\(excludedCalendarCount) excluded")
                            }
                        }
                        .accessibilityIdentifier("calendarsRow")
                    }
                }
                Section {
                    Toggle("Weekends", isOn: $conditions.ignoreWeekends)
                        .accessibilityIdentifier("weekendsToggle")
                    if JapaneseHolidays.isAvailable {
                        Toggle("National holidays", isOn: $conditions.ignoreNationalHolidays)
                    }
                    Toggle("All-day events", isOn: $conditions.ignoreAllDay)
                } header: {
                    Text("Exclude")
                } footer: {
                    Text("Conditions note")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color(uiColor: Colors.ground))
            .navigationTitle("Conditions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Completion") { dismiss() }
                        .accessibilityIdentifier("doneButton")
                }
            }
        }
        .tint(Color(uiColor: Colors.accent))
    }
}

private struct DurationStepper: View {
    let title: LocalizedStringKey
    @Binding var duration: TimeInterval
    let range: ClosedRange<TimeInterval>

    var body: some View {
        Stepper(value: $duration, in: range, step: 15 * 60) {
            LabeledContent(title) {
                Text(duration == 0 ? String(localized: "None") : FreeTimeFormatter().duration(duration))
                    .monospacedDigit()
            }
        }
    }
}
