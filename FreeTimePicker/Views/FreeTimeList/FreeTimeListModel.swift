//
//  FreeTimeListModel.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

import Combine
import Core
import EventKit
import Foundation
import Observation

@MainActor
@Observable
final class FreeTimeListModel {
    /// Nil until the calendar has been read for the first time.
    private(set) var days: [FreeDay]?
    private(set) var selection: Set<DateInterval> = []
    /// The text to send for the selection. Empty when nothing is selected.
    private(set) var message = ""

    var period: SearchDateType = .thisWeek {
        didSet {
            guard period != oldValue else { return }
            reload()
        }
    }

    var conditions: SearchConditions {
        didSet {
            guard conditions != oldValue else { return }
            conditionsStore.save(conditions)
            // Selections in other periods were found with the old conditions.
            let visible = Set((days ?? []).flatMap(\.freeTimes))
            select(selection.intersection(visible))
            reload()
        }
    }

    @ObservationIgnored private let eventRepository: EventRepositoryProtocol
    @ObservationIgnored private let conditionsStore: SearchConditionsStore
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private var fetching: AnyCancellable?
    @ObservationIgnored private var observing: AnyCancellable?
    /// Change notifications are sent only while a store exists.
    @ObservationIgnored private let eventStore = EKEventStore()

    init(eventRepository: EventRepositoryProtocol = EventRepository(), conditionsStore: SearchConditionsStore = .init(), now: @escaping () -> Date = Date.init) {
        self.eventRepository = eventRepository
        self.conditionsStore = conditionsStore
        self.now = now
        conditions = conditionsStore.load()
        observing = NotificationCenter.default.publisher(for: .EKEventStoreChanged)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                MainActor.assumeIsolated { self?.reload() }
            }
    }

    func reload() {
        guard let (from, to) = period.dates(with: now()) else { return }
        let conditions = conditions
        fetching = eventRepository.fetch(startDate: from, endDate: to, ignoreAllDay: conditions.ignoreAllDay)
            .sink { [weak self] events in
                MainActor.assumeIsolated {
                    self?.update(with: events, conditions: conditions, from: from, to: to)
                }
            }
    }

    func toggle(_ freeTime: DateInterval) {
        select(selection.symmetricDifference([freeTime]))
    }

    private func update(with events: [EventEntity], conditions: SearchConditions, from: Date, to: Date) {
        let days = FreeDay.find(with: conditions, in: events, from: from, to: to, now: now())
        self.days = days
        // Keeps the selections of other periods, and drops those that are no longer free.
        let freeTimes = Set(days.flatMap(\.freeTimes))
        select(selection.filter { freeTimes.contains($0) || !(from ... to).contains($0.start) })
    }

    private func select(_ newSelection: Set<DateInterval>) {
        guard newSelection != selection else { return }
        selection = newSelection
        message = newSelection.isEmpty ? "" : FreeTimeFormatter().message(for: Array(newSelection))
    }
}
