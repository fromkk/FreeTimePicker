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
    static let periods: [SearchDateType] = [.thisWeek, .nextWeek, .thisMonth, .nextMonth, .custom]

    /// Nil until the calendar has been read for the first time.
    private(set) var days: [FreeDay]?
    private(set) var selection: Set<DateInterval> = []
    /// The text to send for the selection. Empty when nothing is selected.
    private(set) var message = ""
    /// The part of the message that fits in the bar.
    private(set) var messagePreview = FreeTimeMessagePreview.empty

    /// The free times in the current period.
    private var freeTimes: Set<DateInterval> { Set((days ?? []).flatMap(\.freeTimes)) }
    var hasFreeTimes: Bool { !freeTimes.isEmpty }
    var isAllSelected: Bool { freeTimes.isSubset(of: selection) }

    var period: SearchDateType = .thisWeek {
        didSet {
            guard period != oldValue else { return }
            reload()
        }
    }

    /// The days to search while the period is custom.
    var customPeriod: CustomPeriod {
        didSet {
            guard customPeriod != oldValue, period == .custom else { return }
            reload()
        }
    }

    var conditions: SearchConditions {
        didSet {
            guard conditions != oldValue else { return }
            conditionsStore.save(conditions)
            // Selections in other periods were found with the old conditions.
            select(selection.intersection(freeTimes))
            reload()
        }
    }

    /// The calendars that can be excluded in the conditions.
    private(set) var calendarAccounts: [EventCalendarAccount] = []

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
        customPeriod = CustomPeriod(now: now())
        observing = NotificationCenter.default.publisher(for: .EKEventStoreChanged)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                MainActor.assumeIsolated {
                    self?.reload()
                    self?.reloadCalendars()
                }
            }
    }

    /// Shortcuts and links can also open periods without a tab, such as today. They are shown as a custom period.
    func open(_ searchDateType: SearchDateType) {
        if !Self.periods.contains(searchDateType), let (from, to) = searchDateType.dates(with: now()) {
            customPeriod = CustomPeriod(firstDay: from, lastDay: to)
            period = .custom
        } else {
            period = searchDateType
        }
    }

    func reload() {
        // The first day can be in the past when the app stays open overnight.
        if customPeriod.firstDay < Calendar.current.startOfDay(for: now()) {
            customPeriod.firstDay = now()
        }
        let (from, to) = period.dates(with: now()) ?? customPeriod.dates
        let conditions = conditions
        fetching = eventRepository.fetch(startDate: from, endDate: to, ignoreAllDay: conditions.ignoreAllDay, excludedCalendars: conditions.excludedCalendars)
            .sink { [weak self] events in
                MainActor.assumeIsolated {
                    self?.update(with: events, conditions: conditions, from: from, to: to)
                }
            }
    }

    func reloadCalendars() {
        calendarAccounts = EventCalendarAccount.all()
    }

    func toggle(_ freeTime: DateInterval) {
        select(selection.symmetricDifference([freeTime]))
    }

    /// Selects every free time in the current period, and keeps the selections of other periods.
    func selectAll() {
        select(selection.union(freeTimes))
    }

    /// Clears the selections of all periods, because the text to send contains all of them.
    func clearSelection() {
        select([])
    }

    private func update(with events: [EventEntity], conditions: SearchConditions, from: Date, to: Date) {
        let days = FreeDay.find(with: conditions, in: events, from: from, to: to, now: now())
        self.days = days
        // Keeps the selections of other periods, and drops those that are no longer free.
        let freeTimes = freeTimes
        select(selection.filter { freeTimes.contains($0) || !(from ... to).contains($0.start) })
    }

    private func select(_ newSelection: Set<DateInterval>) {
        guard newSelection != selection else { return }
        selection = newSelection
        let formatter = FreeTimeFormatter()
        let freeTimes = Array(newSelection)
        message = freeTimes.isEmpty ? "" : formatter.message(for: freeTimes)
        messagePreview = freeTimes.isEmpty ? .empty : formatter.preview(for: freeTimes)
    }
}
