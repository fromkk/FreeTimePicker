//
//  SearchViewModel.swift
//  TimePicker
//
//  Created by Kazuya Ueoka on 2020/02/06.
//  Copyright © 2020 fromKK. All rights reserved.
//

import Combine
import Core
import Foundation
import Observation

@MainActor
@Observable
final class SearchViewModel {
    var searchDateType: SearchDateType?
    var customStartDate: Date?
    var customEndDate: Date?
    var customStartText: String?
    var customEndText: String?
    var minFreeTimeDate: Date?
    var minFreeTimeText: String?
    var fromTime: Date?
    var fromText: String?
    var toTime: Date?
    var toText: String?
    var transitTimeDate: Date?
    var transitTimeText: String?
    var ignoreAllDays: Bool = true
    var ignoreHolidays: Bool = true
    var result: [(Date, Date)] = []
    var hasResults: Bool = false
    var noResults: Bool = false

    @ObservationIgnored private var searching: AnyCancellable?
    @ObservationIgnored private let eventRepository: EventRepositoryProtocol
    @ObservationIgnored private let parametersStore: SearchParametersStore = .init()
    @ObservationIgnored private let calculator: EventDateCalculator = .init()

    init(eventRepository: EventRepositoryProtocol) {
        self.eventRepository = eventRepository
        parametersStore.restore(with: self)
    }

    var isValid: Bool {
        searchDateType != nil && isValidCustom && isValidTimeInterval
    }

    private var isValidCustom: Bool {
        guard searchDateType == .custom else { return true }
        guard let startDate = customStartDate?.startOfDay(), let endDate = customEndDate?.endOfDay() else { return false }
        return startDate <= endDate
    }

    private var isValidTimeInterval: Bool {
        guard let fromTime, let toTime, let minFreeTimeDate, let transitTimeDate else { return false }
        let minTimeInterval = timeInterval(of: minFreeTimeDate) + timeInterval(of: transitTimeDate) * 2
        return fromTime <= toTime && minTimeInterval <= fromTime.distance(to: toTime)
    }

    func search() {
        guard let searchDateType, let fromTime, let toTime, let minFreeTimeDate, let transitTimeDate else { return }

        let from: Date, to: Date
        if searchDateType == .custom {
            guard let start = customStartDate?.startOfDay(), let end = customEndDate?.endOfDay() else { return }
            (from, to) = (start, end)
        } else {
            guard let (start, end) = searchDateType.dates() else { return }
            (from, to) = (start, end)
        }

        let (ignoreAllDays, ignoreHolidays) = (ignoreAllDays, ignoreHolidays)
        searching = eventRepository.fetch(startDate: from, endDate: to, ignoreAllDay: ignoreAllDays, excludedCalendars: [])
            .sink { [weak self] events in
                MainActor.assumeIsolated {
                    guard let self else { return }
                    self.searchFreeTime(
                        in: events,
                        from: from,
                        to: to,
                        startTime: fromTime,
                        endTime: toTime,
                        freeTime: self.timeInterval(of: minFreeTimeDate),
                        transitTime: self.timeInterval(of: transitTimeDate),
                        ignoreAllDay: ignoreAllDays,
                        ignoreHolidays: ignoreHolidays
                    )
                }
            }
    }

    private func timeInterval(of date: Date, calendar: Calendar = .init(identifier: .gregorian), timeZone: TimeZone = .current) -> TimeInterval {
        var calendar = calendar
        calendar.timeZone = timeZone
        let dateComponents = calendar.dateComponents([.hour, .minute], from: date)
        let minute: TimeInterval = 60.0
        let hour: TimeInterval = 60.0 * 60.0
        return TimeInterval(dateComponents.hour!) * hour + TimeInterval(dateComponents.minute!) * minute
    }

    private func searchFreeTime(in events: [EventEntity], from: Date, to: Date, startTime: Date, endTime: Date, freeTime: TimeInterval, transitTime: TimeInterval, ignoreAllDay: Bool, ignoreHolidays: Bool) {
        parametersStore.save(with: self)
        result = FreeTimeFinder.find(
            with: calculator,
            in: events,
            from: from,
            to: to,
            startTime: startTime,
            endTime: endTime,
            freeTime: freeTime,
            transitTime: transitTime,
            ignoreAllDay: ignoreAllDay,
            ignoreHolidays: ignoreHolidays,
            ignoreNationalHolidays: ignoreHolidays && JapaneseHolidays.isAvailable,
            notBefore: Date().roundedUp(toMinutes: 15)
        )
        hasResults = result.count > 0
        noResults = result.count == 0
    }
}
