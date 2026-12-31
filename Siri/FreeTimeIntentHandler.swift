//
//  FreeTimePickerIntentHandler.swift
//  Siri
//
//  Created by Kazuya Ueoka on 2020/02/13.
//  Copyright © 2020 fromKK. All rights reserved.
//

import Foundation
import Intents
import Core
import Combine

final class FreeTimePickerIntentHandler: NSObject, FreeTimePickerIntentHandling {
    private var cancellables: [AnyCancellable] = []
    private let calculator = EventDateCalculator()

    private func performSearchFreeTime(in searchDateType: SearchDateType, with completion: @escaping (FreeTimePickerIntentResponse) -> Void) {
        CalendarPermissionRepository().request { [weak self] (granted) in
            guard let self = self else { return }
            guard granted else {
                completion(.success(result: NSLocalizedString("No permissions", comment: "No permissions")))
                return
            }
            guard let (fromDate, toDate) = searchDateType.dates() else {
                return
            }
            let conditions = SearchConditionsStore().load()
            EventRepository().fetch(startDate: fromDate, endDate: toDate, ignoreAllDay: conditions.ignoreAllDay, excludedCalendars: conditions.excludedCalendars).sink { [weak self] (events) in
                guard let self = self else { return }
                let result = FreeTimeFinder.find(
                    with: self.calculator,
                    in: events,
                    from: fromDate,
                    to: toDate,
                    startTime: conditions.startTime,
                    endTime: conditions.endTime,
                    freeTime: conditions.minFreeTime,
                    transitTime: conditions.transitTime,
                    ignoreAllDay: conditions.ignoreAllDay,
                    ignoreHolidays: conditions.ignoreWeekends,
                    ignoreNationalHolidays: conditions.ignoreNationalHolidays && JapaneseHolidays.isAvailable,
                    notBefore: Date().roundedUp(toMinutes: 15)
                )
                completion(.success(result: FreeTimeConverter(dates: result).toString()))
            }.store(in: &self.cancellables)
        }
    }

    func resolveDateType(for intent: FreeTimePickerIntent, with completion: @escaping (DateTypeResolutionResult) -> Void) {
        guard let _  = intent.dateType.toSearchDateType() else {
            completion(.confirmationRequired(with: .tomorrow))
            return
        }
        completion(.success(with: intent.dateType))
    }

    func confirm(intent: FreeTimePickerIntent, completion: @escaping (FreeTimePickerIntentResponse) -> Void) {
        guard let searchDateType  = intent.dateType.toSearchDateType() else {
            return
        }
        performSearchFreeTime(in: searchDateType, with: completion)
    }

    func handle(intent: FreeTimePickerIntent, completion: @escaping (FreeTimePickerIntentResponse) -> Void) {
        guard let searchDateType  = intent.dateType.toSearchDateType() else {
            return
        }
        performSearchFreeTime(in: searchDateType, with: completion)
    }
}
