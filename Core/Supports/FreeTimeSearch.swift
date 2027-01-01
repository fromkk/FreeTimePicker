//
//  FreeTimeSearch.swift
//  Core
//
//  Created by Kazuya Ueoka on 2027/01/01.
//  Copyright © 2027 fromKK. All rights reserved.
//

import Foundation

/// Searches the calendar once with the saved conditions, for shortcuts and Siri.
public struct FreeTimeSearch {
    public enum Failure: Error {
        case noAccess
    }

    private let permissionRepository: CalendarPermissionRepositoryProtocol
    private let eventRepository: EventRepositoryProtocol
    private let conditionsStore: SearchConditionsStore
    private let now: () -> Date

    public init(
        permissionRepository: CalendarPermissionRepositoryProtocol = CalendarPermissionRepository(),
        eventRepository: EventRepositoryProtocol = EventRepository(),
        conditionsStore: SearchConditionsStore = .init(),
        now: @escaping () -> Date = Date.init
    ) {
        self.permissionRepository = permissionRepository
        self.eventRepository = eventRepository
        self.conditionsStore = conditionsStore
        self.now = now
    }

    /// Only the days that have free time.
    public func days(in period: SearchDateType) async throws -> [FreeDay] {
        guard let dates = period.dates(with: now()) else { return [] }
        return try await days(in: dates)
    }

    /// The next free time within two weeks.
    public func next() async throws -> DateInterval? {
        try await days(in: UpcomingFreeTimes.dates(now: now())).first?.freeTimes.first
    }

    private func days(in dates: SearchDateType.Dates) async throws -> [FreeDay] {
        // The system cannot ask for access while the app is in the background.
        guard permissionRepository.access == .granted else { throw Failure.noAccess }
        let conditions = conditionsStore.load()
        let events = await eventRepository.events(from: dates.startDate, to: dates.endDate, conditions: conditions)
        return FreeDay.find(with: conditions, in: events, from: dates.startDate, to: dates.endDate, now: now())
            .filter { !$0.freeTimes.isEmpty }
    }
}
