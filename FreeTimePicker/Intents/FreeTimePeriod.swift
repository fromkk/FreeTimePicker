//
//  FreeTimePeriod.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2027/01/01.
//  Copyright © 2027 fromKK. All rights reserved.
//

import AppIntents
import Core

/// The periods that shortcuts can search. Saved shortcuts contain the raw values, so never change them.
enum FreeTimePeriod: String, AppEnum {
    case today
    case tomorrow
    case thisWeek
    case nextWeek
    case thisMonth
    case nextMonth

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Period"

    static let caseDisplayRepresentations: [FreeTimePeriod: DisplayRepresentation] = [
        .today: "Search date today",
        .tomorrow: "Search date tomorrow",
        .thisWeek: "Search date this week",
        .nextWeek: "Search date next week",
        .thisMonth: "Search date this month",
        .nextMonth: "Search date next month"
    ]

    var title: LocalizedStringResource { Self.caseDisplayRepresentations[self]!.title }

    var searchDateType: SearchDateType {
        switch self {
        case .today: .today
        case .tomorrow: .tomorrow
        case .thisWeek: .thisWeek
        case .nextWeek: .nextWeek
        case .thisMonth: .thisMonth
        case .nextMonth: .nextMonth
        }
    }
}
