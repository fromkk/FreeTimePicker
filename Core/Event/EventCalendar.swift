//
//  EventCalendar.swift
//  Core
//
//  Created by Kazuya Ueoka on 2027/01/01.
//  Copyright © 2027 fromKK. All rights reserved.
//

import CoreGraphics
import EventKit

/// A calendar whose events can be left out of the search.
public struct EventCalendar: Identifiable, Equatable {
    public let id: String
    public let title: String
    public let color: CGColor?

    public init(id: String, title: String, color: CGColor? = nil) {
        self.id = id
        self.title = title
        self.color = color
    }
}

/// The calendars of one account.
public struct EventCalendarAccount: Identifiable, Equatable {
    public enum Kind: Equatable {
        case account(title: String)
        case device
        case subscriptions
        case birthdays
    }

    public let id: String
    public let kind: Kind
    public let calendars: [EventCalendar]

    public init(id: String, kind: Kind, calendars: [EventCalendar]) {
        self.id = id
        self.kind = kind
        self.calendars = calendars
    }

    /// Accounts are sorted by name, with subscriptions and birthdays at the end.
    public static func all() -> [EventCalendarAccount] {
        // A store that was created before access was granted has no calendars, so always use a new one.
        let store = EKEventStore()
        let sources = store.sources.sorted { lhs, rhs in
            let (lhsIsLast, rhsIsLast) = (lhs.isReadOnly, rhs.isReadOnly)
            guard lhsIsLast == rhsIsLast else { return rhsIsLast }
            return lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
        }
        return sources.compactMap { source in
            let calendars = source.calendars(for: .event)
                .map { EventCalendar(id: $0.calendarIdentifier, title: $0.title, color: $0.cgColor) }
                .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
            guard !calendars.isEmpty else { return nil }
            return EventCalendarAccount(id: source.sourceIdentifier, kind: source.kind, calendars: calendars)
        }
    }
}

private extension EKSource {
    /// The system does not translate the titles of its own sources.
    var kind: EventCalendarAccount.Kind {
        switch sourceType {
        case .local: .device
        case .subscribed: .subscriptions
        case .birthdays: .birthdays
        default: .account(title: title)
        }
    }

    var isReadOnly: Bool { sourceType == .subscribed || sourceType == .birthdays }
}
