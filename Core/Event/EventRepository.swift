//
//  EventRepository.swift
//  TimePicker
//
//  Created by Kazuya Ueoka on 2020/02/11.
//  Copyright © 2020 fromKK. All rights reserved.
//

import Combine
import EventKit
import Foundation

public protocol EventRepositoryProtocol {
    /// Excluded calendars are given by their identifiers.
    func fetch(startDate: Date, endDate: Date, ignoreAllDay: Bool, excludedCalendars: Set<String>) -> AnyPublisher<[EventEntity], Never>
}

public extension EventRepositoryProtocol {
    /// The events that the conditions do not ignore.
    func events(from startDate: Date, to endDate: Date, conditions: SearchConditions) async -> [EventEntity] {
        let publisher = fetch(startDate: startDate, endDate: endDate, ignoreAllDay: conditions.ignoreAllDay, excludedCalendars: conditions.excludedCalendars)
        return await publisher.values.first { _ in true } ?? []
    }
}

public final class EventRepository: EventRepositoryProtocol {
    public init() {}

    public func fetch(startDate: Date, endDate: Date, ignoreAllDay: Bool, excludedCalendars: Set<String>) -> AnyPublisher<[EventEntity], Never> {
        Deferred {
            Future<[EventEntity], Never> { promise in
                DispatchQueue.global(qos: .userInitiated).async {
                    let store = EKEventStore()
                    let calendars = store.calendars(for: .event).filter { !excludedCalendars.contains($0.calendarIdentifier) }
                    guard !calendars.isEmpty else {
                        promise(.success([]))
                        return
                    }
                    let predicate = store.predicateForEvents(withStart: startDate, end: endDate, calendars: calendars)
                    let events: [EventEntity] = store.events(matching: predicate).compactMap { event -> EventEntity? in
                        let result = EventEntity(title: event.title ?? "", startDate: event.startDate, endDate: event.endDate, isAllDay: event.isAllDay)
                        if ignoreAllDay {
                            if !event.isAllDay {
                                return result
                            } else {
                                return nil
                            }
                        } else {
                            return result
                        }
                    }
                    promise(.success(events.sorted(by: { $0.startDate < $1.startDate })))
                }
            }.receive(on: DispatchQueue.main)
        }.eraseToAnyPublisher()
    }
}
