//
//  CalendarsView.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2027/01/01.
//  Copyright © 2027 fromKK. All rights reserved.
//

import Core
import SwiftUI
import UI

/// Chooses the calendars whose events make a time busy.
struct CalendarsView: View {
    let accounts: [EventCalendarAccount]
    @Binding var excludedCalendars: Set<String>

    var body: some View {
        Form {
            ForEach(accounts) { account in
                Section {
                    ForEach(account.calendars) { calendar in
                        Toggle(isOn: $excludedCalendars[includes: calendar.id]) {
                            Label {
                                Text(calendar.title)
                            } icon: {
                                Image(systemName: "circle.fill")
                                    .foregroundStyle(calendar.color.map { Color(cgColor: $0) } ?? .secondary)
                            }
                        }
                        .accessibilityIdentifier("calendarToggle")
                    }
                } header: {
                    switch account.kind {
                    case let .account(title): Text(title)
                    case .device: Text("On this device")
                    case .subscriptions: Text("Subscribed calendars")
                    case .birthdays: Text("Other calendars")
                    }
                } footer: {
                    if account.id == accounts.last?.id {
                        Text("Calendars note")
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color(uiColor: Colors.ground))
        .navigationTitle("Calendars")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private extension Set<String> {
    subscript(includes id: String) -> Bool {
        get { !contains(id) }
        set {
            if newValue {
                remove(id)
            } else {
                insert(id)
            }
        }
    }
}
